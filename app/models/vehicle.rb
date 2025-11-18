class Vehicle < ApplicationRecord
  belongs_to :driver
  has_many :locations
end
