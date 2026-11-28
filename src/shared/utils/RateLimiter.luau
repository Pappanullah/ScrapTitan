--!strict

export type Bucket = {
	tokens: number,
	lastRefill: number,
}

export type RateLimiter = {
	_maxTokens: number,
	_refillPerSecond: number,
	_buckets: { [string]: Bucket },
	consume: (self: RateLimiter, key: string | number, cost: number?) -> boolean,
	clear: (self: RateLimiter, key: string | number) -> (),
}

local RateLimiter = {}
RateLimiter.__index = RateLimiter

function RateLimiter.new(maxTokens: number, refillPerSecond: number): RateLimiter
	local self = setmetatable({
		_maxTokens = maxTokens,
		_refillPerSecond = refillPerSecond,
		_buckets = {} :: { [string]: Bucket },
	}, RateLimiter)
	return (self :: any) :: RateLimiter
end

function RateLimiter.consume(self: RateLimiter, key: string | number, cost: number?): boolean
	local bucketKey = tostring(key)
	local now = os.clock()
	local tokenCost = cost or 1

	local bucket = self._buckets[bucketKey]
	if not bucket then
		bucket = {
			tokens = self._maxTokens,
			lastRefill = now,
		}
		self._buckets[bucketKey] = bucket
	end

	local elapsed = math.max(0, now - bucket.lastRefill)
	bucket.tokens = math.min(self._maxTokens, bucket.tokens + elapsed * self._refillPerSecond)
	bucket.lastRefill = now

	if bucket.tokens >= tokenCost then
		bucket.tokens -= tokenCost
		return true
	end

	return false
end

function RateLimiter.clear(self: RateLimiter, key: string | number): ()
	self._buckets[tostring(key)] = nil
end

return RateLimiter
