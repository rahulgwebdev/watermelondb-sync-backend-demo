# WatermelonDB Sync API Documentation

Complete API reference for the WatermelonDB sync backend.

## Base URL

```
http://localhost:3000/api/v1
```

Production: `https://staging.forz.io/api/v1`

---

## Endpoints Overview

| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/sync/pull/:timestamp` | Pull changes from server |
| `POST` | `/sync/push` | Push local changes to server |
| `POST` | `/sync` | Combined push and pull (optional) |

---

## 1. Pull Changes Endpoint

### `POST /api/v1/sync/pull/:timestamp`

Retrieves changes from the server since the last sync timestamp.

### URL Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `timestamp` | integer | Yes | Last pulled timestamp in milliseconds (from previous response) |

### Query Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `schemaVersion` or `schema_version` | integer | Yes | Current client schema version (e.g., 25, 26) |
| `previousSchemaVersion` or `previous_schema_version` | integer | No | Previous client schema version (for migration detection) |

### Request Examples

#### Initial Sync (First Time)
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26"
```

#### Incremental Sync (Normal)
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/1763523900747?schemaVersion=26"
```

#### Schema Migration (v25 → v26)
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/1763523900747?schemaVersion=26&previousSchemaVersion=25"
```

### Response Format

```json
{
  "changes": {
    "table_name": {
      "created": [...],
      "updated": [...],
      "deleted": [...]
    }
  },
  "timestamp": 1763523900747
}
```

### Response Details

#### Schema Version 25
Returns **8 tables**:
- `devices`
- `events`
- `sites`
- `systems`
- `inspections`
- `device_inspections`
- `cf_templates`
- `device_types`

**Example Response (v25):**
```json
{
  "changes": {
    "devices": {
      "created": [
        {
          "id": "device-123",
          "barcode": "ABC123",
          "device_type": "Fire Extinguisher",
          "location": "Floor 1",
          "system_id": "system-456",
          "sync_timestamp": 1763523000000,
          "sync_enabled": 1,
          "created_at": 1763523000000,
          "updated_at": 1763523000000
        }
      ],
      "updated": [],
      "deleted": []
    },
    "events": { "created": [], "updated": [], "deleted": [] },
    "sites": { "created": [], "updated": [], "deleted": [] },
    "systems": { "created": [], "updated": [], "deleted": [] },
    "inspections": { "created": [], "updated": [], "deleted": [] },
    "device_inspections": { "created": [], "updated": [], "deleted": [] },
    "cf_templates": { "created": [], "updated": [], "deleted": [] },
    "device_types": { "created": [], "updated": [], "deleted": [] }
  },
  "timestamp": 1763523900747
}
```

#### Schema Version 26
Returns **14 tables** (adds 6 new tables):
- All v25 tables PLUS:
- `jobs`
- `floors`
- `job_labels`
- `job_status_options`
- `notes`
- `signatures`

