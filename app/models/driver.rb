class Driver < ApplicationRecord
  has_many :vehicles, dependent: :destroy

  validates :name, presence: true
  validates :license_no, presence: true, uniqueness: true
end