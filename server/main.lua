--@@@@@@@  @@@@@@@@@@   @@@@@@@   
--@@@@@@@  @@@@@@@@@@@  @@@@@@@@  
----@@!    @@! @@! @@!  @@!  @@@  
----!@!    !@! !@! !@!  !@!  @!@  
----@!!    @!! !!@ @!@  @!@  !@!  
----!!!    !@!   ! !@!  !@!  !!!  
----!!:    !!:     !!:  !!:  !!!  
----:!:    :!:     :!:  :!:  !:!  
-----::    :::     ::    :::: ::  
-----:      :      :    :: :  :   

---__________________________________________________________________________________________________
---______                   _   _               __                       _        _____            
---  /      /               /  /|    ,        /    )   /     ,         /  `       /    )           
----/------/__----__-------/| /-|-------__---/--------/__--------__--_/__--------/----/----__------
---/      /   ) /___)     / |/  |  /   (_ ` /        /   ) /   /___) /          /    /   /___) | / 
--/______/___/_(___ _____/__/___|_/___(__)_(____/___/___/_/___(___ _/__________/____/___(___ __|/__
                                                                                                  
-------------------------------------------- tmd_coord_collector_free ---------------------------------------

------------------- ═══════════════════════════════════════════════════════════ ------------------
------------------TMD COORD COLLECTOR FREE  -------------------
-------- In-game vector3 grabber ✓ | Live NUI list ✓ | Saves to collected_coords.txt ✓ -----------------
------------------- ═══════════════════════════════════════════════════════════ ------------------


--[[
    TMD Coord Collector (Free) - server  v1.0.2
    The_Og_Rat_King of The MisChief Dev
    Appends each saved session to collected_coords.txt in this resource's folder.
]]

local FILENAME = 'collected_coords.txt'

local function round2(n)
    return math.floor(n * 100 + 0.5) / 100
end

local function canUse(src)
    if not Config.AdminOnly then return true end
    if Config.Ace and IsPlayerAceAllowed(src, Config.Ace) then return true end
    if Config.QbxGroups and #Config.QbxGroups > 0 and GetResourceState('qbx_core') == 'started' then
        for _, group in ipairs(Config.QbxGroups) do
            local ok, has = pcall(function() return exports.qbx_core:HasPermission(src, group) end)
            if ok and has then return true end
        end
    end
    return false
end

RegisterNetEvent('tmd_coord_collector:request', function()
    local src = source
    if canUse(src) then
        TriggerClientEvent('tmd_coord_collector:open', src)
    else
        TriggerClientEvent('chat:addMessage', src, { color = { 255, 100, 100 }, args = { "[TMD Coord]", "You don't have permission to use /pointdev" } })
    end
end)

RegisterNetEvent('tmd_coord_collector:save', function(coords, label)
    local src = source
    if not canUse(src) then return end
    if type(coords) ~= 'table' or #coords == 0 or #coords > (Config.MaxPoints or 500) then return end

    local lines = {}
    for _, c in ipairs(coords) do
        if type(c) == 'vector3' or (type(c) == 'table' and tonumber(c.x)) then
            lines[#lines + 1] = ("vector3(%.2f, %.2f, %.2f)\n"):format(round2(c.x), round2(c.y), round2(c.z))
        end
    end
    if #lines == 0 then return end

    label = (type(label) == 'string' and label ~= '') and label:sub(1, 64):gsub('[\r\n]', ' ') or "Unnamed"
    local header = "\n\n===== SESSION: " .. label .. " - " .. os.date("%Y-%m-%d %H:%M:%S") .. " (" .. #lines .. " coords) =====\n"
    local resource = GetCurrentResourceName()
    local existing = LoadResourceFile(resource, FILENAME) or ""

    local success = SaveResourceFile(resource, FILENAME, existing .. header .. table.concat(lines), -1)
    print(success and ("[TMD] Saved %d coords (%s) from %s"):format(#lines, label, GetPlayerName(src) or src) or "[TMD] Save failed!")
end)

print('^4╔══════════════════════════════════════════════╗')
print('^4║   TMD COORD COLLECTOR FREE    ^8🤘^4             ║')
print('^4║   System loaded. Point taken. And saved.     ║')
print('^4╚══════════════════════════════════════════════╝^7')
