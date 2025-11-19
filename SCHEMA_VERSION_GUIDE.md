# Schema Version Management Guide

Complete guide to understanding and managing schema versions in the WatermelonDB sync backend.

## 📋 Overview

Schema versions allow the API to return different sets of tables based on the client's schema version. This enables:
- **Backward compatibility**: Older clients only receive tables they understand
- **Automatic migrations**: Clients upgrading between versions get all missing tables
- **Centralized management**: All schema definitions in one YAML file

---

## 🔧 How It Works

### The Filtering Logic

The API filters tables based on the client's `schemaVersion` parameter:

```ruby
# In pull_changes method:
SYNC_TABLES.each do |table_name, model_class|
  # Skip if table not available in client's schema version
  next unless SchemaVersionManager.table_available_in_version?(table_name, schema_version)
  
  # ... fetch and return data
end
```

**Key Concept:** Only tables that were introduced in or before the client's schema version are returned.

### Example: Schema Version 25

**Request:**
```bash
POST /api/v1/sync/pull/0?schemaVersion=25
```

**What Happens:**

| Table | Introduction Version | Available in v25? | Included? |
|-------|---------------------|-------------------|-----------|
| `devices` | 1 | ✅ Yes | ✅ **YES** |
| `events` | 1 | ✅ Yes | ✅ **YES** |
| `sites` | 1 | ✅ Yes | ✅ **YES** |
| `systems` | 1 | ✅ Yes | ✅ **YES** |
| `inspections` | 1 | ✅ Yes | ✅ **YES** |
| `device_inspections` | 1 | ✅ Yes | ✅ **YES** |
| `cf_templates` | 1 | ✅ Yes | ✅ **YES** |
| `device_types` | 1 | ✅ Yes | ✅ **YES** |
| `jobs` | 26 | ❌ No | ❌ **NO** (skipped) |
| `floors` | 26 | ❌ No | ❌ **NO** (skipped) |
| `job_labels` | 26 | ❌ No | ❌ **NO** (skipped) |
| `job_status_options` | 26 | ❌ No | ❌ **NO** (skipped) |
| `notes` | 26 | ❌ No | ❌ **NO** (skipped) |
| `signatures` | 26 | ❌ No | ❌ **NO** (skipped) |

**Result:** Only 8 tables returned (base tables from v1)

**Response:**
```json
{
  "changes": {
    "devices": { "created": [], "updated": [], "deleted": [] },
    "events": { "created": [], "updated": [], "deleted": [] },
    "sites": { "created": [], "updated": [], "deleted": [] },
    "systems": { "created": [], "updated": [], "deleted": [] },
    "inspections": { "created": [], "updated": [], "deleted": [] },
    "device_inspections": { "created": [], "updated": [], "deleted": [] },
    "cf_templates": { "created": [], "updated": [], "deleted": [] },
    "device_types": { "created": [], "updated": [], "deleted": [] }
  },
  "timestamp": 1763524000000
}
```

### Example: Schema Version 26

**Request:**
```bash
POST /api/v1/sync/pull/0?schemaVersion=26
```

**What Happens:**

All 14 tables are included because v26 includes all tables (v1 + v26 tables).

**Result:** All 14 tables returned

**Response:**
```json
{
  "changes": {
    "devices": { "created": [], "updated": [], "deleted": [] },
    "events": { "created": [], "updated": [], "deleted": [] },
    "sites": { "created": [], "updated": [], "deleted": [] },
    "systems": { "created": [], "updated": [], "deleted": [] },
    "inspections": { "created": [], "updated": [], "deleted": [] },
    "device_inspections": { "created": [], "updated": [], "deleted": [] },
    "cf_templates": { "created": [], "updated": [], "deleted": [] },
    "device_types": { "created": [], "updated": [], "deleted": [] },
    "jobs": { "created": [], "updated": [], "deleted": [] },
    "floors": { "created": [], "updated": [], "deleted": [] },
    "job_labels": { "created": [], "updated": [], "deleted": [] },
    "job_status_options": { "created": [], "updated": [], "deleted": [] },
    "notes": { "created": [], "updated": [], "deleted": [] },
    "signatures": { "created": [], "updated": [], "deleted": [] }
  },
  "timestamp": 1763524000000
}
```

