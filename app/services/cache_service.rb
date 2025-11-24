class CacheService
  def self.redis
    @redis ||= begin
      Redis.new(url: ENV.fetch("REDIS_URL") { "redis://localhost:6379/1" })
    rescue Redis::BaseError => e
      Rails.logger.error("Redis connection failed: #{e.message}")
      nil
    end
  end

  def self.get(key)
    return nil unless redis
    redis.get(key)
  rescue Redis::BaseError => e
    Rails.logger.error("Redis get failed: #{e.message}")
    nil
  end

  def self.set(key, value, ex: nil)
    return false unless redis
    if ex
      redis.set(key, value, ex: ex)
    else
      redis.set(key, value)
    end
    true
  rescue Redis::BaseError => e
    Rails.logger.error("Redis set failed: #{e.message}")
    false
  end

  def self.keys(pattern)
    return [] unless redis
    redis.keys(pattern)
  rescue Redis::BaseError => e
    Rails.logger.error("Redis keys failed: #{e.message}")
    []
  end

  def self.del(*keys)
    return false unless redis
    redis.del(*keys)
    true
  rescue Redis::BaseError => e
    Rails.logger.error("Redis del failed: #{e.message}")
    false
  end
end

