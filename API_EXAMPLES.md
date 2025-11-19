# WatermelonDB Sync API Examples

This document provides practical examples for using the WatermelonDB Sync API.

## Base URL

```
http://localhost:3000/api/v1
```

## Authentication

Currently, the API does not require authentication. In production, you should add authentication middleware.

## Examples

### 1. Initial Sync (Pull All Data)

Fetch all data from the server for the first time.

**Request:**
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26" \
  -H "Content-Type: application/json" | jq
```

**Response:**
```json
{
  "changes": {
    "sites": {
      "created": [
        {
          "id": "site-uuid-1",
          "site_name": "Main Office",
          "street": "123 Main St",
          "city": "San Francisco",
          "state": "CA",
          "zip_code": "94102",
          "latitude": 37.7749,
          "longitude": -122.4194,
          "sync_timestamp": 1637000000000,
          "sync_enabled": 1,
          "created_at": 1637000000000,
          "updated_at": 1637000000000
        }
      ],
      "updated": [],
      "deleted": []
    },
    "devices": {
      "created": [...],
      "updated": [],
      "deleted": []
    }
  },
  "timestamp": 1637000500000
}
```

### 2. Incremental Sync

Fetch only changes since last sync.

**Request:**
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/1637000000000?schemaVersion=26" \
  -H "Content-Type: application/json" | jq
```

**Response:**
```json
{
  "changes": {
    "devices": {
      "created": [],
      "updated": [
        {
          "id": "device-123",
          "barcode": "ABC123-UPDATED",
          "device_type": "Fire Extinguisher",
          "location": "Floor 2",
          "system_id": "system-456",
          "sync_timestamp": 1637000200000,
          "created_at": 1637000000000,
          "updated_at": 1637000200000
        }
      ],
      "deleted": ["device-789"]
    }
  },
  "timestamp": 1637000500000
}
```

### 3. Push Local Changes

Send local changes to the server.

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "devices": {
        "created": [
          {
            "id": "device-new-1",
            "barcode": "NEW-001",
            "device_type": "Smoke Detector",
            "location": "Floor 3 - Room 301",
            "system_id": "system-fire-1",
            "template": 0,
            "sync_timestamp": 1637000300000,
            "sync_enabled": 1,
            "created_at": 1637000300000,
            "updated_at": 1637000300000
          }
        ],
        "updated": [
          {
            "id": "device-existing-1",
            "barcode": "EXIST-001",
            "device_type": "Fire Extinguisher",
            "location": "Floor 1 - Updated Location",
            "system_id": "system-fire-1",
            "sync_timestamp": 1637000350000,
            "created_at": 1637000000000,
            "updated_at": 1637000350000
          }
        ],
        "deleted": ["device-to-delete-1"]
      }
    }
  }'
```

**Response:**
```json
{
  "success": true
}
```

### 4. Combined Sync (Push and Pull)

Send local changes and receive server changes in one request.

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/sync \
  -H "Content-Type: application/json" \
  -d '{
    "lastPulledAt": 1637000000000,
    "schemaVersion": 26,
    "changes": {
      "jobs": {
        "created": [
          {
            "id": "job-new-1",
            "title": "Emergency Repair",
            "number": "JOB-2024-100",
            "status": "open",
            "job_type": "repair",
            "scope_of_work": "Fix broken fire alarm",
            "routable": 0,
            "assignee_name": "John Technician",
            "priority": 1,
            "due_date": 1637086400000,
            "sync_timestamp": 1637000400000,
            "sync_enabled": 1,
            "created_at": 1637000400000,
            "updated_at": 1637000400000
          }
        ],
        "updated": [],
        "deleted": []
      }
    }
  }' | jq
```

**Response:**
```json
{
  "changes": {
    "devices": {
      "created": [],
      "updated": [
        {
          "id": "device-updated-by-other",
          "barcode": "OTHER-001",
          "location": "Updated by another user",
          "sync_timestamp": 1637000450000
        }
      ],
      "deleted": []
    }
  },
  "timestamp": 1637000500000
}
```

### 5. Create a New Site

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "sites": {
        "created": [
          {
            "id": "'$(uuidgen)'",
            "site_name": "New Branch Office",
            "street": "789 Business Ave",
            "city": "Los Angeles",
            "state": "CA",
            "zip_code": "90001",
            "latitude": 34.0522,
            "longitude": -118.2437,
            "sync_timestamp": '$(date +%s000)',
            "sync_enabled": 1,
            "created_at": '$(date +%s000)',
            "updated_at": '$(date +%s000)'
          }
        ],
        "updated": [],
        "deleted": []
      }
    }
  }'