---

## 🔄 Schema Migration API Calls

When a client upgrades from one schema version to another, use the `previousSchemaVersion` parameter to trigger migration behavior.

### How Migration Works

**Key Logic:**
```ruby
# Check if this table is newly introduced (schema migration scenario)
table_introduction_version = SchemaVersionManager.table_introduction_version(table_name)
is_newly_introduced_table = previous_schema_version && 
                            previous_schema_version < table_introduction_version && 
                            schema_version >= table_introduction_version

if is_newly_introduced_table
  # Return ALL existing records (not just new ones)
  all_records = model_class.where("sync_enabled = 1")
  created = all_records.map { |record| serialize_record(record) }
else
  # Normal incremental sync (only changes since last pull)
  # ...
end
```

### Migration Example: v25 → v26

**Scenario:** Client was on v25, now upgrading to v26

**Step 1: Last pull on v25**
```bash
POST /api/v1/sync/pull/1763523784991?schemaVersion=25
```

**Response:** Returns 8 tables, timestamp = `1763523900747`

**Step 2: Client upgrades to v26 - Migration pull**
```bash
POST /api/v1/sync/pull/1763523900747?schemaVersion=26&previousSchemaVersion=25
```

**What Happens:**

1. **v25 tables** (devices, events, sites, etc.):
   - Normal incremental sync (only changes since `1763523900747`)

2. **v26 tables** (jobs, floors, notes, signatures, etc.):
   - **ALL records** returned in "created" block
   - Because client never had these tables before

**Response:**
```json
{
  "changes": {
    "devices": {
      "created": [],
      "updated": [/* only devices changed since 1763523900747 */],
      "deleted": []
    },
    "events": {
      "created": [],
      "updated": [/* only events changed since 1763523900747 */],
      "deleted": []
    },
    // ... other v25 tables with incremental changes
    "jobs": {
      "created": [/* ALL existing jobs */],
      "updated": [],
      "deleted": []
    },
    "notes": {
      "created": [/* ALL existing notes */],
      "updated": [],
      "deleted": []
    },
    "signatures": {
      "created": [/* ALL existing signatures */],
      "updated": [],
      "deleted": []
    }
    // ... other v26 tables with ALL records
  },
  "timestamp": 1763523900748
}
```

**Step 3: Next pull - Normal incremental sync**
```bash
POST /api/v1/sync/pull/1763523900748?schemaVersion=26
```

**Response:** Only changes after `1763523900748` (normal incremental sync)

### Migration Example: v25 → v29 (Future Version)

**Request:**
```bash
POST /api/v1/sync/pull/1234567890?schemaVersion=29&previousSchemaVersion=25
```

**What Happens:**

1. **v25 tables** (devices, events, etc.):
   - Normal incremental sync (only changes since last pull)

2. **v26 tables** (jobs, notes, signatures, etc.):
   - **ALL records** returned in "created" block (client never had these)

3. **v29 tables** (new_table_1, new_table_2, etc.):
   - **ALL records** returned in "created" block (client never had these)

**Result:** Client automatically gets all missing tables from all intermediate versions!

---

## 📁 Configuration File

**Location:** `config/schema_versions.yml`

This YAML file defines which tables are available in each schema version.

### Current Configuration

```yaml
25:
  tables:
    - devices
    - events
    - sites
    - systems
    - inspections
    - device_inspections
    - cf_templates
    - device_types
  description: "Base schema with core tables"

26:
  tables:
    - devices
    - events
    - sites
    - systems
    - inspections
    - device_inspections
    - cf_templates
    - device_types
    - jobs
    - floors
    - job_labels
    - job_status_options
    - notes
    - signatures
  description: "Added job management and notes/signatures"
```

### How Tables Are Determined

The system automatically determines which version a table was introduced in by scanning the YAML file:

