# Soft global ceiling on AI calls per day, backed by the cache. Guards against
# runaway spend (distributed or legit) beyond per-IP rate limits. Tune with
# ENV["AI_DAILY_LIMIT"] (0 disables the ceiling). The cache is injectable so it
# can be exercised in tests (the test env uses :null_store).
class AiBudget
  def self.limit
    (ENV["AI_DAILY_LIMIT"] || "2000").to_i
  end

  def self.cache_key
    "ai_budget:#{Date.current.iso8601}"
  end

  def self.count(cache = Rails.cache)
    cache.read(cache_key).to_i
  end

  def self.exceeded?(cache = Rails.cache)
    limit.positive? && count(cache) >= limit
  end

  # Non-atomic read-modify-write is fine for a soft budget.
  def self.record_call(cache = Rails.cache)
    cache.write(cache_key, count(cache) + 1, expires_in: 2.days)
  end
end
