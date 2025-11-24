class LocationsController < ActionController::API
  include ErrorHandler

  before_action :set_location, only: [:show, :update, :destroy]

  # GET /locations
  # Optional params: vehicle_id, start_time, end_time, page, per_page
  def index
    locations = filtered_locations

    # Pagination with limits
    page = params.fetch(:page, 1).to_i
    per_page = [params.fetch(:per_page, 20).to_i, 100].min # Max 100 per page
    per_page = 20 if per_page < 1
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

  # POST /locations/batch_create
  # Accepts: { locations: [{ latitude, longitude, timestamp, vehicle_id }, ...] }
  def batch_create
    locations_params = params.require(:locations)
    return render json: { error: "locations array required" }, status: :bad_request unless locations_params.is_a?(Array)

    locations = locations_params.map do |loc_params|
      Location.new(
        latitude: loc_params[:latitude],
        longitude: loc_params[:longitude],
        timestamp: loc_params[:timestamp],
        vehicle_id: loc_params[:vehicle_id]
      )
    end

    if locations.all?(&:valid?)
      saved_count = 0
      Location.transaction do
        locations.each do |location|
          location.save!
          saved_count += 1
        end
      end
      render json: { status: 'success', count: saved_count }, status: :created
    else
      errors = locations.map.with_index do |loc, i|
        [i, loc.errors.full_messages]
      end.to_h
      render json: { status: 'error', errors: errors }, status: :unprocessable_entity
    end
  rescue ActionController::ParameterMissing
    render json: { error: "locations parameter required" }, status: :bad_request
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
    cached_locations = CacheService.get(cache_key)
    if cached_locations
      return render json: JSON.parse(cached_locations)
    end

    # Query DB if cache miss
    locations = filtered_locations.where(vehicle_id: params[:vehicle_id])

    # Cache the result for 60 seconds
    CacheService.set(cache_key, locations.to_json(include: :vehicle), ex: 60)

    render json: locations, include: :vehicle
  end

  private

  def filtered_locations
    locations = Location.includes(:vehicle)
    locations = locations.where(vehicle_id: params[:vehicle_id]) if params[:vehicle_id].present?
    locations = locations.where("timestamp >= ?", params[:start_time]) if params[:start_time].present?
    locations = locations.where("timestamp <= ?", params[:end_time]) if params[:end_time].present?
    locations.order(:timestamp)
  end

  def set_location
    @location = Location.find(params[:id])
  end

  def location_params
    params.require(:location).permit(:latitude, :longitude, :timestamp, :vehicle_id)
  end
end
  