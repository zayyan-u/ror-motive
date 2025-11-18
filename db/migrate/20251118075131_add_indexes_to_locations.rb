class AddIndexesToLocations < ActiveRecord::Migration[7.1]
  def change
    add_index :locations, :vehicle_id
    add_index :locations, :timestamp
    add_index :locations, [:vehicle_id, :timestamp]
  end
end
