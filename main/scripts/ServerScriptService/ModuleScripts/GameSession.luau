 local GameSession = {}

function GameSession.StartGame(sessionId, playerOneId, playerTwoId)
	GameSession[sessionId] = {[playerOneId] = 0, [playerTwoId] = 0, ["winner"] = nil}
end

function GameSession.IncreaseScore(sessionId, playerId)
	if GameSession[sessionId] and GameSession[sessionId][playerId] ~= nil then
		if GameSession[sessionId]["winner"] ~= nil then return end
		GameSession[sessionId][playerId] += 1
		if GameSession[sessionId][playerId] == 5 then
			GameSession.SetWinState(sessionId, playerId)
		end
	end
end

function GameSession.SetWinState(sessionId, winnerId)
	GameSession[sessionId]["winner"] = winnerId
end

function GameSession.GetGameSession(sessionId)
	return GameSession[sessionId]
end

function GameSession.GetGameSessionFromIds(id1, id2)
	local s1 = id1 .. "_" .. id2
	local s2 = id2 .. "_" .. id1
	if GameSession[s2] then
		return s2
	end
	if GameSession[s1] then
		return s1
	end
	
end

function GameSession.EndGame(sessionId)
	GameSession[sessionId] = nil
end
return GameSession
 