**Example Response (v26):**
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
  "timestamp": 1763523900747
}
```

### Behavior by Scenario

#### Scenario 1: Initial Sync (`timestamp = 0`)
- Returns ALL records from all tables in `created` block
- Use for first-time sync

#### Scenario 2: Normal Incremental Sync
- Returns only records changed since `timestamp`:
  - **created**: Records created after timestamp
  - **updated**: Records updated after timestamp (but created before)
  - **deleted**: Records deleted after timestamp

#### Scenario 3: Schema Migration (v25 → v26)
When `previousSchemaVersion=25` and `schemaVersion=26`:
- **Existing tables (v25)**: Normal incremental sync
- **New tables (v26)**: Returns ALL existing records in `created` block
  - This includes `jobs`, `floors`, `job_labels`, `job_status_options`, `notes`, `signatures`

**Example Migration Response:**
```json
{
  "changes": {
    "devices": { "created": [], "updated": [], "deleted": [] },
    "notes": {
      "created": [
        { "id": "note-1", ... },  // ALL existing notes
        { "id": "note-2", ... },
        { "id": "note-3", ... }
      ],
      "updated": [],
      "deleted": []
    },
    "signatures": {
      "created": [
        { "id": "sig-1", ... },  // ALL existing signatures
        { "id": "sig-2", ... }
      ],
      "updated": [],
      "deleted": []
    }
  },
  "timestamp": 1763523900748
}
```

### Status Codes

| Code | Description |
|------|-------------|
| `200` | Success |
| `500` | Server error |

---

## 2. Push Changes Endpoint

### `POST /api/v1/sync/push`

Sends local changes from the client to the server.

### Headers

```
Content-Type: application/json
```

### Request Body

**Note**: WatermelonDB includes `lastPulledAt` in push requests. This is optional but recommended.

```json
{
  "changes": {
    "table_name": {
      "created": [...],
      "updated": [...],
      "deleted": [...]
    }
  },
  "lastPulledAt": 1763532816765
}
```

### Request Examples

#### Create New Device (WatermelonDB Format)
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "devices": {
        "created": [
          {
            "id": "4c589abe-4c58-7d3a-a2f6-592eb71ae981",
            "barcode": "TEST-001",
            "device_type": "Fire Extinguisher",
            "location": "Floor 3 - Room 301",
            "system_id": "system-456",
            "custom_fields": "{\"308\":\"Value\"}",
            "created_at": 1763524000000,
            "updated_at": 1763524000000,
            "template": false,
            "template_name": null,
            "inspection_due_dates": "[{\"inspection_type\":\"Visual\",\"due_date\":\"2025-11-19\"}]"
          }
        ],
        "updated": [],
        "deleted": []
      },
      "events": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "sites": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "systems": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "inspections": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "device_inspections": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "cf_templates": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "device_types": {
        "created": [],
        "updated": [],
        "deleted": []
      }
    },
    "lastPulledAt": 1763524000000
  }'
```

#### Update Existing Device (WatermelonDB Format)
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "devices": {
        "created": [],
        "updated": [
          {
            "id": "0ae38ff8-0ae3-735e-b0ed-681c2b300737",
            "barcode": "TEST-001-UPDATED",
            "device_type": "Fire Extinguisher",
            "location": "Floor 4 - Room 401",
            "system_id": "system-456",
            "custom_fields": "{\"308\":\"Updated Value\"}",
            "created_at": 1763524000000,
            "updated_at": 1763524100000,
            "template": false,
            "template_name": null,
            "inspection_due_dates": "[{\"inspection_type\":\"Visual\",\"due_date\":\"2025-11-19\"}]"
          }
        ],
        "deleted": []
      },
      "events": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "sites": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "systems": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "inspections": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "device_inspections": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "cf_templates": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "device_types": {
        "created": [],
        "updated": [],
        "deleted": []
      }
    },
    "lastPulledAt": 1763524100000
  }'
```

#### Delete Device (Soft Delete - WatermelonDB Format)
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "devices": {
        "created": [],
        "updated": [],
        "deleted": ["4c589abe-4c58-7d3a-a2f6-592eb71ae981"]
      },
      "events": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "sites": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "systems": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "inspections": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "device_inspections": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "cf_templates": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "device_types": {
        "created": [],
        "updated": [],
        "deleted": []
      }
    },
    "lastPulledAt": 1763524200000
  }'
```

#### Real-World WatermelonDB Push Example
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "devices": {
        "created": [
          {
            "id": "4c589abe-4c58-7d3a-a2f6-592eb71ae981",
            "barcode": "Bbvgjg",
            "device_type": "Device Type 3",
            "location": "Hhh",
            "system_id": "125088",
            "custom_fields": "{\"308\":\"Meh\"}",
            "created_at": 1763532754007,
            "updated_at": 1763532754007,
            "template": false,
            "template_name": null,
            "inspection_due_dates": "[{\"inspection_type\":\"Visual\",\"due_date\":\"2025-11-19\"}]"
          },
          {
            "id": "e84c9abe-e84c-7c3c-9cd8-828224f41dbf",
            "barcode": "Kjgggcvg",
            "device_type": "Device Type 2 nh",
            "location": "Vvvh",
            "system_id": "125088",
            "custom_fields": "{\"308\":\"B/c\"}",
            "created_at": 1763532793932,
            "updated_at": 1763532793932,
            "template": false,
            "template_name": null,
            "inspection_due_dates": "[{\"inspection_type\":\"Visual\",\"due_date\":\"2025-11-19\"}]"
          }
        ],
        "updated": [
          {
            "id": "0ae38ff8-0ae3-735e-b0ed-681c2b300737",
            "barcode": " H hhh gggg",
            "device_type": "Device Type 4ffff",
            "location": "B th",
            "system_id": "125088",
            "custom_fields": "{\"308\":\"Hggh\",\"309\":\"Bibb\"}",
            "created_at": 1763351988963,
            "updated_at": 1763532815636,
            "template": false,
            "template_name": null,
            "inspection_due_dates": "[{\"inspection_type\":\"Visual\",\"due_date\":\"2025-11-16\"}]"
          }
        ],
        "deleted": []
      },
      "events": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "sites": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "systems": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "inspections": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "device_inspections": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "cf_templates": {
        "created": [],
        "updated": [],
        "deleted": []
      },
      "device_types": {
        "created": [],
        "updated": [],
        "deleted": []
      }
    },
    "lastPulledAt": 1763532816765
  }'
