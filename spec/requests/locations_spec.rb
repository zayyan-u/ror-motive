# spec/requests/locations_spec.rb
require 'rails_helper'

RSpec.describe "Locations API", type: :request do
  let!(:driver) { Driver.create!(name: "John", license_no: "12345") }
  let!(:vehicle) { Vehicle.create!(make: "Toyota", model: "Camry", license_plate: "ABC123", driver: driver) }

  describe "POST /locations" do
    it "creates a location" do
      post "/locations", params: { location: { latitude: 10.0, longitude: 20.0, timestamp: Time.now, vehicle_id: vehicle.id } }
      expect(response).to have_http_status(:created)
      expect(JSON.parse(response.body)["status"]).to eq("success")
    end
  end

  describe "GET /locations" do
    it "returns locations" do
      get "/locations"
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["locations"]).to be_an(Array)
    end
  end

  describe "GET /locations/report" do
    it "returns filtered locations" do
      get "/locations/report", params: { vehicle_id: vehicle.id }
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to be_an(Array)
    end
  end
end
