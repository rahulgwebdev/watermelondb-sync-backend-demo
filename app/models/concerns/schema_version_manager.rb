# frozen_string_literal: true

# Schema Version Manager
# Centralized configuration for managing schema versions and table availability
module SchemaVersionManager
  extend ActiveSupport::Concern

  SCHEMA_CONFIG_PATH = Rails.root.join("config", "schema_versions.yml")

  class << self
    # Load schema configuration from YAML file
    def load_config
      @config ||= begin
        yaml_content = File.read(SCHEMA_CONFIG_PATH)
        YAML.safe_load(yaml_content, permitted_classes: [Symbol])
      end
    end

    # Get all tables available in a specific schema version
    def tables_for_version(version)
      config = load_config
      # YAML loads numeric keys as integers, so try both string and integer
      version_key = version.to_i
      
      return [] unless config[version_key]
      
      config[version_key]["tables"] || []
    end

    # Get the schema version when a table was first introduced
    def table_introduction_version(table_name)
      config = load_config
      
      # Sort versions to check from oldest to newest
      versions = config.keys.map(&:to_i).sort
      
      versions.each do |version|
        tables = tables_for_version(version)
        return version if tables.include?(table_name.to_s)
      end
      
      # If not found, assume version 1 (base schema)
      1
    end

    # Get the latest schema version
    def latest_version
      config = load_config
      config.keys.map(&:to_i).max
    end

    # Check if a table is available in a schema version
    def table_available_in_version?(table_name, schema_version)
      tables = tables_for_version(schema_version)
      tables.include?(table_name.to_s)
    end

    # Get all available schema versions
    def available_versions
      config = load_config
      config.keys.map(&:to_i).sort
    end

    # Get description for a schema version
    def version_description(version)
      config = load_config
      version_key = version.to_i
      
      return nil unless config[version_key]
      
      config[version_key]["description"]
    end

    # Reload configuration (useful in development)
    def reload!
      @config = nil
      load_config
    end
  end
end

