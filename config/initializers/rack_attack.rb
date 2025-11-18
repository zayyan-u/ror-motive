class Rack::Attack
    # Allow local traffic
    safelist('allow-localhost') { |req| req.ip == '127.0.0.1' || req.ip == '::1' }
  
    # General throttle: max 60 requests per minute per IP
    throttle('req/ip', limit: 60, period: 1.minute) do |req|
      req.ip
    end
  
    # Location POST throttle (telemetry endpoint)
    throttle('location/create/ip', limit: 20, period: 1.minute) do |req|
      req.ip if req.path == "/locations" && req.post?
    end
  end
  