- **First version that includes the table** = Introduction version
- Example: `jobs` appears first in v26 → Introduction version = 26
- Example: `devices` appears first in v25 → Introduction version = 25

---

## ➕ Adding a New Schema Version

### Step-by-Step Guide

#### Example: Adding Schema Version 29

**Step 1:** Edit `config/schema_versions.yml`

```yaml
25:
  tables:
    - devices
    - events
    - sites
    - systems
    - inspections
    - device_inspections
    - cf_templates
    - device_types
  description: "Base schema with core tables"

26:
  tables:
    - devices
    - events
    - sites
    - systems
    - inspections
    - device_inspections
    - cf_templates
    - device_types
    - jobs
    - floors
    - job_labels
    - job_status_options
    - notes
    - signatures
  description: "Added job management and notes/signatures"

29:
  tables:
    - devices
    - events
    - sites
    - systems
    - inspections
    - device_inspections
    - cf_templates
    - device_types
    - jobs
    - floors
    - job_labels
    - job_status_options
    - notes
    - signatures
    - reports          # ← New table in v29
    - notifications    # ← New table in v29
  description: "Added reporting and notification features"
```

**Step 2:** Create database migrations

```bash
bin/rails generate migration CreateReports
bin/rails generate migration CreateNotifications
```

**Step 3:** Create ActiveRecord models

```ruby
# app/models/report.rb
class Report < ApplicationRecord
  self.primary_key = "id"
  
  validates :id, presence: true, uniqueness: true
  # ... other validations and code
end

# app/models/notification.rb
class Notification < ApplicationRecord
  self.primary_key = "id"
  
  validates :id, presence: true, uniqueness: true
  # ... other validations and code
end
```

**Step 4:** Add to SYNC_TABLES in controller

```ruby
# app/controllers/api/v1/sync_controller.rb
SYNC_TABLES = {
  devices: Device,
  events: Event,
  # ... existing tables
  reports: Report,              # ← Add new table
  notifications: Notification   # ← Add new table
}.freeze
```

**Step 5:** Restart the server

```bash
# Restart to load new YAML configuration
bin/rails server
```

**That's it!** The system automatically:
- ✅ Filters tables based on schema version
- ✅ Handles migrations (v25 → v29, v26 → v29, etc.)
- ✅ Returns correct tables in API responses

---

## 🛠️ SchemaVersionManager API

The `SchemaVersionManager` module provides helper methods for working with schema versions.

### Get tables for a version
```ruby
SchemaVersionManager.tables_for_version(25)
# => ["devices", "events", "sites", "systems", "inspections", "device_inspections", "cf_templates", "device_types"]

SchemaVersionManager.tables_for_version(26)
# => ["devices", "events", ..., "jobs", "floors", "notes", "signatures", ...]
```

### Get introduction version for a table
```ruby
SchemaVersionManager.table_introduction_version("jobs")
# => 26

SchemaVersionManager.table_introduction_version("devices")
# => 25
```

### Check if table is available in version
```ruby
SchemaVersionManager.table_available_in_version?("jobs", 25)
# => false

SchemaVersionManager.table_available_in_version?("jobs", 26)
# => true

SchemaVersionManager.table_available_in_version?("devices", 25)
# => true
```

### Get latest version
```ruby
SchemaVersionManager.latest_version
# => 26
```

### Get all available versions
```ruby
SchemaVersionManager.available_versions
# => [25, 26]
```

### Get version description
```ruby
SchemaVersionManager.version_description(26)
# => "Added job management and notes/signatures"
```

---

## 🧪 Testing Schema Versions

### Test v25 (8 tables)
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=25" | jq '.changes | keys'
# Expected: ["devices", "events", "sites", "systems", "inspections", "device_inspections", "cf_templates", "device_types"]
```

### Test v26 (14 tables)
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26" | jq '.changes | keys'
# Expected: All 14 tables including jobs, floors, notes, signatures, etc.
```

### Test Migration v25 → v26
```bash
# Step 1: Last pull on v25
TIMESTAMP=$(curl -s -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=25" | jq -r '.timestamp')

# Step 2: Migration pull (v25 → v26)
curl -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP?schemaVersion=26&previousSchemaVersion=25" | jq

# Expected:
# - v25 tables: incremental changes only
# - v26 tables: ALL records in "created" block
```

