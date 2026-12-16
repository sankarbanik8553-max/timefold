--!strict
-- RateLimiter.luau
-- Token bucket per key. `clock` is injected so it can be tested without Roblox.

local RateLimiter = {}
RateLimiter.__index = RateLimiter

export type RateLimiter = typeof(setmetatable(
	{} :: {
		rate: number,
		burst: number,
		clock: () -> number,
		buckets: { [any]: { tokens: number, last: number } },
	},
	RateLimiter
))

function RateLimiter.new(rate: number, burst: number, clock: () -> number): RateLimiter
	return setmetatable({ rate = rate, burst = burst, clock = clock, buckets = {} }, RateLimiter)
end

function RateLimiter.Allow(self: RateLimiter, key: any): boolean
	local now = self.clock()
	local bucket = self.buckets[key]
	if not bucket then
		bucket = { tokens = self.burst, last = now }
		self.buckets[key] = bucket
	end
	bucket.tokens = math.min(self.burst, bucket.tokens + (now - bucket.last) * self.rate)
	bucket.last = now
	if bucket.tokens >= 1 then
		bucket.tokens -= 1
		return true
	end
	return false
end

function RateLimiter.Forget(self: RateLimiter, key: any)
	self.buckets[key] = nil
end

return RateLimiter
