# WatermelonDB Sync Backend - Rails

This Rails application provides a WatermelonDB sync API backend with schema version 26 support.

## Features

- ✅ Complete WatermelonDB sync protocol implementation
- ✅ Schema version-based sync (current version: 26)
- ✅ 14 tables with full CRUD operations
- ✅ Soft delete support
- ✅ Incremental sync based on timestamps
- ✅ RESTful API endpoints
- ✅ CORS configuration for cross-origin requests

## Database Schema

The following tables are implemented:

### Version 1 Tables (Base Schema - up to v25)
- `devices` - Device records with barcode, type, location
- `events` - Event scheduling and tracking
- `sites` - Site/location information
- `systems` - System configurations
- `inspections` - Inspection records
- `device_inspections` - Device inspection details
- `cf_templates` - Custom field templates
- `device_types` - Device type definitions

### Version 26 Tables (Added in v26)
- `jobs` - Job management and tracking
- `floors` - Floor plans and assignments
- `job_labels` - Job categorization labels
- `job_status_options` - Job status workflow options
- `notes` - Notes attached to various entities
- `signatures` - Digital signatures for approvals

## Setup Instructions

### 1. Install Dependencies

First, uncomment `rack-cors` in the Gemfile and run:

```bash
bundle install
```

### 2. Run Migrations

Create the database and run migrations:

```bash
bin/rails db:create
bin/rails db:migrate
```

### 3. Start the Server

```bash
bin/rails server
```

The API will be available at `http://localhost:3000`

## API Endpoints

### Main Sync Endpoint

**POST** `/api/v1/sync`

Handles both push and pull operations in a single request.

Request body:
```json
{
  "lastPulledAt": 0,
  "schemaVersion": 26,
  "migration": null,
  "changes": {
    "devices": {
      "created": [],
      "updated": [],
      "deleted": []
    }
  }
}
```

Response:
```json
{
  "changes": {
    "devices": {
      "created": [...],
      "updated": [...],
      "deleted": [...]
    }
  },
  "timestamp": 1637000000000
}
```

### Pull Endpoint

**POST** `/api/v1/sync/pull/0?schemaVersion=26`

Retrieves changes from the server since the last pull.

### Push Endpoint

**POST** `/api/v1/sync/push`

Sends local changes to the server.

Request body:
```json
{
  "changes": {
    "devices": {
      "created": [...],
      "updated": [...],
      "deleted": [...]
    }
  }
}
```

## Model Structure

All models include:

- **Primary Key**: String-based UUID (`id`)
- **Timestamps**: `created_at`, `updated_at` (converted to/from milliseconds for JS compatibility)
- **Sync Fields**:
  - `sync_timestamp`: Millisecond timestamp for incremental sync
  - `sync_enabled`: Flag to enable/disable sync for a record

### Common Scopes

All models provide these scopes:

```ruby
Model.sync_enabled          # Records with sync_enabled = 1
Model.updated_since(ts)     # Records updated after timestamp
```

## Schema Versioning

The sync API uses schema versioning to handle migrations:

- Current schema version: **26**
- Tables introduced in v1: devices, events, sites, systems, inspections, etc.
- Tables introduced in v26: jobs, floors, job_labels, job_status_options

When a client connects with an older schema version, the server can provide migration information.

## CORS Configuration

CORS is configured to allow requests from any origin (for development). In production:

1. Uncomment the `rack-cors` gem in Gemfile
2. Run `bundle install`
3. Update `config/initializers/cors.rb` to specify your frontend domain
4. Remove the temporary CORS configuration

## Testing the API

### Using curl

Pull changes:
```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26"
```

Push changes:
```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{"changes":{"devices":{"created":[],"updated":[],"deleted":[]}}}'
```

Full sync:
```bash
curl -X POST http://localhost:3000/api/v1/sync \
  -H "Content-Type: application/json" \
  -d '{"lastPulledAt":0,"schemaVersion":26,"changes":{}}'
```

## Development Notes

### Adding New Tables

1. Create a migration:
   ```bash
   bin/rails generate migration CreateTableName
   ```

2. Define the table structure with WatermelonDB sync fields:
   - `id` (string, primary key)
   - `sync_timestamp` (bigint)
   - `sync_enabled` (integer, default: 0)
   - `created_at`, `updated_at` (timestamps)

3. Create the model in `app/models/`

4. Update `SyncController::SYNC_TABLES` to include the new table

5. Update `config/sync_config.rb` with the new table and schema version

### Delete Records

Records are permanently deleted:

```ruby
record = Device.find(id)
record.destroy  # Permanently deletes the record
```

### Timestamp Conversion

The sync controller automatically converts between:
- **Rails**: Unix timestamps in seconds (Time objects)
- **JavaScript/WatermelonDB**: Unix timestamps in milliseconds (integers)

## Troubleshooting

### Bundler Issues

If you encounter bundler permission errors:

```bash
rm -rf .bundle
bundle install --path vendor/bundle
```

### Schema Migration Required Error

This occurs when the client schema version is less than the server schema version. The client needs to migrate its local database.

### Sync Timestamp Issues

Ensure all timestamps are in milliseconds (JavaScript format). The server automatically handles conversion.

## References

- [WatermelonDB Sync Documentation](https://nozbe.github.io/WatermelonDB/Advanced/Sync.html)
- [Rails API Documentation](https://guides.rubyonrails.org/api_app.html)
- [rack-cors gem](https://github.com/cyu/rack-cors)