```

### 6. Create a Job with All Fields

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "jobs": {
        "created": [
          {
            "id": "job-complete-example",
            "title": "Quarterly HVAC Maintenance",
            "number": "JOB-2024-Q1-001",
            "status": "scheduled",
            "inspection_id": null,
            "job_type": "maintenance",
            "scope_of_work": "Complete quarterly maintenance on all HVAC units",
            "work_description": "Filter replacement, coil cleaning, motor inspection",
            "reference": "Maintenance Contract 2024-001",
            "routable": 1,
            "assignee_name": "Jane HVAC Tech",
            "customer": "Acme Corporation",
            "site": "Main Office",
            "system": "HVAC-Main",
            "labels": "[\"routine\", \"quarterly\"]",
            "priority": 2,
            "custom_fields": "{\"contract_number\": \"2024-001\", \"po_number\": \"PO-456\"}",
            "user_id": "user-123",
            "notes": "Customer prefers morning appointments",
            "due_date": 1640000000000,
            "schedule_date": 1639900000000,
            "contact_details": "{\"name\": \"Facility Manager\", \"phone\": \"555-0100\"}",
            "sync_timestamp": 1637000500000,
            "sync_enabled": 1,
            "created_at": 1637000500000,
            "updated_at": 1637000500000
          }
        ],
        "updated": [],
        "deleted": []
      }
    }
  }'
```

### 7. Soft Delete a Record

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "devices": {
        "created": [],
        "updated": [],
        "deleted": ["device-to-delete-id"]
      }
    }
  }'
```

The server will permanently delete the record from the database.

### 8. Create Related Records (Device Inspection)

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "inspections": {
        "created": [
          {
            "id": "inspection-new-1",
            "system_id": "system-fire-1",
            "sync_timestamp": 1637000600000,
            "sync_enabled": 1,
            "created_at": 1637000600000,
            "updated_at": 1637000600000
          }
        ]
      },
      "device_inspections": {
        "created": [
          {
            "id": "device-inspection-new-1",
            "device_id": "device-123",
            "inspection_id": "inspection-new-1",
            "status": "passed",
            "notes": "All checks passed successfully",
            "inspection_types": "[\"visual\", \"pressure\", \"weight\"]",
            "sync_timestamp": 1637000600000,
            "sync_enabled": 1,
            "created_at": 1637000600000,
            "updated_at": 1637000600000
          }
        ]
      }
    }
  }'
```

### 9. Add Notes to a Job

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "notes": {
        "created": [
          {
            "id": "note-new-1",
            "title": "Customer Feedback",
            "description": "Customer was very satisfied with the service",
            "user_id": "user-123",
            "creator_name": "John Technician",
            "noteable_type": "Job",
            "noteable_id": "job-2024-001",
            "note_type": "feedback",
            "sync_timestamp": 1637000700000,
            "sync_enabled": 1,
            "created_at": 1637000700000,
            "updated_at": 1637000700000
          }
        ]
      }
    }
  }'
```

### 10. Create Floor Plan

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "floors": {
        "created": [
          {
            "id": "floor-new-1",
            "site_id": "site-123",
            "name": "Second Floor",
            "level": 2,
            "description": "Executive offices and conference rooms",
            "active": 1,
            "device_assignments": "{\"devices\": [\"device-1\", \"device-2\"]}",
            "sync_timestamp": 1637000800000,
            "sync_enabled": 1,
            "created_at": 1637000800000,
            "updated_at": 1637000800000
          }
        ]
      }
    }
  }'
```

## Error Responses

### Schema Version Mismatch

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/sync \
  -H "Content-Type: application/json" \
  -d '{
    "lastPulledAt": 0,
    "schemaVersion": 10,
    "changes": {}
  }'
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

## Tips

### Using jq for Pretty Output

Install jq for formatted JSON output:

```bash
brew install jq  # macOS
sudo apt-get install jq  # Ubuntu/Debian
```

Then pipe curl output through jq:

```bash
curl ... | jq
```

### Generating UUIDs

**Linux/macOS:**
```bash
uuidgen | tr '[:upper:]' '[:lower:]'
```

**Node.js:**
```javascript
require('crypto').randomUUID()
```

### Current Timestamp in Milliseconds

**Bash:**
```bash
date +%s000
```

**Node.js:**
```javascript
Date.now()
```

**Ruby:**
```ruby
(Time.now.to_f * 1000).to_i
```

## Postman Collection

Import this collection into Postman for easy testing:

1. Open Postman
2. Click Import
3. Select "Raw text"
4. Copy and paste the examples above
5. Or create requests manually using the base URL: `http://localhost:3000/api/v1`

## WebSocket Support

The current implementation uses REST endpoints. For real-time sync, consider:

- **Action Cable**: Rails built-in WebSocket support
- **Server-Sent Events**: For server-to-client notifications
- **Polling**: Simple periodic pull requests

## Rate Limiting

In production, implement rate limiting using:

- `rack-attack` gem
- API gateway (e.g., Kong, Tyk)
- Cloud provider rate limiting (AWS API Gateway, etc.)

## Batch Operations

For bulk operations, use the combined sync endpoint to:

1. Push multiple tables in one request
2. Receive updates for all tables
3. Reduce network overhead

Example:
```bash
curl -X POST http://localhost:3000/api/v1/sync \
  -H "Content-Type: application/json" \
  -d '{
    "lastPulledAt": 0,
    "schemaVersion": 26,
    "changes": {
      "sites": { "created": [...], "updated": [], "deleted": [] },
      "systems": { "created": [...], "updated": [], "deleted": [] },
      "devices": { "created": [...], "updated": [], "deleted": [] },
      "jobs": { "created": [...], "updated": [], "deleted": [] }
    }
  }'
```

