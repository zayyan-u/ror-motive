module ErrorHandler
  extend ActiveSupport::Concern

  included do
    rescue_from ActiveRecord::RecordNotFound, with: :not_found
    rescue_from ActionController::ParameterMissing, with: :bad_request
    rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
  end

  private

  def api_controller?
    is_a?(ActionController::API)
  end

  def not_found(exception)
    if api_controller?
      render json: { error: exception.message || "Record not found" }, status: :not_found
    else
      respond_to do |format|
        format.json { render json: { error: exception.message || "Record not found" }, status: :not_found }
        format.html { redirect_to root_path, alert: "Record not found" }
      end
    end
  end

  def bad_request(exception)
    if api_controller?
      render json: { error: exception.message || "Bad request" }, status: :bad_request
    else
      respond_to do |format|
        format.json { render json: { error: exception.message || "Bad request" }, status: :bad_request }
        format.html { redirect_to root_path, alert: "Bad request" }
      end
    end
  end

  def unprocessable_entity(exception)
    errors = if exception.respond_to?(:record) && exception.record
               exception.record.errors.full_messages
             else
               [exception.message || "Validation failed"]
             end
    if api_controller?
      render json: { errors: errors }, status: :unprocessable_entity
    else
      respond_to do |format|
        format.json { render json: { errors: errors }, status: :unprocessable_entity }
        format.html { redirect_to root_path, alert: errors.join(", ") }
      end
    end
  end
end

