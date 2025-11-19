# Installation Instructions

Follow these steps to get the WatermelonDB Sync Backend running.

## Prerequisites

- **Ruby**: 3.4.6 or higher
- **Bundler**: Latest version
- **SQLite3**: Pre-installed on macOS/Linux

## Quick Installation

### Option 1: Use the Quick Start Script (Recommended)

```bash
bin/quickstart
```

This script will:
1. Check your Ruby version
2. Install all dependencies
3. Create and migrate the database
4. Seed sample data
5. Show you how to start the server

### Option 2: Manual Installation

#### Step 1: Install Dependencies

First, you need to uncomment `rack-cors` in the Gemfile if you want proper CORS support:

```bash
# Edit Gemfile and uncomment:
# gem "rack-cors"

# Then install:
bundle install
```

**Note**: If you get bundler permission errors, try:

```bash
rm -rf .bundle
bundle install --path vendor/bundle
```

Or install without rack-cors for now (basic CORS is configured without the gem).

#### Step 2: Create Database

```bash
bin/rails db:create
```

This creates:
- `storage/development.sqlite3` - Main database
- `storage/test.sqlite3` - Test database

#### Step 3: Run Migrations

```bash
bin/rails db:migrate
```

This creates all 14 tables with proper schema.

#### Step 4: Seed Sample Data (Optional)

```bash
bin/rails db:seed
```

This populates the database with:
- 2 Sites
- 2 Systems
- 2 Device Types
- 2 Devices
- Job status options and labels
- Sample jobs, inspections, events

#### Step 5: Start the Server

```bash
bin/rails server
```

Or for a specific port:

```bash
bin/rails server -p 3001
```

#### Step 6: Verify Installation

Open a new terminal and test:

```bash
# Health check
curl http://localhost:3000/up

# Pull sync data
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26" | jq
```

## Troubleshooting

### Issue: Bundler can't find gems

**Solution 1**: Clear bundle cache
```bash
rm -rf .bundle
rm Gemfile.lock
bundle install
```

**Solution 2**: Use vendor bundle
```bash
bundle install --path vendor/bundle
```

### Issue: Permission denied on master.key

**Solution**: The credentials file is encrypted. You can either:

1. Generate new credentials:
```bash
bin/rails credentials:edit
```

2. Or use without credentials in development (Rails will handle it)

### Issue: Database locked

**Solution**: 
```bash
# Stop the server
# Then reset the database
bin/rails db:reset
```

### Issue: Port 3000 already in use

**Solution**: Use a different port
```bash
bin/rails server -p 3001
```

Or kill the process using port 3000:
```bash
# Find the process
lsof -i :3000

# Kill it
kill -9 <PID>
```

### Issue: SQLite version too old

**Solution**: 
```bash
# macOS
brew upgrade sqlite

# Ubuntu/Debian
sudo apt-get update
sudo apt-get upgrade sqlite3
```

### Issue: Can't run migrations

**Error**: `Bundler::GemNotFound: Could not find gem 'rack-cors'`

**Solution**: Comment out rack-cors in Gemfile:
```ruby
# gem "rack-cors"
```

Then retry:
```bash
bin/rails db:migrate
```

## Development Setup

### Console Access

```bash
bin/rails console
```

Example queries:
```ruby
# Count records
Device.count
Site.count

# Get all devices
Device.all

# Find a device
Device.find("some-uuid")

# Create a device
Device.create!(
  id: SecureRandom.uuid,
  barcode: "TEST-001",
  device_type: "Test Device",
  location: "Test Location",
  system_id: "system-id",
  sync_timestamp: (Time.now.to_f * 1000).to_i,
  sync_enabled: 1
)
```

### Database Console

```bash
bin/rails dbconsole
```

SQLite commands:
```sql
.tables
.schema devices
SELECT * FROM devices LIMIT 5;
```

### Reset Database

```bash
# Drop, create, migrate, and seed
bin/rails db:reset

# Or step by step
bin/rails db:drop
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed
```

### View Logs

```bash
# Development log
tail -f log/development.log

# Test log
tail -f log/test.log
```

## Production Setup

### Environment Variables

