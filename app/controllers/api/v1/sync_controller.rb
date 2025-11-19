# frozen_string_literal: true

module Api
  module V1
    class SyncController < ApplicationController
      # WatermelonDB Sync Protocol Implementation
      # Based on: https://nozbe.github.io/WatermelonDB/Advanced/Sync.html

      # Get latest schema version from configuration
      # Dynamically get latest version (will be 26, 29, etc. based on YAML config)
      def self.schema_version
        SchemaVersionManager.latest_version
      end
      
      # Use method instead of constant to allow dynamic loading
      SCHEMA_VERSION = 26 # Fallback, will be overridden by schema_version method

      SYNC_TABLES = {
        devices: Device,
        events: Event,
        sites: Site,
        systems: System,
        inspections: Inspection,
        device_inspections: DeviceInspection,
        cf_templates: CfTemplate,
        device_types: DeviceType,
        jobs: Job,
        notes: Note,
        signatures: Signature,
        floors: Floor,
        job_status_options: JobStatusOption,
        job_labels: JobLabel
      }.freeze

      # POST /api/v1/sync
      def sync
        last_pulled_at = (params[:lastPulledAt] || params[:last_pulled_at])&.to_i || 0
        schema_version = (params[:schemaVersion] || params[:schema_version])&.to_i || 1
        migration = params[:migration]

        # Handle schema migration if needed
        latest_version = self.class.schema_version
        if schema_version < latest_version
          render json: {
            error: "Schema migration required",
            schemaVersion: latest_version,
            changes: {}
          }, status: 400
          return
        end

        # Process push changes first
        push_changes = params[:changes]
        if push_changes.present?
          process_push_changes(push_changes.to_unsafe_h)
        end

        # Track previous schema version for migration detection
        previous_schema_version = (params[:previousSchemaVersion] || params[:previous_schema_version])&.to_i

        # Pull changes from server
        changes = pull_changes(last_pulled_at, schema_version, previous_schema_version)
        timestamp = (Time.now.to_f * 1000).to_i

        render json: {
          changes: changes,
          timestamp: timestamp
        }
      rescue StandardError => e
        Rails.logger.error("Sync error: #{e.message}")
        Rails.logger.error(e.backtrace.join("\n"))
        render json: { error: e.message }, status: 500
      end

      # POST /api/v1/sync/pull/:timestamp
      def pull
        last_pulled_at = params[:timestamp]&.to_i || 0
        # Accept both schemaVersion (camelCase) and schema_version (snake_case)
        schema_version = (params[:schemaVersion] || params[:schema_version])&.to_i || 1
        # Track previous schema version for migration detection
        previous_schema_version = (params[:previousSchemaVersion] || params[:previous_schema_version])&.to_i

        changes = pull_changes(last_pulled_at, schema_version, previous_schema_version)
        timestamp = (Time.now.to_f * 1000).to_i

        render json: {
          changes: changes,
          timestamp: timestamp
        }
      rescue StandardError => e
        Rails.logger.error("Pull error: #{e.message}")
        render json: { error: e.message }, status: 500
      end

      # POST /api/v1/sync/push
      def push
        push_changes = params[:changes]
        
        if push_changes.present?
          process_push_changes(push_changes.to_unsafe_h)
        end

        render json: { success: true }
      rescue StandardError => e
        Rails.logger.error("Push error: #{e.message}")
        render json: { error: e.message }, status: 500
      end

      private

      def pull_changes(last_pulled_at, schema_version, previous_schema_version = nil)
        changes = {}
        
        # Convert last_pulled_at from milliseconds to seconds for Rails timestamp comparison
        last_pulled_at_seconds = Time.at(last_pulled_at / 1000.0)

        SYNC_TABLES.each do |table_name, model_class|
          # Skip tables not available in this schema version
          # Use centralized schema version manager
          next unless SchemaVersionManager.table_available_in_version?(table_name, schema_version)

          created = []
          updated = []
          deleted = []

          # Check if this is initial sync (timestamp = 0)
          is_initial_sync = last_pulled_at == 0

          # Check if this table is newly introduced (schema migration scenario)
          # If client upgraded from v25 to v26, tables introduced in v26 should return ALL records
          table_introduction_version = SchemaVersionManager.table_introduction_version(table_name)
          is_newly_introduced_table = previous_schema_version && 
                                      previous_schema_version < table_introduction_version && 
                                      schema_version >= table_introduction_version

          if is_initial_sync || is_newly_introduced_table
            # Initial sync OR newly introduced table - return ALL existing records in "created" block
            all_records = model_class
              .where("sync_enabled = 1")

            created = all_records.map { |record| serialize_record(record) }
          else
            # Normal incremental sync logic
            
            # Get created records (those with created_at > last_pulled_at)
            # created_at is a Rails timestamp (datetime), so compare with seconds
            created_records = model_class
              .where("created_at > ?", last_pulled_at_seconds)
              .where("sync_enabled = 1")

            created = created_records.map { |record| serialize_record(record) }

            # Get updated records (sync_timestamp > last_pulled_at, but created_at <= last_pulled_at)
            # sync_timestamp is in milliseconds, so compare directly with last_pulled_at
            # created_at is in seconds, so compare with last_pulled_at_seconds
            updated_records = model_class
              .where("sync_timestamp > ? AND created_at <= ?", last_pulled_at, last_pulled_at_seconds)
              .where("sync_enabled = 1")

            updated = updated_records.map { |record| serialize_record(record) }

            # No soft deletes - deleted array will always be empty
            deleted = []
          end

          # Always include all tables (respecting schema version) even if empty
          changes[table_name] = {
            created: created,
            updated: updated,
            deleted: deleted
          }
        end

        changes
      end

      def process_push_changes(push_changes)
        ActiveRecord::Base.transaction do
          push_changes.each do |table_name, table_changes|
            table_sym = table_name.to_sym
            next unless SYNC_TABLES.key?(table_sym)

            model_class = SYNC_TABLES[table_sym]

            # Process created records
            created_records = table_changes["created"] || table_changes[:created] || []
            created_records.each do |record_data|
              create_or_update_record(model_class, record_data)
            end

            # Process updated records
            updated_records = table_changes["updated"] || table_changes[:updated] || []
            updated_records.each do |record_data|
              create_or_update_record(model_class, record_data)
            end

            # Process deleted records - permanently delete them
            deleted_records = table_changes["deleted"] || table_changes[:deleted] || []
            deleted_records.each do |record_id|
              record = model_class.find_by(id: record_id)
              record&.destroy
            end
          end
        end
      end

      def create_or_update_record(model_class, record_data)
        # Convert to hash if it's an ActionController::Parameters
        record_data = record_data.to_h if record_data.respond_to?(:to_h)
        
        # Support both string and symbol keys
        record_id = record_data["id"] || record_data[:id]
        record = model_class.find_or_initialize_by(id: record_id)
        
        # Convert timestamps from JS milliseconds to seconds for Rails
        attributes = record_data.except("_status", "_changed", :_status, :_changed)
        
        # Handle timestamp conversion (support both string and symbol keys)
        created_at = attributes["created_at"] || attributes[:created_at]
        updated_at = attributes["updated_at"] || attributes[:updated_at]
        
        if created_at.present?
          attributes["created_at"] = Time.at(created_at.to_i / 1000)
          attributes.delete(:created_at)
        end
        
        if updated_at.present?
          attributes["updated_at"] = Time.at(updated_at.to_i / 1000)
          attributes.delete(:updated_at)
        end

        # Convert boolean values (WatermelonDB sends true/false, Rails expects 0/1 for integer fields)
        if attributes.key?("template") || attributes.key?(:template)
          template_value = attributes["template"] || attributes[:template]
          attributes["template"] = template_value == true || template_value == "true" ? 1 : 0
          attributes.delete(:template)
        end

        # Convert sync_enabled if present (default to 1 if not provided)
        if attributes.key?("sync_enabled") || attributes.key?(:sync_enabled)
          sync_enabled_value = attributes["sync_enabled"] || attributes[:sync_enabled]
          attributes["sync_enabled"] = sync_enabled_value == true || sync_enabled_value == "true" || sync_enabled_value == 1 ? 1 : 0
          attributes.delete(:sync_enabled)
        else
          attributes["sync_enabled"] = 1
        end

        record.assign_attributes(attributes)
        record.save!
      end

      def serialize_record(record)
        attributes = record.attributes
        
        # Convert Rails timestamps to JS milliseconds
        attributes["created_at"] = (record.created_at.to_f * 1000).to_i if record.created_at
        attributes["updated_at"] = (record.updated_at.to_f * 1000).to_i if record.updated_at
        
        # Convert integer booleans to true/false for WatermelonDB compatibility
        # template field: 0/1 -> false/true
        if attributes.key?("template")
          attributes["template"] = attributes["template"] == 1
        end
        
        # sync_enabled field: 0/1 -> false/true
        if attributes.key?("sync_enabled")
          attributes["sync_enabled"] = attributes["sync_enabled"] == 1
        end
        
        # Other boolean-like integer fields
        ["routable", "active", "lock", "stepper"].each do |field|
          if attributes.key?(field)
            attributes[field] = attributes[field] == 1
          end
        end
        
        attributes
      end

    end
  end
end

