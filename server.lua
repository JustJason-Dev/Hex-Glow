local active, last, revision = {}, {}, 0
local key = 'hexGlow:color'
local function clear(src)
    active[src] = nil
    if GetPlayerName(src) then Player(src).state:set(key, false, true) end
end
RegisterCommand(Config.Command, function(src, args)
    if src == 0 then return end
    local arg = args[1] and args[1]:lower()
    if arg == 'off' or (not arg and active[src]) then clear(src); return end
    local color = arg and tonumber(arg) or Config.DefaultColor
    if arg and not tonumber(arg) then color = nil end
    if not color or not Config.Colors[color] then
        TriggerClientEvent('chat:addMessage', src, {args={'Hex-Glow', 'Use /'..Config.Command..' [1-9|off]'}})
        return
    end
    local now = os.time()
    if last[src] and now - last[src] < Config.Cooldown then return end
    last[src] = now
    revision = revision + 1
    local token = revision
    active[src] = token
    Player(src).state:set(key, color, true)
    if Config.Duration > 0 then
        SetTimeout(math.floor(Config.Duration * 1000), function()
            if active[src] == token then clear(src) end
        end)
    end
end, false)
AddEventHandler('playerDropped', function() active[source] = nil; last[source] = nil end)
AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, id in ipairs(GetPlayers()) do clear(tonumber(id)) end
end)
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for _, id in ipairs(GetPlayers()) do clear(tonumber(id)) end
end)
