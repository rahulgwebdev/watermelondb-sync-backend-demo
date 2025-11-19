# ✅ Schema Version & Migration Implementation Checklist

This checklist verifies that schema version filtering and migration features work correctly after implementation. Your existing sync API should already handle basic pull/push operations.

---

## 1. Schema Version Filtering (Basic)

### Test: Schema Version 25 (8 tables)
- [ ] Pull with `schema_version=25` returns exactly 8 tables:
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=25" | jq '.changes | keys'
  ```
  **Expected:** `["devices", "events", "sites", "systems", "inspections", "device_inspections", "cf_templates", "device_types"]`

- [ ] v26 tables are **excluded** from response:
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=25" | jq '.changes | has("jobs")'
  ```
  **Expected:** `false` (jobs, floors, notes, signatures, etc. should NOT appear)

### Test: Schema Version 26 (14 tables)
- [ ] Pull with `schema_version=26` returns all 14 tables:
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=26" | jq '.changes | keys'
  ```
  **Expected:** All 14 tables including jobs, floors, job_labels, job_status_options, notes, signatures



---

## 2. Schema Migration Flow (previous_schema_version)

### Test: Migration from v25 → v26

**Step 1: Simulate client on v25**
- [ ] Last pull on v25 captures timestamp:
  ```bash
  TIMESTAMP_V25=$(curl -s -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=25" | jq -r '.timestamp')
  echo "Last pull on v25: $TIMESTAMP_V25"
  ```
  **Expected:** Valid timestamp (e.g., `1763523900747`)

**Step 2: Migration pull (v25 → v26)**
- [ ] Migration request includes `previous_schema_version=25`:
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP_V25?schema_version=26&previous_schema_version=25" | jq
  ```

- [ ] **Newly introduced tables (v26) return ALL records in `created`:**
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP_V25?schema_version=26&previous_schema_version=25" | \
    jq '.changes.jobs.created | length'
  ```
  **Expected:** All existing jobs (not just new ones since timestamp)

  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP_V25?schema_version=26&previous_schema_version=25" | \
    jq '.changes.notes.created | length'
  ```
  **Expected:** All existing notes

  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP_V25?schema_version=26&previous_schema_version=25" | \
    jq '.changes.signatures.created | length'
  ```
  **Expected:** All existing signatures

- [ ] **Existing tables (v25) return only incremental changes:**
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP_V25?schema_version=26&previous_schema_version=25" | \
    jq '.changes.devices.created | length'
  ```
  **Expected:** Only devices created/updated since `$TIMESTAMP_V25` (not all devices)

- [ ] All 14 tables are present in response:
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP_V25?schema_version=26&previous_schema_version=25" | \
    jq '.changes | keys | length'
  ```
  **Expected:** `14`

**Step 3: Next pull (normal incremental)**
- [ ] After migration, next pull behaves normally:
  ```bash
  TIMESTAMP_V26=$(curl -s -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP_V25?schema_version=26&previous_schema_version=25" | jq -r '.timestamp')
  curl -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP_V26?schema_version=26" | jq '.changes.jobs.created | length'
  ```
  **Expected:** Only jobs created/updated since `$TIMESTAMP_V26` (not all jobs)

### Test: Query Parameter Variations for Migration
- [ ] Accepts `previous_schema_version` (camelCase):
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=26&previous_schema_version=25" | jq '.changes | keys | length'
  ```
  **Expected:** `14` with all v26 tables in `created`

- [ ] Accepts `previous_schema_version` (snake_case):
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=26&previous_schema_version=25" | jq '.changes | keys | length'
  ```
  **Expected:** `14` with all v26 tables in `created`

### Test: Migration Edge Cases
- [ ] Migration from same version (no-op):
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=26&previous_schema_version=26" | jq '.changes.jobs.created | length'
  ```
  **Expected:** All jobs (normal initial sync, not migration)

- [ ] Migration skipping versions (v25 → v29, if v29 exists):
  ```bash
  # After adding v29 to schema_versions.yml
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=29&previous_schema_version=25" | jq '.changes | keys'
  ```
  **Expected:** All tables including v26 and v29 tables, with v26+v29 tables returning ALL records in `created`

---

## 3. Schema Configuration Management

### Test: YAML Configuration
- [ ] `config/schema_versions.yml` exists and is valid YAML:
  ```bash
  ruby -ryaml -e "YAML.load_file('config/schema_versions.yml')"
  ```
  **Expected:** No errors

- [ ] Schema version 25 defined with 8 tables:
  ```bash
  bin/rails runner "puts SchemaVersionManager.tables_for_version(25).inspect"
  ```
  **Expected:** `["devices", "events", "sites", "systems", "inspections", "device_inspections", "cf_templates", "device_types"]`

- [ ] Schema version 26 defined with 14 tables:
  ```bash
  bin/rails runner "puts SchemaVersionManager.tables_for_version(26).inspect"
  ```
  **Expected:** All 14 tables including jobs, floors, notes, signatures, etc.

### Test: SchemaVersionManager Methods
- [ ] `table_introduction_version` correctly identifies table versions:
  ```bash
  bin/rails runner "puts SchemaVersionManager.table_introduction_version('devices')"
  ```
  **Expected:** `25`

  ```bash
  bin/rails runner "puts SchemaVersionManager.table_introduction_version('jobs')"
  ```
  **Expected:** `26`

- [ ] `table_available_in_version?` works correctly:
  ```bash
  bin/rails runner "puts SchemaVersionManager.table_available_in_version?('jobs', 25)"
  ```
  **Expected:** `false`

  ```bash
  bin/rails runner "puts SchemaVersionManager.table_available_in_version?('jobs', 26)"
  ```
  **Expected:** `true`

- [ ] `latest_version` returns current highest version:
  ```bash
  bin/rails runner "puts SchemaVersionManager.latest_version"
  ```
  **Expected:** `26` (or current highest)

### Test: Adding New Schema Version
- [ ] After adding v29 to `schema_versions.yml` and restarting server:
  ```bash
  # Edit config/schema_versions.yml, add v29 with new tables
  # Restart server: bin/rails server
  ```
  - [ ] v29 tables only appear when `schema_version=29`:
    ```bash
    curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=26" | jq '.changes | has("new_table")'
    ```
    **Expected:** `false`

    ```bash
    curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=29" | jq '.changes | has("new_table")'
    ```
    **Expected:** `true`

---

## 4. Integration with Existing Sync API

### Test: Schema Version Works with Incremental Sync
- [ ] Pull with timestamp respects schema version:
  ```bash
  # Initial pull
  TIMESTAMP=$(curl -s -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=26" | jq -r '.timestamp')
  
  # Create/update a device (via push or direct DB)
  # Then pull again
  curl -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP?schema_version=26" | jq '.changes.devices.created | length'
  ```
  **Expected:** Only devices created/updated since timestamp (incremental sync still works)

- [ ] Schema version filtering works with incremental sync:
  ```bash
  # Pull v25 with timestamp
  curl -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP?schema_version=25" | jq '.changes | keys'
  ```
  **Expected:** Only 8 tables (v26 tables excluded even if they have changes)

### Test: Schema Version with Push API
- [ ] Push API still works (schema version doesn't affect push):
  ```bash
  curl -X POST http://localhost:3000/api/v1/sync/push \
    -H "Content-Type: application/json" \
    -d '{"changes": {"devices": {"created": [{"id": "test-001", ...}]}}}'
  ```
  **Expected:** `{"success": true}` (push should work regardless of schema version)

---

## 5. Edge Cases & Error Handling

### Test: Invalid Schema Versions
- [ ] Very old schema version (e.g., v10) returns empty or handles gracefully:
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=10" | jq
  ```
  **Expected:** Either empty changes or error message (document expected behavior)

- [ ] Future schema version (e.g., v99) returns latest available:
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=99" | jq '.changes | keys | length'
  ```
  **Expected:** Should return latest available version (26) or handle gracefully

### Test: Missing Parameters
- [ ] Missing `schema_version` defaults to 1:
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0" | jq '.changes | keys | length'
  ```
  **Expected:** Tables available in v1 (or document expected default)

- [ ] Missing `previous_schema_version` during migration (should work as normal sync):
  ```bash
  curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=26" | jq '.changes.jobs.created | length'
  ```
  **Expected:** All jobs (normal initial sync, not migration)

---

## 6. Data Verification

### Test: Migration Returns Correct Data
- [ ] Verify migration actually returns ALL records for new tables:
  ```bash
  # Count jobs in database
  JOB_COUNT=$(bin/rails runner "puts Job.count")
  
  # Migration pull
  MIGRATION_JOBS=$(curl -s -X POST "http://localhost:3000/api/v1/sync/pull/0?schema_version=26&previous_schema_version=25" | \
    jq '.changes.jobs.created | length')
  
  echo "DB has $JOB_COUNT jobs, migration returned $MIGRATION_JOBS"
  ```
  **Expected:** `$MIGRATION_JOBS == $JOB_COUNT` (all jobs returned)

- [ ] Verify existing tables only return incremental changes:
  ```bash
  # Count all devices
  DEVICE_COUNT=$(bin/rails runner "puts Device.count")
  
  # Migration pull (with recent timestamp)
  RECENT_TIMESTAMP=$(date +%s)000
  MIGRATION_DEVICES=$(curl -s -X POST "http://localhost:3000/api/v1/sync/pull/$RECENT_TIMESTAMP?schema_version=26&previous_schema_version=25" | \
    jq '.changes.devices.created | length')
  
  echo "DB has $DEVICE_COUNT devices, migration returned $MIGRATION_DEVICES"
  ```
  **Expected:** `$MIGRATION_DEVICES < $DEVICE_COUNT` (only recent changes, not all)

---

## 7. Documentation Verification

- [ ] `SCHEMA_VERSION_GUIDE.md` explains migration flow clearly
- [ ] `API_DOCUMENTATION.md` includes migration examples
- [ ] Code comments explain `previous_schema_version` parameter usage
- [ ] README mentions schema version support

---

## Quick Test Script

Run this complete test sequence:

```bash
#!/bin/bash
BASE_URL="http://localhost:3000/api/v1"

echo "=== Test 1: Schema v25 (8 tables) ==="
curl -s -X POST "$BASE_URL/sync/pull/0?schema_version=25" | jq '.changes | keys | length'
# Expected: 8

echo "=== Test 2: Schema v26 (14 tables) ==="
curl -s -X POST "$BASE_URL/sync/pull/0?schema_version=26" | jq '.changes | keys | length'
# Expected: 14

echo "=== Test 3: Migration v25 → v26 ==="
TIMESTAMP=$(curl -s -X POST "$BASE_URL/sync/pull/0?schema_version=25" | jq -r '.timestamp')
curl -s -X POST "$BASE_URL/sync/pull/$TIMESTAMP?schema_version=26&previous_schema_version=25" | \
  jq '{tables: (.changes | keys | length), jobs_all: (.changes.jobs.created | length), devices_incremental: (.changes.devices.created | length)}'
# Expected: {tables: 14, jobs_all: <all jobs>, devices_incremental: <only recent>}

echo "=== Test 4: Next pull (normal incremental) ==="
NEW_TIMESTAMP=$(curl -s -X POST "$BASE_URL/sync/pull/$TIMESTAMP?schema_version=26&previous_schema_version=25" | jq -r '.timestamp')
curl -s -X POST "$BASE_URL/sync/pull/$NEW_TIMESTAMP?schema_version=26" | \
  jq '.changes.jobs.created | length'
# Expected: Only jobs created since NEW_TIMESTAMP
```

---

**Note:** This checklist assumes your existing sync API handles:
- Basic pull/push operations
- Timestamp management
- Data serialization
- Error handling

Focus implementation on the schema version filtering and migration logic only.
