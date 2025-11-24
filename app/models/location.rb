class Location < ApplicationRecord
  belongs_to :vehicle

  validates :latitude, presence: true,
            numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }
  validates :longitude, presence: true,
            numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }
  validates :timestamp, presence: true
  validates :vehicle_id, presence: true

  after_create :invalidate_cache
  after_update :invalidate_cache
  after_destroy :invalidate_cache

  private

  def invalidate_cache
    # Invalidate all report caches for this vehicle
    return unless vehicle_id

    pattern = "locations:report:#{vehicle_id}:*"
    keys = CacheService.keys(pattern)
    CacheService.del(*keys) if keys.any?
  end
end