### Test Migration v25 → v29 (Future)
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=29&previousSchemaVersion=25" | jq '.changes | keys'
# Expected: All tables including new v29 tables
```

### Test Full Response Structure
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26" | jq
# Expected: Full response with all tables, even if empty arrays
```

---

## 📊 Version Comparison

| Schema Version | Tables Count | Tables Included |
|----------------|--------------|-----------------|
| **25** | 8 | devices, events, sites, systems, inspections, device_inspections, cf_templates, device_types |
| **26** | 14 | All v25 tables + jobs, floors, job_labels, job_status_options, notes, signatures |
| **29** (example) | 16 | All v26 tables + reports, notifications |

---

## ✅ Best Practices

1. **Always include all previous tables** in new schema versions
   - v29 should include all v26 tables + new ones
   - Don't remove tables from newer versions

2. **Use descriptive descriptions** in YAML
   - Helps understand what changed in each version
   - Example: "Added job management and notes/signatures"

3. **Test migrations** before deploying
   - Test v25 → v29, v26 → v29, etc.
   - Verify all new tables return ALL records in "created" block

4. **Keep versions sequential**
   - Don't skip versions (25, 26, 27, 28, 29...)
   - Makes it easier to track changes

5. **Document breaking changes**
   - If a table is removed, note it in the description
   - Consider deprecation warnings

6. **Restart server after YAML changes**
   - YAML file is loaded at application startup
   - Changes require server restart

7. **Match table names exactly**
   - Table names in YAML must match SYNC_TABLES hash keys
   - Use snake_case consistently

---

## 🔍 Internal Architecture

### How It Works

1. **YAML File** (`config/schema_versions.yml`)
   - Defines which tables are in each version
   - Loaded once at application startup

2. **SchemaVersionManager** (`app/models/concerns/schema_version_manager.rb`)
   - Reads YAML and provides helper methods
   - Determines table introduction versions
   - Checks table availability

3. **SyncController** (`app/controllers/api/v1/sync_controller.rb`)
   - Uses manager to filter tables based on client's schema version
   - Handles migration logic for newly introduced tables

### Key Code Flow

```
Client Request: POST /api/v1/sync/pull/0?schemaVersion=26
       ↓
SyncController#pull
       ↓
pull_changes(last_pulled_at, schema_version, previous_schema_version)
       ↓
Loop through SYNC_TABLES
       ↓
For each table:
  ┌─────────────────────────────────────────────┐
  │ SchemaVersionManager.table_available_in_    │
  │ version?(table_name, schema_version)        │
  └─────────────────────────────────────────────┘
       ↓
  Available? ──NO──→ SKIP ❌
       │
      YES
       ↓
  Check if newly introduced (migration):
  ┌─────────────────────────────────────────────┐
  │ previous_schema_version <                    │
  │   table_introduction_version &&              │
  │ schema_version >= table_introduction_version │
  └─────────────────────────────────────────────┘
       ↓
  Newly introduced? ──YES──→ Return ALL records in "created"
       │
       NO
       ↓
  Return incremental changes (created/updated since last_pulled_at)
       ↓
Add to response
       ↓
Final Response: All available tables (respecting schema version)
```

---

## 📚 Related Files

- `config/schema_versions.yml` - Schema version definitions
- `app/models/concerns/schema_version_manager.rb` - Manager module
- `app/controllers/api/v1/sync_controller.rb` - Uses the manager
- `API_DOCUMENTATION.md` - Complete API reference

---

## 🚨 Important Notes

- **YAML file is loaded once** at application startup
- **Restart server** after changing YAML file
- **Always include all previous tables** in new versions
- **Table names must match** between YAML and SYNC_TABLES hash
- **Migration only works** when `previousSchemaVersion` is provided
- **Initial sync** (timestamp = 0) always returns ALL records for available tables

---

**Last Updated**: November 18, 2024
