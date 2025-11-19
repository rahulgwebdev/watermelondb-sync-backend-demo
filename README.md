# WatermelonDB Sync Backend - Rails

A production-ready Rails 8 API backend implementing the WatermelonDB synchronization protocol for offline-first mobile and web applications.

## 🚀 Features

- **WatermelonDB Sync Protocol**: Full implementation of the official sync specification
- **Schema Version 26**: Complete support for all 14 sync tables
- **Incremental Sync**: Efficient timestamp-based synchronization
- **Permanent Deletes**: Records are permanently removed when deleted
- **RESTful API**: Clean and well-documented API endpoints
- **CORS Support**: Cross-origin resource sharing configured
- **ActiveRecord ORM**: Powerful database abstraction with validations
- **SQLite Database**: Lightweight and portable database

## 📋 Prerequisites

- Ruby 3.4.6 or higher
- Rails 8.1.1
- SQLite3

## 🛠️ Installation

### 1. Clone the repository

```bash
cd demo-sync-backend-rails
```

### 2. Install dependencies

```bash
bundle install
```

### 3. Setup database

```bash
# Create the database
bin/rails db:create

# Run migrations
bin/rails db:migrate

# Seed sample data (optional)
bin/rails db:seed
```

### 4. Start the server

```bash
bin/rails server
```

The API will be available at `http://localhost:3000`

## 📚 Database Schema

### Version 1 Tables (Base Schema - up to v25)
| Table | Description |
|-------|-------------|
| `devices` | Device records with barcode, type, and location |
| `events` | Event scheduling and tracking |
| `sites` | Site/location information |
| `systems` | System configurations |
| `inspections` | Inspection records |
| `device_inspections` | Device inspection details with status |
| `cf_templates` | Custom field templates |
| `device_types` | Device type definitions |

### Version 26 Tables (Added in v26)
| Table | Description |
|-------|-------------|
| `jobs` | Job management and tracking |
| `floors` | Floor plans and device assignments |
| `job_labels` | Job categorization labels |
| `job_status_options` | Job status workflow definitions |
| `notes` | Notes attached to various entities |
| `signatures` | Digital signatures for approvals |

## 📖 Documentation

- **[API_DOCUMENTATION.md](./API_DOCUMENTATION.md)** - Complete API reference with examples
- **[WATERMELONDB_SETUP.md](./WATERMELONDB_SETUP.md)** - Detailed setup guide
- **[API_EXAMPLES.md](./API_EXAMPLES.md)** - Practical usage examples

## 🔌 API Endpoints

### Main Sync Endpoint

**POST** `/api/v1/sync`

Combined push and pull in a single request.

> 📚 **See [API_DOCUMENTATION.md](./API_DOCUMENTATION.md) for complete API reference**

```bash
curl -X POST http://localhost:3000/api/v1/sync \
  -H "Content-Type: application/json" \
  -d '{
    "lastPulledAt": 0,
    "schemaVersion": 26,
    "changes": {
      "devices": {
        "created": [],
        "updated": [],
        "deleted": []
      }
    }
  }'
```

### Pull Endpoint

**POST** `/api/v1/sync/pull/:timestamp`

Retrieve changes from server.

```bash
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26"
```

### Push Endpoint

**POST** `/api/v1/sync/push`

Send local changes to server.

```bash
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "devices": {
        "created": [...],
        "updated": [...],
        "deleted": [...]
      }
    }
  }'
```

## 🏗️ Architecture

### Sync Protocol