```

### Response Format

**Success:**
```json
{
  "success": true
}
```

**Error:**
```json
{
  "error": "Error message here"
}
```

### Status Codes

| Code | Description |
|------|-------------|
| `200` | Success |
| `500` | Server error |

### Notes

- **Timestamps**: All timestamps must be in milliseconds (JavaScript format)
- **ID Format**: Use UUID strings for all record IDs (e.g., `"4c589abe-4c58-7d3a-a2f6-592eb71ae981"`)
- **Boolean Values**: Use `true`/`false` (not `1`/`0`) for boolean fields like `template`
- **Null Values**: Use `null` (not empty strings) for optional fields
- **All Tables**: WatermelonDB includes all tables in push payload, even if empty
- **lastPulledAt**: Included in push requests (optional but recommended)
- **Deletes**: Deleted records are permanently removed from the database
- **Transaction**: All changes in a single push request are processed in a transaction
- **JSON Strings**: Fields like `custom_fields` and `inspection_due_dates` are JSON strings, not objects

---

## 3. Combined Sync Endpoint (Optional)

### `POST /api/v1/sync`

Combines push and pull operations in a single request.

### Headers

```
Content-Type: application/json
```

### Request Body

```json
{
  "lastPulledAt": 0,
  "schemaVersion": 26,
  "previousSchemaVersion": 25,
  "changes": {
    "table_name": {
      "created": [...],
      "updated": [...],
      "deleted": [...]
    }
  }
}
```

### Request Example

```bash
curl -X POST http://localhost:3000/api/v1/sync \
  -H "Content-Type: application/json" \
  -d '{
    "lastPulledAt": 1763523900747,
    "schemaVersion": 26,
    "previousSchemaVersion": 25,
    "changes": {
      "devices": {
        "created": [
          {
            "id": "device-new",
            "barcode": "NEW-001",
            "device_type": "Test",
            "location": "Test",
            "system_id": "system-001",
            "template": 0,
            "sync_timestamp": 1763524000000,
            "sync_enabled": 1,
            "created_at": 1763524000000,
            "updated_at": 1763524000000
          }
        ],
        "updated": [],
        "deleted": []
      }
    }
  }'
```

### Response Format

Same as Pull endpoint - returns changes and timestamp.

---

## Complete Workflow Examples

### Example 1: First Time Setup (v26)

```bash
# Step 1: Initial pull - get all data
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26" | jq

# Response includes timestamp: 1763524000000

# Step 2: Make local changes and push
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "devices": {
        "created": [
          {
            "id": "device-local-001",
            "barcode": "LOCAL-001",
            "device_type": "Test",
            "location": "Local",
            "system_id": "system-001",
            "template": 0,
            "sync_timestamp": 1763524100000,
            "sync_enabled": 1,
            "created_at": 1763524100000,
            "updated_at": 1763524100000
          }
        ],
        "updated": [],
        "deleted": []
      }
    }
  }'

# Step 3: Pull again to get server changes
curl -X POST "http://localhost:3000/api/v1/sync/pull/1763524000000?schemaVersion=26" | jq
```

### Example 2: Schema Migration (v25 → v26)

```bash
# Step 1: Client on v25 - last pull
curl -X POST "http://localhost:3000/api/v1/sync/pull/1763523784991?schemaVersion=25" | jq

# Response: timestamp = 1763523900747, 8 tables returned

