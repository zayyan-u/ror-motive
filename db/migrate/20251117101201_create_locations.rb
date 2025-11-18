class CreateLocations < ActiveRecord::Migration[8.1]
  def change
    create_table :locations do |t|
      t.decimal :latitude
      t.decimal :longitude
      t.datetime :timestamp
      t.references :vehicle, null: false, foreign_key: true

      t.timestamps
    end
  end
end