The implementation follows the [WatermelonDB Sync specification](https://nozbe.github.io/WatermelonDB/Advanced/Sync.html):

1. **Pull Phase**: Client requests changes since last sync
2. **Push Phase**: Client sends local changes to server
3. **Conflict Resolution**: Last-write-wins strategy
4. **Permanent Deletes**: Records are permanently removed from database

### Timestamp Format

- **Server (Rails)**: Unix timestamps in seconds (Time objects)
- **Client (WatermelonDB)**: Unix timestamps in milliseconds
- **Automatic Conversion**: Controller handles conversion transparently

### Model Structure

All models include:

```ruby
# Primary key (UUID string)
id: string

# Sync metadata
sync_timestamp: integer  # Milliseconds
sync_enabled: integer    # 0 or 1

# Rails timestamps
created_at: datetime
updated_at: datetime
```

### Common Scopes

```ruby
Device.sync_enabled          # Only synced records
Device.updated_since(ts)     # Changes after timestamp
```

## 📖 Detailed Documentation

For comprehensive setup and usage instructions, see [WATERMELONDB_SETUP.md](./WATERMELONDB_SETUP.md)

Topics covered:
- Complete API documentation
- Schema versioning details
- Adding new tables
- CORS configuration
- Troubleshooting guide

## 🧪 Testing

### Health Check

```bash
curl http://localhost:3000/up
```

### Sample Sync Request

```bash
# Pull all data (initial sync)
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26" | jq

# Create a device
curl -X POST http://localhost:3000/api/v1/sync/push \
  -H "Content-Type: application/json" \
  -d '{
    "changes": {
      "devices": {
        "created": [{
          "id": "device-123",
          "barcode": "ABC123",
          "device_type": "Fire Extinguisher",
          "location": "Floor 1",
          "system_id": "system-456",
          "created_at": 1637000000000,
          "updated_at": 1637000000000
        }]
      }
    }
  }'
```

## 🚀 Deployment

### Docker

```bash
# Build image
docker build -t watermelon-sync-backend .

# Run container
docker run -p 3000:3000 watermelon-sync-backend
```

### Kamal (Recommended)

```bash
# Setup
bin/kamal setup

# Deploy
bin/kamal deploy
```

## 🔧 Configuration

### Environment Variables

```bash
# Database
RAILS_ENV=production
DATABASE_URL=sqlite3:storage/production.sqlite3

# Server
PORT=3000
RAILS_MAX_THREADS=5
```

### CORS

Update `config/initializers/cors.rb` to specify allowed origins:

```ruby
origins "https://yourdomain.com"  # Replace "*" with your domain
```

## 📁 Project Structure

```
app/
├── controllers/
│   └── api/
│       └── v1/
│           └── sync_controller.rb    # Main sync logic
├── models/
│   ├── device.rb                     # Device model
│   ├── job.rb                        # Job model
│   └── ...                           # Other models
config/
├── sync_config.rb                    # Sync schema configuration
├── routes.rb                         # API routes
└── initializers/
    └── cors.rb                       # CORS configuration
db/
├── migrate/
│   └── 20251118214201_create_watermelon_sync_tables.rb
└── seeds.rb                          # Sample data
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is open source and available under the [MIT License](LICENSE).

## 🔗 Resources

- [WatermelonDB Documentation](https://nozbe.github.io/WatermelonDB/)
- [WatermelonDB Sync Guide](https://nozbe.github.io/WatermelonDB/Advanced/Sync.html)
- [Rails API Guide](https://guides.rubyonrails.org/api_app.html)
- [Rails 8 Release Notes](https://guides.rubyonrails.org/8_0_release_notes.html)

## 💡 Tips

### Seed Data

The project includes comprehensive seed data:

```bash
bin/rails db:seed
```

This creates:
- 2 Sites with locations
- 2 Systems (HVAC, Fire Safety)
- 2 Device Types
- 2 Devices
- Job status options and labels
- Sample jobs, inspections, and events

### Schema Migrations

When updating the schema version:

1. Update `SCHEMA_VERSION` in `app/controllers/api/v1/sync_controller.rb`
2. Update `CURRENT_SCHEMA_VERSION` in `config/sync_config.rb`
3. Add new tables to `SYNC_SCHEMA` with `introduced_in` version
4. Create migration for new tables
5. Create corresponding models
6. Update `SYNC_TABLES` hash in sync controller

### Performance Optimization

- Add indexes on `sync_timestamp` for all tables (already included)
- Use database connection pooling
- Implement caching for frequently accessed data
- Consider pagination for large datasets

## 🐛 Troubleshooting

### Bundler Issues

```bash
rm -rf .bundle
bundle install
```

### Database Reset

```bash
bin/rails db:drop db:create db:migrate db:seed
```

### CORS Errors

Ensure CORS is properly configured in `config/initializers/cors.rb` and `rack-cors` gem is installed.

---

**Built with ❤️ using Rails 8 and WatermelonDB**
