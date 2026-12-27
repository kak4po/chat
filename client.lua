-- Other resources can put a line in the chat too:
--   client:  TriggerEvent('chat:addMessage', { args = { 'Name', 'text' }, color = { 255, 120, 120 } })
--   server:  TriggerClientEvent('chat:addMessage', -1, 'A line without a name')     -1 is everyone, or give a player's ID

if Config.Enabled == false then return end

local rows, sent = {}, {}                       -- the lines on the screen, and what you typed before
local typing, back, scroll, shown = false, 0, 0, -1000000
local plain, bold = { size = Config.TextSize }, { size = Config.TextSize, bold = true }
local tall = Config.TextSize + 8

local function width(text, style) return SudoSix.GetTextWidth(text, style) end

-- Splits a text into lines that fit. The first one has less room, because the name is in front of it.
local function wrap(text, first)
    local out, line, room = {}, '', Config.Width - first
    local function push() table.insert(out, line) line, room = '', Config.Width end
    for word in text:gmatch('%S+') do
        local with = line == '' and word or line .. ' ' .. word
        if width(with, plain) <= room then line = with
        else
            if line ~= '' or #out == 0 and first > 0 and width(word, plain) <= Config.Width then push() end
            if width(word, plain) <= room then line = word
            else
                for _, code in utf8.codes(word) do -- one very long word
                    local letter = utf8.char(code)
                    if line ~= '' and width(line .. letter, plain) > room then push() end
                    line = line .. letter
                end
            end
        end
    end
    if line ~= '' or #out == 0 then push() end
    return out
end

local function clean(text)
    text = tostring(text):gsub('%c', ' ')
    return utf8.len(text) and text or '?'
end

local function add(message)
    if type(message) ~= 'table' then message = { args = { message } } end
    local args = type(message.args) == 'table' and message.args or {}
    local name, text = args[2] ~= nil and clean(args[1]) or nil, clean(args[2] ~= nil and args[2] or args[1] or '')
    local color = type(message.color) == 'table' and message.color or nil
    local first = name and width(name .. ':', bold) + 8 or 0
    for i, line in ipairs(wrap(text, first)) do
        table.insert(rows, {
            name = i == 1 and name and name .. ':' or nil, nameColor = color or Config.NameColor,
            text = line, textColor = name and Config.TextColor or color or Config.InfoColor, x = i == 1 and first or 0,
        })
    end
    while #rows > 200 do table.remove(rows, 1) end
    shown, scroll = GetGameTimer(), 0
end

RegisterNetEvent('chat:addMessage', add)
RegisterNetEvent('chat:clear', function() rows = {} end)

local function close()
    typing, scroll, shown = false, 0, GetGameTimer()
    SudoSix.StopTyping()
end

local function send(text)
    text = text:match('^%s*(.-)%s*$')
    close()
    if text == '' then return end
    if sent[#sent] ~= text then table.insert(sent, text) end
    if #sent > 50 then table.remove(sent, 1) end
    if text:sub(1, 1) == '/' then
        if #text > 1 then ExecuteCommand(text:sub(2)) end
    else
        TriggerServerEvent('chat:message', text)
    end
end

local function older(step)
    back = math.clamp(back + step, 0, #sent)
    SudoSix.SetTyping(back == 0 and '' or sent[#sent + 1 - back])
end

local function rgba(c, a) return { c[1], c[2], c[3], a } end

local function draw(alpha)
    local last = #rows - scroll
    local y = Config.Y
    for i = math.max(1, last - Config.Lines + 1), last do
        local row = rows[i]
        local wide = row.x + width(row.text, plain)
        SudoSix.DrawRect(Config.X - 8, y, (typing and Config.Width or wide) + 16, tall, 24, 24, 26, alpha * 0.6)
        if row.name then SudoSix.DrawText(row.name, Config.X, y, { size = Config.TextSize, bold = true, height = tall, color = rgba(row.nameColor, alpha) }) end
        if row.text ~= '' then SudoSix.DrawText(row.text, Config.X + row.x, y, { size = Config.TextSize, height = tall, color = rgba(row.textColor, alpha) }) end
        y += tall
    end
    return y
end

-- The box you type in. A long text moves along so you always see where you are.
local function drawBox(y, text, before)
    y += 6
    SudoSix.DrawRect(Config.X - 8, y, Config.Width + 16, tall + 10, 24, 24, 26, 225)
    SudoSix.DrawRect(Config.X - 8, y, 4, tall + 10, 154, 108, 74, 255)
    local room, from = Config.Width - 16, 1
    while width(before:sub(from), plain) > room do from = utf8.offset(before, 2, from) or #before + 1 end
    local rest = text:sub(from)
    while width(rest, plain) > room + 8 do rest = rest:sub(1, utf8.offset(rest, -1) - 1) end
    local style = { size = Config.TextSize, height = tall + 10, color = rgba(Config.TextColor, 255) }
    if text == '' then
        style.color = rgba(Config.InfoColor, 170)
        SudoSix.DrawText('Say something, or / for a command', Config.X + 8, y, style)
    elseif rest ~= '' then
        SudoSix.DrawText(rest, Config.X + 4, y, style)
    end
    if GetGameTimer() % 1060 < 530 then SudoSix.DrawRect(Config.X + 4 + width(before:sub(from), plain), y + 7, 2, tall - 4, 241, 230, 210, 255) end
end

local function step()
    local text, before, keys = SudoSix.GetTyping()
    if not text then close() return end -- the F8 console took over
    for _, key in ipairs(keys) do
        if key == 'ENTER' then send(text) return
        elseif key == 'ESC' then close() return
        elseif key == 'UP' then older(1) elseif key == 'DOWN' then older(-1)
        elseif key == 'PAGEUP' then scroll = math.clamp(scroll + 5, 0, math.max(0, #rows - Config.Lines))
        elseif key == 'PAGEDOWN' then scroll = math.max(0, scroll - 5) end
    end
    drawBox(draw(255), text, before)
end

RegisterCommand('chat', function()
    if typing or not SudoSix.StartTyping('', Config.MaxLength) then return end
    typing, back = true, 0
    CreateThread(function() while typing do step() Wait(0) end end)
end, false, 'opens the chat')
RegisterKeyMapping('chat', 'Open the chat', 'keyboard', Config.Key)
RegisterCommand('clearchat', function() rows = {} end, false, 'empties your chat')

CreateThread(function()
    while true do
        local left = shown + Config.ShowFor * 1000 - GetGameTimer()
        if not typing and left > 0 and #rows > 0 then draw(math.min(255, left * 255 / 600)) Wait(0) else Wait(typing and 0 or 50) end
    end
end)
