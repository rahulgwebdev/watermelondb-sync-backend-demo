# frozen_string_literal: true

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

require "securerandom"

puts "Seeding WatermelonDB sync data..."

# Helper to generate timestamp in milliseconds
def timestamp_ms
  (Time.now.to_f * 1000).to_i
end

# Clear existing data
puts "Cleaning existing data..."
[Device, Event, Site, System, Inspection, DeviceInspection, 
 CfTemplate, DeviceType, Job, Note, Signature, Floor, 
 JobStatusOption, JobLabel].each(&:delete_all)

# Create Sites
puts "Creating sites..."
site1 = Site.create!(
  id: SecureRandom.uuid,
  site_name: "Main Office",
  street: "123 Main St",
  street2: "Suite 100",
  city: "San Francisco",
  state: "CA",
  zip_code: "94102",
  latitude: 37.7749,
  longitude: -122.4194,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

site2 = Site.create!(
  id: SecureRandom.uuid,
  site_name: "Warehouse Facility",
  street: "456 Industrial Blvd",
  city: "Oakland",
  state: "CA",
  zip_code: "94601",
  latitude: 37.8044,
  longitude: -122.2712,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create Floors
puts "Creating floors..."
Floor.create!(
  id: SecureRandom.uuid,
  site_id: site1.id,
  name: "Ground Floor",
  level: 0,
  description: "Main entrance and lobby",
  active: 1,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

Floor.create!(
  id: SecureRandom.uuid,
  site_id: site1.id,
  name: "First Floor",
  level: 1,
  description: "Office spaces",
  active: 1,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create Systems
puts "Creating systems..."
system1 = System.create!(
  id: SecureRandom.uuid,
  system_type: "HVAC",
  description: "Heating, Ventilation, and Air Conditioning",
  site_id: site1.id,
  system_option_id: "hvac-001",
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

system2 = System.create!(
  id: SecureRandom.uuid,
  system_type: "Fire Safety",
  description: "Fire detection and suppression systems",
  site_id: site1.id,
  system_option_id: "fire-001",
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create Device Types
puts "Creating device types..."
device_type1 = DeviceType.create!(
  id: SecureRandom.uuid,
  name: "Fire Extinguisher",
  description: "Portable fire extinguishing device",
  system_option_id: "fire-001",
  inspection_types: JSON.generate(["visual", "pressure", "weight"]),
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

device_type2 = DeviceType.create!(
  id: SecureRandom.uuid,
  name: "Air Handler",
  description: "HVAC air handling unit",
  system_option_id: "hvac-001",
  inspection_types: JSON.generate(["filter", "motor", "coil"]),
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create Devices
puts "Creating devices..."
device1 = Device.create!(
  id: SecureRandom.uuid,
  barcode: "DEV-001-FE",
  device_type: device_type1.name,
  location: "Ground Floor - Hallway",
  system_id: system2.id,
  template: 0,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

device2 = Device.create!(
  id: SecureRandom.uuid,
  barcode: "DEV-002-AH",
  device_type: device_type2.name,
  location: "Roof - North",
  system_id: system1.id,
  template: 0,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create Job Status Options
puts "Creating job status options..."
JobStatusOption.create!(
  id: SecureRandom.uuid,
  display_name: "Open",
  color: "#4CAF50",
  related_name: "open",
  lock: 0,
  position: 1,
  active: 1,
  stepper: 0,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

JobStatusOption.create!(
  id: SecureRandom.uuid,
  display_name: "In Progress",
  color: "#2196F3",
  related_name: "in_progress",
  lock: 0,
  position: 2,
  active: 1,
  stepper: 1,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

JobStatusOption.create!(
  id: SecureRandom.uuid,
  display_name: "Completed",
  color: "#9E9E9E",
  related_name: "completed",
  lock: 1,
  position: 3,
  active: 1,
  stepper: 2,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create Job Labels
puts "Creating job labels..."
JobLabel.create!(
  id: SecureRandom.uuid,
  display_name: "Urgent",
  description: "Requires immediate attention",
  color: "#F44336",
  related_name: "urgent",
  position: 1,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

JobLabel.create!(
  id: SecureRandom.uuid,
  display_name: "Routine",
  description: "Standard maintenance task",
  color: "#FFC107",
  related_name: "routine",
  position: 2,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create Inspections
puts "Creating inspections..."
inspection1 = Inspection.create!(
  id: SecureRandom.uuid,
  system_id: system2.id,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create Device Inspections
puts "Creating device inspections..."
DeviceInspection.create!(
  id: SecureRandom.uuid,
  device_id: device1.id,
  inspection_id: inspection1.id,
  status: "passed",
  notes: "Device in good condition, all checks passed",
  inspection_types: JSON.generate(["visual", "pressure"]),
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create Jobs
puts "Creating jobs..."
Job.create!(
  id: SecureRandom.uuid,
  title: "Quarterly Fire Safety Inspection",
  number: "JOB-2024-001",
  status: "open",
  job_type: "inspection",
  scope_of_work: "Complete fire safety system inspection",
  routable: 0,
  assignee_name: "John Doe",
  customer: "Main Office",
  site: site1.site_name,
  priority: 1,
  due_date: (Time.now + 7.days).to_i * 1000,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

Job.create!(
  id: SecureRandom.uuid,
  title: "HVAC Filter Replacement",
  number: "JOB-2024-002",
  status: "in_progress",
  job_type: "maintenance",
  scope_of_work: "Replace all HVAC filters",
  routable: 0,
  assignee_name: "Jane Smith",
  customer: "Main Office",
  site: site1.site_name,
  priority: 2,
  due_date: (Time.now + 3.days).to_i * 1000,
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create Events
puts "Creating events..."
Event.create!(
  id: SecureRandom.uuid,
  title: "Annual Safety Training",
  description: "Mandatory safety training for all personnel",
  starts_at: (Time.now + 14.days).to_i * 1000,
  ends_at: (Time.now + 14.days + 2.hours).to_i * 1000,
  calendar: "training",
  eventable_type: "Site",
  eventable_id: site1.id,
  status: "scheduled",
  status_color: "#4CAF50",
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

# Create CF Templates
puts "Creating custom field templates..."
CfTemplate.create!(
  id: SecureRandom.uuid,
  display_name: "Device Custom Fields",
  related_name: "device_cf",
  settings_schema: JSON.generate({
    fields: [
      { name: "serial_number", type: "text", required: true },
      { name: "manufacturer", type: "text", required: true },
      { name: "install_date", type: "date", required: false }
    ]
  }),
  sync_timestamp: timestamp_ms,
  sync_enabled: 1
)

puts "Seeding completed successfully!"
puts "Created:"
puts "  - 2 Sites"
puts "  - 2 Floors"
puts "  - 2 Systems"
puts "  - 2 Device Types"
puts "  - 2 Devices"
puts "  - 3 Job Status Options"
puts "  - 2 Job Labels"
puts "  - 1 Inspection"
puts "  - 1 Device Inspection"
puts "  - 2 Jobs"
puts "  - 1 Event"
puts "  - 1 CF Template"
