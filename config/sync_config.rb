# frozen_string_literal: true

# WatermelonDB Sync Configuration
# This file defines the current schema version and table registry
# Based on syncConfig.js from the parent project

module SyncConfig
  CURRENT_SCHEMA_VERSION = 26

  # Watermelon-style table registry
  # Each table has a name and the schema version it was introduced in
  SYNC_SCHEMA = {
    devices: {
      table: "devices",
      introduced_in: 1
    },
    events: {
      table: "events",
      introduced_in: 1
    },
    sites: {
      table: "sites",
      introduced_in: 1
    },
    systems: {
      table: "systems",
      introduced_in: 1
    },
    inspections: {
      table: "inspections",
      introduced_in: 1
    },
    device_inspections: {
      table: "device_inspections",
      introduced_in: 1
    },
    cf_templates: {
      table: "cf_templates",
      introduced_in: 1
    },
    device_types: {
      table: "device_types",
      introduced_in: 1
    },
    # v26 tables:
    jobs: {
      table: "jobs",
      introduced_in: 26
    },
    notes: {
      table: "notes",
      introduced_in: 26
    },
    signatures: {
      table: "signatures",
      introduced_in: 26
    },
    floors: {
      table: "floors",
      introduced_in: 26
    },
    job_labels: {
      table: "job_labels",
      introduced_in: 26
    },
    job_status_options: {
      table: "job_status_options",
      introduced_in: 26
    }
  }.freeze
end

