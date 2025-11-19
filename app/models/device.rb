# frozen_string_literal: true

class Device < ApplicationRecord
  self.primary_key = "id"

  # WatermelonDB sync fields
  # sync_timestamp: used for incremental sync
  # sync_enabled: whether this record should be synced

  # Validations
  validates :id, presence: true, uniqueness: true
  validates :barcode, presence: true
  validates :device_type, presence: true
  validates :location, presence: true
  validates :system_id, presence: true

  # Scopes for WatermelonDB sync
  scope :sync_enabled, -> { where(sync_enabled: 1) }
  scope :updated_since, ->(timestamp) { where("sync_timestamp > ?", timestamp) }

  # Update sync timestamp before save
  before_save :update_sync_timestamp

  private

  def update_sync_timestamp
    self.sync_timestamp = (Time.now.to_f * 1000).to_i
  end
end

