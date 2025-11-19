# 🚀 Quick Start Guide

Get your WatermelonDB sync backend running in 3 steps!

## Step 1: Setup Database

Setup the database (if not already done):

```bash
bin/rails db:create db:migrate db:seed
```

Or if you need to reset:

```bash
bin/rails db:drop db:create db:migrate db:seed
```

This will:
- Create a fresh database
- Run migrations (creates all 14 tables)
- Load sample data

## Step 2: Start the Server

```bash
bin/rails server
```

Server will start on `http://localhost:3000`

## Step 3: Test the API

Open a new terminal and test:

```bash
# Test initial sync (should return all records)
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=25" | jq

# Test v26 (should return all 14 tables)
curl -X POST "http://localhost:3000/api/v1/sync/pull/0?schemaVersion=26" | jq
```

## ✅ What Changed

- ✅ Simplified sync logic
- ✅ Permanent deletes (using `destroy`)

## 📝 Next Steps

- Test push endpoint
- Test schema migrations (v25 → v26)
- Review API documentation in `API_DOCUMENTATION.md`

---

**That's it! Your sync backend is ready! 🎉**

