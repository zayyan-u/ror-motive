json.extract! vehicle, :id, :make, :model, :license_plate, :driver_id, :created_at, :updated_at
json.url vehicle_url(vehicle, format: :json)
