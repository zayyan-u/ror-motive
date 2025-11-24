class Vehicle < ApplicationRecord
  belongs_to :driver
  has_many :locations, dependent: :destroy

  validates :make, presence: true
  validates :model, presence: true
  validates :license_plate, presence: true, uniqueness: true
  validates :driver_id, presence: true
end
