class AddIndexesToLocations < ActiveRecord::Migration[7.1]
  def change
    add_index :locations, :vehicle_id, if_not_exists: true
    add_index :locations, :timestamp, if_not_exists: true
    add_index :locations, [:vehicle_id, :timestamp], if_not_exists: true
  end
end
