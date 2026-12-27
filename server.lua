-- Another server script can stop or change what is said:
--   AddEventHandler('chatMessage', function(player, name, text) if text == 'x' then CancelEvent() end end)

if Config.Enabled == false then return end

local last = {}

-- At most 5 messages in 5 seconds from one player.
local function tooFast(player)
    local now, times = GetGameTimer(), last[player] or {}
    while times[1] and now - times[1] > 5000 do table.remove(times, 1) end
    last[player] = times
    if #times >= 5 then return true end
    table.insert(times, now)
    return false
end

RegisterNetEvent('chat:message', function(text)
    local player = source
    local name = GetPlayerName(player)
    if not name or type(text) ~= 'string' or #text > 4000 or not utf8.len(text) then return end
    text = text:gsub('%c', ' '):match('^%s*(.-)%s*$')
    local cut = utf8.offset(text, Config.MaxLength + 1)
    if cut then text = text:sub(1, cut - 1) end
    if text == '' then return end
    if tooFast(player) then
        TriggerClientEvent('chat:addMessage', player, 'You are sending messages too fast.')
        return
    end
    if not TriggerEvent('chatMessage', player, name, text) then return end
    print(name .. ': ' .. text)
    TriggerClientEvent('chat:addMessage', -1, { args = { name, text } })
end)

local function tell(text) if Config.JoinMessages then TriggerClientEvent('chat:addMessage', -1, text) end end
AddEventHandler('playerJoining', function() tell((GetPlayerName(source) or 'Someone') .. ' joined.') end)
AddEventHandler('playerDropped', function()
    tell((GetPlayerName(source) or 'Someone') .. ' left.')
    last[source] = nil
end)