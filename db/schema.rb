# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2025_11_18_214201) do
  create_table "cf_templates", id: :string, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "display_name", null: false
    t.string "parent_cf_template_id"
    t.string "related_id"
    t.string "related_name", null: false
    t.text "settings_schema"
    t.integer "sync_enabled", default: 0
    t.bigint "sync_timestamp"
    t.datetime "updated_at", null: false
    t.index ["sync_timestamp"], name: "index_cf_templates_on_sync_timestamp"
  end

  create_table "device_inspections", id: :string, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "device_id", null: false
    t.text "image_base64"
    t.string "inspection_id", null: false
    t.text "inspection_types"
    t.text "notes", null: false
    t.string "status", null: false
    t.integer "sync_enabled", default: 0
    t.bigint "sync_timestamp"
    t.datetime "updated_at", null: false
    t.index ["device_id"], name: "index_device_inspections_on_device_id"
    t.index ["inspection_id"], name: "index_device_inspections_on_inspection_id"
    t.index ["sync_timestamp"], name: "index_device_inspections_on_sync_timestamp"
  end

  create_table "device_types", id: :string, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.text "inspection_types"
    t.string "name", null: false
    t.integer "sync_enabled", default: 0
    t.bigint "sync_timestamp"
    t.string "system_option_id", null: false
    t.datetime "updated_at", null: false
    t.index ["sync_timestamp"], name: "index_device_types_on_sync_timestamp"
  end

  create_table "devices", id: :string, force: :cascade do |t|
    t.string "barcode", null: false
    t.datetime "created_at", null: false
    t.text "custom_fields"
    t.string "device_type", null: false
    t.text "inspection_due_dates"
    t.string "location", null: false
    t.integer "sync_enabled", default: 0
    t.bigint "sync_timestamp"
    t.string "system_id", null: false
    t.integer "template", default: 0
    t.string "template_name"
    t.datetime "updated_at", null: false
    t.index ["sync_timestamp"], name: "index_devices_on_sync_timestamp"
    t.index ["system_id"], name: "index_devices_on_system_id"
  end

  create_table "events", id: :string, force: :cascade do |t|
    t.string "address"
    t.string "calendar"
    t.text "coordinates"
    t.datetime "created_at", null: false
    t.text "description"
    t.bigint "ends_at"
    t.string "eventable_id"
    t.string "eventable_type"
    t.string "organization"
    t.bigint "starts_at"
    t.string "status"
    t.string "status_color"
    t.integer "sync_enabled", default: 0
    t.bigint "sync_timestamp"
    t.text "tabs"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.text "user_ids"
    t.index ["sync_timestamp"], name: "index_events_on_sync_timestamp"
  end

  create_table "floors", id: :string, force: :cascade do |t|
    t.integer "active", default: 1, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.text "device_assignments"
    t.text "image_data"
    t.integer "level", null: false
    t.string "name", null: false
    t.string "note_type"
    t.string "site_id", null: false
    t.integer "sync_enabled"
    t.bigint "sync_timestamp"
    t.datetime "updated_at", null: false
    t.index ["site_id"], name: "index_floors_on_site_id"
    t.index ["sync_timestamp"], name: "index_floors_on_sync_timestamp"
  end

  create_table "inspections", id: :string, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "sync_enabled", default: 0
    t.bigint "sync_timestamp"
    t.string "system_id", null: false
    t.datetime "updated_at", null: false
    t.index ["sync_timestamp"], name: "index_inspections_on_sync_timestamp"
    t.index ["system_id"], name: "index_inspections_on_system_id"
  end

  create_table "job_labels", id: :string, force: :cascade do |t|
    t.string "color", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "display_name", null: false
    t.integer "position", null: false
    t.string "related_name", null: false
    t.integer "sync_enabled", default: 0, null: false
    t.bigint "sync_timestamp", null: false
    t.datetime "updated_at", null: false
    t.index ["sync_timestamp"], name: "index_job_labels_on_sync_timestamp"
  end

  create_table "job_status_options", id: :string, force: :cascade do |t|
    t.integer "active", default: 1, null: false
    t.string "color", null: false
    t.datetime "created_at", null: false
    t.string "display_name", null: false
    t.integer "lock", default: 0, null: false
    t.string "parent_status_id"
    t.integer "position", null: false
    t.string "related_name", null: false
    t.integer "stepper", default: 0, null: false
    t.integer "sync_enabled", default: 0, null: false
    t.bigint "sync_timestamp", null: false
    t.datetime "updated_at", null: false
    t.index ["sync_timestamp"], name: "index_job_status_options_on_sync_timestamp"
  end

  create_table "jobs", id: :string, force: :cascade do |t|
    t.string "assignee_name"
    t.text "contact_details"
    t.datetime "created_at", null: false
    t.text "custom_fields"
    t.string "customer"
    t.bigint "due_date"
    t.string "inspection_id"
    t.string "job_type", null: false
    t.text "labels"
    t.text "notes"
    t.string "number", null: false
    t.integer "priority"
    t.string "reference"
    t.integer "routable", default: 0, null: false
    t.bigint "schedule_date"
    t.text "scope_of_work"
    t.string "site"
    t.string "status", null: false
    t.integer "sync_enabled", default: 0
    t.bigint "sync_timestamp"
    t.string "system"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.string "user_id"
    t.text "work_description"
    t.index ["sync_timestamp"], name: "index_jobs_on_sync_timestamp"
  end

  create_table "notes", id: :string, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "created_by"
    t.string "creator_name", null: false
    t.text "description", null: false
    t.string "note_type"
    t.string "noteable_id", null: false
    t.string "noteable_type", null: false
    t.integer "sync_enabled", default: 0
    t.bigint "sync_timestamp"
    t.string "title"
    t.datetime "updated_at", null: false
    t.string "user_id", null: false
    t.index ["noteable_type", "noteable_id"], name: "index_notes_on_noteable_type_and_noteable_id"
    t.index ["sync_timestamp"], name: "index_notes_on_sync_timestamp"
  end

  create_table "signatures", id: :string, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "job_id", null: false
    t.string "name"
    t.text "signature", null: false
    t.integer "sync_enabled", default: 0, null: false
    t.bigint "sync_timestamp", null: false
    t.datetime "updated_at", null: false
    t.string "user_id"
    t.index ["job_id"], name: "index_signatures_on_job_id"
    t.index ["sync_timestamp"], name: "index_signatures_on_sync_timestamp"
  end

  create_table "sites", id: :string, force: :cascade do |t|
    t.string "city", null: false
    t.datetime "created_at", null: false
    t.float "latitude", null: false
    t.float "longitude", null: false
    t.string "site_name", null: false
    t.string "state", null: false
    t.string "street", null: false
    t.string "street2"
    t.integer "sync_enabled", default: 0
    t.bigint "sync_timestamp"
    t.datetime "updated_at", null: false
    t.string "zip_code", null: false
    t.index ["sync_timestamp"], name: "index_sites_on_sync_timestamp"
  end

  create_table "systems", id: :string, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "site_id", null: false
    t.integer "sync_enabled", default: 0
    t.bigint "sync_timestamp"
    t.string "system_option_id"
    t.string "system_type", null: false
    t.datetime "updated_at", null: false
    t.index ["site_id"], name: "index_systems_on_site_id"
    t.index ["sync_timestamp"], name: "index_systems_on_sync_timestamp"
  end
end