# Step 2: Client upgrades to v26 - pull with migration flag
curl -X POST "http://localhost:3000/api/v1/sync/pull/1763523900747?schemaVersion=26&previousSchemaVersion=25" | jq

# Response: 
# - 14 tables returned (all tables)
# - New tables (notes, signatures, jobs, etc.) have ALL records in "created"
# - Existing tables have incremental changes only
# - timestamp = 1763523900748

# Step 3: Next pull - normal incremental sync
curl -X POST "http://localhost:3000/api/v1/sync/pull/1763523900748?schemaVersion=26&previousSchemaVersion=26" | jq

# Response: Only changes after 1763523900748
```

### Example 3: Regular Sync Cycle

```bash
# Client pulls every 5 minutes

# Pull 1
TIMESTAMP1=$(curl -s -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26" | jq -r '.timestamp')
echo "Last sync: $TIMESTAMP1"

# ... wait 5 minutes, make local changes ...

# Push local changes
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{...}'

# Pull 2
TIMESTAMP2=$(curl -s -X POST "http://localhost:3000/api/v1/sync/pull/$TIMESTAMP1?schemaVersion=26" | jq -r '.timestamp')
echo "Last sync: $TIMESTAMP2"

# ... repeat ...
```

---

## Schema Version Reference

### Version 25 Tables (8 tables)
- `devices`
- `events`
- `sites`
- `systems`
- `inspections`
- `device_inspections`
- `cf_templates`
- `device_types`

### Version 26 Tables (14 tables - adds 6 new)
All v25 tables PLUS:
- `jobs` (v26)
- `floors` (v26)
- `job_labels` (v26)
- `job_status_options` (v26)
- `notes` (v26)
- `signatures` (v26)

---

## Error Handling

### Schema Version Mismatch

**Request:**
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=10"
```

**Response (400):**
```json
{
  "error": "Schema migration required",
  "schemaVersion": 26,
  "changes": {}
}
```

### Server Error

**Response (500):**
```json
{
  "error": "Internal server error message"
}
```

---

## Timestamp Format

- **Format**: Unix timestamp in milliseconds (JavaScript format)
- **Example**: `1763523900747`
- **Conversion**:
  - JavaScript: `Date.now()` or `new Date().getTime()`
  - Ruby: `(Time.now.to_f * 1000).to_i`
  - Bash: `date +%s000`

---

## Best Practices

1. **Always use the timestamp from the last response** for the next pull
2. **Include previousSchemaVersion** when upgrading schema versions
3. **Handle empty arrays** - all tables are always returned, even if empty
4. **Use transactions** - push multiple tables in one request for consistency
5. **Handle errors gracefully** - check response status and error messages
6. **Store timestamps** - persist the last pulled timestamp locally

---

## Testing Commands

### Quick Test Script

```bash
#!/bin/bash

BASE_URL="http://localhost:3000/api/v1"

# Test 1: Initial pull
echo "Test 1: Initial pull"
curl -s -X POST "$BASE_URL/sync/pull/0?schemaVersion=26" | jq '.timestamp'

# Test 2: Push a device
echo "Test 2: Push device"
curl -X POST "$BASE_URL/sync/push" \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "devices": {
        "created": [{
          "id": "test-device",
          "barcode": "TEST",
          "device_type": "Test",
          "location": "Test",
          "system_id": "system-1",
          "template": 0,
          "sync_timestamp": '$(date +%s000)',
          "sync_enabled": 1,
          "created_at": '$(date +%s000)',
          "updated_at": '$(date +%s000)'
        }],
        "updated": [],
        "deleted": []
      }
    }
  }'

# Test 3: Pull again
echo "Test 3: Pull changes"
TIMESTAMP=$(curl -s -X POST "$BASE_URL/sync/pull/0?schemaVersion=26" | jq -r '.timestamp')
curl -s -X POST "$BASE_URL/sync/pull/$TIMESTAMP?schemaVersion=26" | jq
```

---

## Support

For issues or questions:
- Check server logs: `log/development.log`
- Verify database: `bin/rails console`
- Test endpoints individually
- Review error messages in responses

---

**Last Updated**: November 18, 2024  
**API Version**: 1.0  
**Schema Version**: 26