Create a `.env` file (don't commit it):

```bash
RAILS_ENV=production
DATABASE_URL=sqlite3:storage/production.sqlite3
SECRET_KEY_BASE=your-secret-key-here
RAILS_SERVE_STATIC_FILES=true
RAILS_LOG_TO_STDOUT=true
```

Generate secret key:
```bash
bin/rails secret
```

### Production Database

```bash
RAILS_ENV=production bin/rails db:create db:migrate
```

### Precompile Assets (if any)

```bash
RAILS_ENV=production bin/rails assets:precompile
```

### Start Production Server

```bash
RAILS_ENV=production bin/rails server
```

Or use a production server like Puma:

```bash
bundle exec puma -C config/puma.rb
```

## Docker Setup

### Build Image

```bash
docker build -t watermelon-sync-backend .
```

### Run Container

```bash
docker run -p 3000:3000 \
  -v $(pwd)/storage:/rails/storage \
  -e RAILS_ENV=production \
  watermelon-sync-backend
```

### Docker Compose

Create `docker-compose.yml`:

```yaml
version: '3.8'

services:
  web:
    build: .
    ports:
      - "3000:3000"
    volumes:
      - ./storage:/rails/storage
    environment:
      - RAILS_ENV=production
      - SECRET_KEY_BASE=${SECRET_KEY_BASE}
    command: bin/rails server -b 0.0.0.0
```

Run:
```bash
docker-compose up
```

## Deployment

### Kamal (Recommended)

```bash
# Setup (first time)
bin/kamal setup

# Deploy
bin/kamal deploy

# Check status
bin/kamal app status

# View logs
bin/kamal app logs
```

### Heroku

```bash
# Login
heroku login

# Create app
heroku create your-app-name

# Deploy
git push heroku main

# Run migrations
heroku run rails db:migrate

# Open
heroku open
```

### AWS/DigitalOcean/etc.

1. Set up a server (Ubuntu 22.04 recommended)
2. Install Ruby, Bundler, SQLite
3. Clone the repository
4. Follow production setup steps
5. Use systemd or supervisor to keep the server running
6. Set up Nginx as a reverse proxy

## Verification Checklist

After installation, verify:

- [ ] Server starts without errors
- [ ] Health check responds: `curl http://localhost:3000/up`
- [ ] Pull endpoint works: `curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26"`
- [ ] Can view data in console: `bin/rails console` then `Device.count`
- [ ] Can push data (see API_EXAMPLES.md)
- [ ] Logs show no errors: `tail -f log/development.log`

## Next Steps

1. **Read the documentation**:
   - `README.md` - Overview
   - `WATERMELONDB_SETUP.md` - Detailed guide
   - `API_EXAMPLES.md` - API usage

2. **Test the API**:
   - Try the examples in `API_EXAMPLES.md`
   - Use Postman or curl to test endpoints

3. **Integrate with your frontend**:
   - Update your WatermelonDB sync configuration
   - Point to `http://localhost:3000/api/v1/sync`
   - Test sync operations

4. **Customize**:
   - Add authentication
   - Implement authorization
   - Add business logic
   - Customize models and validations

## Support

If you encounter issues:

1. Check this file for troubleshooting steps
2. Review `SETUP_SUMMARY.md` for what was created
3. Check logs: `log/development.log`
4. Verify database: `bin/rails dbconsole`
5. Test in console: `bin/rails console`

## Useful Commands Reference

```bash
# Development
bin/rails server              # Start server
bin/rails console             # Rails console
bin/rails dbconsole          # Database console
bin/rails routes             # Show all routes

# Database
bin/rails db:create          # Create database
bin/rails db:migrate         # Run migrations
bin/rails db:seed            # Seed data
bin/rails db:reset           # Drop, create, migrate, seed
bin/rails db:rollback        # Rollback last migration

# Testing
bin/rails test               # Run tests
bin/rails test:models        # Test models only

# Code Quality
bin/rubocop                  # Run linter
bin/brakeman                 # Security scan
bin/bundler-audit           # Check gem vulnerabilities

# Cleanup
bin/rails log:clear         # Clear logs
bin/rails tmp:clear         # Clear temp files
bin/rails restart           # Restart server
```

---

**Happy syncing! 🌊**

