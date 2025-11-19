# frozen_string_literal: true

class CreateWatermelonSyncTables < ActiveRecord::Migration[8.1]
  def change
    # Devices table
    create_table :devices, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :barcode, null: false
      t.string :device_type, null: false
      t.string :location, null: false
      t.string :system_id, null: false
      t.text :custom_fields
      t.integer :template, default: 0
      t.string :template_name
      t.text :inspection_due_dates
      t.bigint :sync_timestamp
      t.integer :sync_enabled, default: 0
      t.timestamps null: false
    end

    # Events table
    create_table :events, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :title, null: false
      t.text :description
      t.bigint :starts_at
      t.bigint :ends_at
      t.string :calendar
      t.string :eventable_type
      t.string :eventable_id
      t.text :coordinates
      t.string :status
      t.string :status_color
      t.string :organization
      t.string :address
      t.text :user_ids
      t.text :tabs
      t.bigint :sync_timestamp
      t.integer :sync_enabled, default: 0
      t.timestamps
    end

    # Sites table
    create_table :sites, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :site_name, null: false
      t.string :street, null: false
      t.string :street2
      t.string :city, null: false
      t.string :state, null: false
      t.string :zip_code, null: false
      t.float :latitude, null: false
      t.float :longitude, null: false
      t.bigint :sync_timestamp
      t.integer :sync_enabled, default: 0
      t.timestamps
    end

    # Systems table
    create_table :systems, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :system_type, null: false
      t.text :description
      t.string :site_id, null: false
      t.string :system_option_id
      t.bigint :sync_timestamp
      t.integer :sync_enabled, default: 0
      t.timestamps
    end

    # Inspections table
    create_table :inspections, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :system_id, null: false
      t.bigint :sync_timestamp
      t.integer :sync_enabled, default: 0
      t.timestamps null: false
    end

    # Device inspections table
    create_table :device_inspections, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :device_id, null: false
      t.string :inspection_id, null: false
      t.string :status, null: false
      t.text :notes, null: false
      t.text :image_base64
      t.text :inspection_types
      t.bigint :sync_timestamp
      t.integer :sync_enabled, default: 0
      t.timestamps null: false
    end

    # CF templates table
    create_table :cf_templates, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :display_name, null: false
      t.string :related_name, null: false
      t.string :related_id
      t.string :parent_cf_template_id
      t.text :settings_schema
      t.bigint :sync_timestamp
      t.integer :sync_enabled, default: 0
      t.timestamps null: false
    end

    # Device types table
    create_table :device_types, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :name, null: false
      t.text :description
      t.string :system_option_id, null: false
      t.text :inspection_types
      t.bigint :sync_timestamp
      t.integer :sync_enabled, default: 0
      t.timestamps null: false
    end

    # Jobs table (v26)
    create_table :jobs, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :title, null: false
      t.string :number, null: false
      t.string :status, null: false
      t.string :inspection_id
      t.string :job_type, null: false
      t.text :scope_of_work
      t.text :work_description
      t.string :reference
      t.integer :routable, null: false, default: 0
      t.string :assignee_name
      t.string :customer
      t.string :site
      t.string :system
      t.text :labels
      t.integer :priority
      t.text :custom_fields
      t.string :user_id
      t.text :notes
      t.bigint :due_date
      t.bigint :schedule_date
      t.text :contact_details
      t.bigint :sync_timestamp
      t.integer :sync_enabled, default: 0
      t.timestamps null: false
    end

    # Notes table
    create_table :notes, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :title
      t.text :description, null: false
      t.string :user_id, null: false
      t.string :created_by
      t.string :creator_name, null: false
      t.string :noteable_type, null: false
      t.string :noteable_id, null: false
      t.string :note_type
      t.bigint :sync_timestamp
      t.integer :sync_enabled, default: 0
      t.timestamps null: false
    end

    # Signatures table (v26)
    create_table :signatures, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :name
      t.text :signature, null: false
      t.string :user_id
      t.string :job_id, null: false
      t.bigint :sync_timestamp, null: false
      t.integer :sync_enabled, null: false, default: 0
      t.timestamps null: false
    end

    # Floors table (v26)
    create_table :floors, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :site_id, null: false
      t.text :image_data
      t.string :name, null: false
      t.integer :level, null: false
      t.text :description
      t.integer :active, null: false, default: 1
      t.text :device_assignments
      t.string :note_type
      t.bigint :sync_timestamp
      t.integer :sync_enabled
      t.timestamps null: false
    end

    # Job status options table (v26)
    create_table :job_status_options, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :display_name, null: false
      t.string :color, null: false
      t.string :related_name, null: false
      t.integer :lock, null: false, default: 0
      t.integer :position, null: false
      t.integer :active, null: false, default: 1
      t.integer :stepper, null: false, default: 0
      t.string :parent_status_id
      t.bigint :sync_timestamp, null: false
      t.integer :sync_enabled, null: false, default: 0
      t.timestamps null: false
    end

    # Job labels table (v26)
    create_table :job_labels, id: false, primary_key: :id do |t|
      t.string :id, null: false, primary_key: true
      t.string :display_name, null: false
      t.text :description
      t.string :color, null: false
      t.string :related_name, null: false
      t.integer :position, null: false
      t.bigint :sync_timestamp, null: false
      t.integer :sync_enabled, null: false, default: 0
      t.timestamps null: false
    end

    # Add indexes for common queries
    add_index :devices, :sync_timestamp
    add_index :devices, :system_id
    add_index :events, :sync_timestamp
    add_index :sites, :sync_timestamp
    add_index :systems, :sync_timestamp
    add_index :systems, :site_id
    add_index :inspections, :sync_timestamp
    add_index :inspections, :system_id
    add_index :device_inspections, :sync_timestamp
    add_index :device_inspections, :device_id
    add_index :device_inspections, :inspection_id
    add_index :cf_templates, :sync_timestamp
    add_index :device_types, :sync_timestamp
    add_index :jobs, :sync_timestamp
    add_index :notes, :sync_timestamp
    add_index :notes, [:noteable_type, :noteable_id]
    add_index :signatures, :sync_timestamp
    add_index :signatures, :job_id
    add_index :floors, :sync_timestamp
    add_index :floors, :site_id
    add_index :job_status_options, :sync_timestamp
    add_index :job_labels, :sync_timestamp
  end
end

