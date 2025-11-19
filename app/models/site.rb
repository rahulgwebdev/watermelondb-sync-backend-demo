# frozen_string_literal: true

class Site < ApplicationRecord
  self.primary_key = "id"

  validates :id, presence: true, uniqueness: true
  validates :site_name, :street, :city, :state, :zip_code, presence: true
  validates :latitude, :longitude, presence: true

  scope :sync_enabled, -> { where(sync_enabled: 1) }
  scope :updated_since, ->(timestamp) { where("sync_timestamp > ?", timestamp) }

  before_save :update_sync_timestamp

  private

  def update_sync_timestamp
    self.sync_timestamp = (Time.now.to_f * 1000).to_i
  end
end

