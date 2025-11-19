# frozen_string_literal: true

class JobStatusOption < ApplicationRecord
  self.primary_key = "id"

  validates :id, presence: true, uniqueness: true
  validates :display_name, :color, :related_name, :position, :sync_timestamp, presence: true

  scope :sync_enabled, -> { where(sync_enabled: 1) }
  scope :updated_since, ->(timestamp) { where("sync_timestamp > ?", timestamp) }
  scope :active_only, -> { where(active: 1) }

  before_save :update_sync_timestamp

  private

  def update_sync_timestamp
    self.sync_timestamp = (Time.now.to_f * 1000).to_i
  end
end

