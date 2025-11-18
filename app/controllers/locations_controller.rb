class LocationsController < ActionController::API
    before_action :set_location, only: [:show, :update, :destroy]
  
    # GET /locations
    # Optional params: vehicle_id, start_time, end_time
    def index
        locations = Location.includes(:vehicle)
        locations = locations.where(vehicle_id: params[:vehicle_id]) if params[:vehicle_id].present?
        locations = locations.where("timestamp >= ?", params[:start_time]) if params[:start_time].present?
        locations = locations.where("timestamp <= ?", params[:end_time]) if params[:end_time].present?
        locations = locations.order(:timestamp)
        
        # Pagination
        page = params.fetch(:page, 1)
        per_page = params.fetch(:per_page, 20)
        locations = locations.page(page).per(per_page)
      
        render json: {
          current_page: locations.current_page,
          total_pages: locations.total_pages,
          total_count: locations.total_count,
          locations: locations.as_json(include: :vehicle)
        }
      end
      
  
    # GET /locations/:id
    def show
      render json: @location, include: :vehicle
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
  
    # PATCH/PUT /locations/:id
    def update
      if @location.update(location_params)
        render json: { status: 'success', location: @location }
      else
        render json: { status: 'error', errors: @location.errors.full_messages }, status: :unprocessable_entity
      end
    end
  
    # DELETE /locations/:id
    def destroy
      @location.destroy
      render json: { status: 'success', message: 'Location deleted' }
    end
  
    # GET /locations/report?vehicle_id=X&start_time=Y&end_time=Z
    def report
      return render json: { error: "vehicle_id required" }, status: :bad_request unless params[:vehicle_id].present?
  
      # Generate a cache key based on query params
      cache_key = "locations:report:#{params[:vehicle_id]}:#{params[:start_time]}:#{params[:end_time]}"
  
      # Try to fetch cached result
      cached_locations = $redis.get(cache_key)
      if cached_locations
        return render json: JSON.parse(cached_locations)
      end
  
      # Query DB if cache miss
      locations = Location.includes(:vehicle).where(vehicle_id: params[:vehicle_id])
      locations = locations.where("timestamp >= ?", params[:start_time]) if params[:start_time].present?
      locations = locations.where("timestamp <= ?", params[:end_time]) if params[:end_time].present?
      locations = locations.order(:timestamp)
  
      # Cache the result for 60 seconds
      $redis.set(cache_key, locations.to_json(include: :vehicle), ex: 60)
  
      render json: locations, include: :vehicle
    end
  
    private
  
    def set_location
      @location = Location.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      render json: { error: 'Location not found' }, status: :not_found
    end
  
    def location_params
      params.require(:location).permit(:latitude, :longitude, :timestamp, :vehicle_id)
    end
  end
  