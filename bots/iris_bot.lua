local function addNmod3(n)
	return function(s)
		if #s < 1 then return end
		local p = s[#s]
		p = p + n
		local out = ((p - 1) % 3) + 1
		s[#s+1] = out
	end
end
local INSTRS = {
	-- noop (copy opponent)
	function(s) end,
	-- invert last
	function(s)
		if #s < 1 then return end
		if BEATS[s[#s]] == nil then return end
		s[#s] = BEATS[s[#s]]
	end,
	-- mod clamp
	function(s)
		if #s < 1 then return end
		s[#s] = (s[#s] % 3) + 1
	end,
	-- dup
	function(s)
		if #s < 1 then return end
		s[#s+1] = s[#s]
	end,
	addNmod3(1),
	addNmod3(2),
	function(s) -- push sum last two
		if #s < 2 then return end
		s[#s+1] = s[#s] + s[#s - 1]
	end,
	function(s) -- push mult last two
		if #s < 2 then return end
		s[#s+1] = s[#s] * s[#s - 1]
	end,
	function(s) -- push sub last two
		if #s < 2 then return end
		s[#s+1] = s[#s] - s[#s - 1]
	end,
	function(s) -- push sum all previous
		if #s < 1 then return end
		local sum = 0
		for i = 1, #s do sum = sum + s[i] end
		s[#s+1] = sum
	end,
	function(s) -- push mult all previous
		if #s < 1 then return end
		local sum = 0
		for i = 1, #s do sum = sum * s[i] end
		s[#s+1] = sum
	end,
	function(s) -- push most frequent
		if #s < 1 then return end
		local freq = {}
		for i = 1, #s do
			if freq[s[i]] == nil then freq[s[i]] = 0 end
			freq[s[i]] = freq[s[i]] + 1
		end
		local maxElem = -1
		local maxIndex = 0
		for index, value in ipairs(freq) do
			if value > maxElem then
				maxElem = value
				maxIndex = index
			end
		end
		s[#s+1] = maxIndex
	end,
	function(s) -- push least frequent
		if #s < 1 then return end
		local freq = {}
		for i = 1, #s do
			if freq[s[i]] == nil then freq[s[i]] = 0 end
			freq[s[i]] = freq[s[i]] + 1
		end
		local minElem = 99999999999
		local minIndex = 0
		for index, value in ipairs(freq) do
			if value < minElem then
				minElem = value
				minIndex = index
			end
		end
		s[#s+1] = minIndex
	end,
}

local function VMIter(n)
	local digits = {}
	local new = {}
	for i = 2, n do digits[i] = 1 end
	digits[1] = 0
	return function()
		digits[1] = digits[1] + 1
		for i = 1, n do
			if digits[i] > #INSTRS then
				digits[i] = 1
				digits[i + 1] = (digits[i + 1] or 1) + 1
			end
			new[i] = INSTRS[digits[i]]
		end
		if digits[n + 1] ~= nil then return nil end
		return new
	end
end

local function initState(moves, till)
	local out = {}
	for i = 1, till do
		out[#out+1] = moves[i].me
	end
	return out
end

local function movefunc(moves)
	local randomTarget = math.random(1, 3)
	if #moves == 0 then return randomTarget end
	local target = randomTarget
	local state = {}

	for vm in VMIter(2) do
		for kmove, move in ipairs(moves) do
			state = initState(moves, kmove)
			for i = 1, #vm do vm[i](state) end
			if moves[kmove + 1] ~= nil and
				state[#state] ~= moves[kmove + 1].opp then
				goto nextvm
			end
			if kmove == (#moves - 1) then
				state = initState(moves, #moves)
				for i = 1, #vm do vm[i](state) end
				target = BEATS[state[#state]]
				goto ret
			end
		end
		::nextvm::
	end
	::ret::
	if BEATS[target] == nil then target = randomTarget end -- let's not crash other bots by sending weird values, oops
	return target
end

return {
	name = "Iris Bot",
	func = movefunc
}
