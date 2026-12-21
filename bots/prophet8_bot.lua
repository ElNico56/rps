-- prophet_bot

local NGRAM_COUNT = 8

return {
	name = "ProphetBot8",
	func = function(moves)
		if #moves == 0 then return math.random(1, 3) end
        if #moves < NGRAM_COUNT then
            local onegrams = {0, 0, 0}
            for i = 1, #moves do
                onegrams[moves[i].opp] = onegrams[moves[i].opp] + 1
            end
            local bestmove = nil
            local bestmovescore = -999999
            for i = 1, 3 do
                if onegrams[i] > bestmovescore then
                    bestmove = i
                    bestmovescore = onegrams[i]
                end            
            end
            return bestmove
        end
        local ngrams = {}
        for i = 1, math.pow(3, NGRAM_COUNT) + 1 do
            ngrams[i] = 0
        end
        for i = 1, ((#moves) - NGRAM_COUNT + 1) do
            local index = 0
            for j = 1, NGRAM_COUNT do
                index = index * 3
                index = index + (moves[i + j - 1].opp - 1)
            end
            ngrams[index + 1] = ngrams[index + 1] + 1
        end
        local bestmove = nil
        local bestmovescore = -999999
        for i = 1, 3 do
            local index = 0
            for j = 1, (NGRAM_COUNT - 1) do
                index = index * 3
                index = index + (moves[((#moves) - NGRAM_COUNT) + j].opp - 1)
            end
            index = index * 3
            index = index + i
            if ngrams[index] > bestmovescore then
                bestmove = i
                bestmovescore = ngrams[index]
            end            
        end
		return BEATS[bestmove]
	end
}
