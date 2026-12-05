local nearby = {}
local key = 'hexGlow:color'
-- Cache streamed players periodically, not every frame.
CreateThread(function()
    while true do
        local list = {}
        local origin = GetEntityCoords(PlayerPedId())
        for _, player in ipairs(GetActivePlayers()) do
            local color = Player(GetPlayerServerId(player)).state[key]
            if type(color) == 'number' and Config.Colors[color] then
                local ped = GetPlayerPed(player)
                if DoesEntityExist(ped) and #(GetEntityCoords(ped) - origin) <= Config.RenderDistance then
                    list[#list+1] = {player = player, color = color}
                end
            end
        end
        nearby = list
        Wait(200)
    end
end)
-- Dynamic lights must be drawn each frame while visible.
CreateThread(function()
    while true do
        if #nearby == 0 then
            Wait(150)
        else
            for _, entry in ipairs(nearby) do
                if NetworkIsPlayerActive(entry.player) then
                    local ped = GetPlayerPed(entry.player)
                    if DoesEntityExist(ped) then
                        local pos = GetEntityCoords(ped)
                        local rgb = Config.Colors[entry.color]
                        DrawLightWithRange(pos.x, pos.y, pos.z + Config.Height,
                            rgb[1], rgb[2], rgb[3], Config.Radius, Config.Intensity)
                    end
                end
            end
            Wait(0)
        end
    end
end)
