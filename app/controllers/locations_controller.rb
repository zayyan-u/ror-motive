class LocationsController < ActionController::API
    # GET /locations
    # Optionally accepts: ?vehicle_id=1&start_time=...&end_time=...
    def index
      locations = Location.includes(:vehicle)  # prevents N+1
      locations = locations.where(vehicle_id: params[:vehicle_id]) if params[:vehicle_id].present?
      locations = locations.where("timestamp >= ?", params[:start_time]) if params[:start_time].present?
      locations = locations.where("timestamp <= ?", params[:end_time]) if params[:end_time].present?
      render json: locations.order(:timestamp)
    end
  
    # POST /locations
    def create
      location = Location.new(location_params)
      if location.save
        render json: { status: 'success', location: location }, status: :created
      else
        render json: { status: 'error', errors: location.errors.full_messages }, status: :unprocessable_entity
      end
    end
  
    # GET /locations/report?vehicle_id=X&start_time=Y&end_time=Z
    def report
      locations = Location.where(vehicle_id: params[:vehicle_id])
      locations = locations.where("timestamp >= ?", params[:start_time]) if params[:start_time].present?
      locations = locations.where("timestamp <= ?", params[:end_time]) if params[:end_time].present?
      render json: locations.order(:timestamp)
    end
  
    private
  
    def location_params
      params.require(:location).permit(:latitude, :longitude, :timestamp, :vehicle_id)
    end
  end
  

# class LocationsController < ApplicationController
#     # GET /locations
#     # Optionally accepts: ?vehicle_id=1&start_time=...&end_time=...
#     def index
#       @locations = Location.all
#       @locations = @locations.where(vehicle_id: params[:vehicle_id]) if params[:vehicle_id].present?
#       @locations = @locations.where("timestamp >= ?", params[:start_time]) if params[:start_time].present?
#       @locations = @locations.where("timestamp <= ?", params[:end_time]) if params[:end_time].present?
#       @locations = @locations.order(:timestamp)
  
#       respond_to do |format|
#         format.html # renders app/views/locations/index.html.erb
#         format.json { render json: @locations }
#       end
#     end
  
#     # POST /locations
#     def create
#       @location = Location.new(location_params)
  
#       respond_to do |format|
#         if @location.save
#           format.html { redirect_to locations_path, notice: 'Location was successfully created.' }
#           format.json { render json: { status: 'success', location: @location }, status: :created }
#         else
#           format.html { render :new } # optionally create a new.html.erb form
#           format.json { render json: { status: 'error', errors: @location.errors.full_messages }, status: :unprocessable_entity }
#         end
#       end
#     end
  
#     # Optional: GET /locations/new for HTML form
#     def new
#       @location = Location.new
#     end

#     # GET /locations/report?vehicle_id=X&start_time=Y&end_time=Z
# def report
#     locations = Location.where(vehicle_id: params[:vehicle_id])
#     locations = locations.where("timestamp >= ?", params[:start_time]) if params[:start_time].present?
#     locations = locations.where("timestamp <= ?", params[:end_time]) if params[:end_time].present?
#     render json: locations.order(:timestamp)
#   end

#       # GET /locations/:id/edit
#   def edit
#   end

#   # PATCH/PUT /locations/:id
#   def update
#     if @location.update(location_params)
#       redirect_to locations_path, notice: "Location updated successfully."
#     else
#       render :edit
#     end
#   end

#   # DELETE /locations/:id
#   def destroy
#     @location.destroy
#     redirect_to locations_path, notice: "Location deleted successfully."
#   end

#   private

#   def set_location
#     @location = Location.find(params[:id])
#   end
  
#     private
  
#     def location_params
#       params.require(:location).permit(:latitude, :longitude, :timestamp, :vehicle_id)
#     end
#   end
  