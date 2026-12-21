--[[
    TMD Coord Collector (Free) - client  v1.0.2
    The_Og_Rat_King of The MisChief Dev

    /pointdev          start a session (asks for a label) / stop and save
    E                  add your current position (feet level, Z - 1.0)
    Up / Down          move the highlight through the list
    Enter / Left/Right delete the highlighted coord
    Left ALT           toggle the mouse cursor (click X on any entry); ALT again to hide it
    Backspace          stop and save (rebindable)
]]

local points           = {}       -- collected vector3s for this session
local isCollecting     = false
local currentLabel     = "Unnamed"
local showingInput     = false    -- label input box is open
local mouseMode        = false    -- cursor on so the X buttons can be clicked
local highlightedIndex = nil

local MIN_DISTANCE = Config.MinDistance or 0.3

local function mathRound(value, decimals)
    if decimals then
        local power = 10 ^ decimals
        return math.floor((value * power) + 0.5) / power
    end
    return math.floor(value + 0.5)
end

local function formatCoord(c)
    return ("vector3(%.2f, %.2f, %.2f)"):format(mathRound(c.x, 2), mathRound(c.y, 2), mathRound(c.z, 2))
end

local function notify(color, text)
    TriggerEvent('chat:addMessage', { color = color, args = { "[TMD Coord]", text } })
end

-- Rebuild the NUI list from `points`
local function refreshUI()
    SendNUIMessage({ action = 'clear' })
    for i, coord in ipairs(points) do
        SendNUIMessage({ action = 'add', index = i, text = formatCoord(coord) })
    end
    if highlightedIndex and highlightedIndex <= #points then
        SendNUIMessage({ action = 'highlight', index = highlightedIndex })
    end
end

-- Remove one point, keep the highlight valid, tell the player the right number
local function deletePoint(idx)
    if not (idx and points[idx]) then return end
    table.remove(points, idx)

    if #points == 0 then
        highlightedIndex = nil
    elseif highlightedIndex then
        if highlightedIndex > idx then
            highlightedIndex = highlightedIndex - 1
        end
        highlightedIndex = math.min(highlightedIndex, #points)
    end

    refreshUI()
    notify({ 255, 150, 50 }, ("Deleted #%d (%d left)"):format(idx, #points))
end

local function setMouseMode(state)
    mouseMode = state and isCollecting or false
    SetNuiFocus(mouseMode, mouseMode)
    SendNUIMessage({ action = 'mouse', state = mouseMode })
end

local function startCollectionThread()
    points = {}
    highlightedIndex = nil

    CreateThread(function()
        while isCollecting do
            Wait(0)

            -- Stop ESC opening the pause menu while a session is running
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 199, true)

            if not mouseMode then
                AddTextEntry('pointDevHelp', ('~INPUT_PICKUP~ add | ~INPUT_CELLPHONE_UP~/~INPUT_CELLPHONE_DOWN~ select | ~INPUT_FRONTEND_ACCEPT~ delete | ~INPUT_CHARACTER_WHEEL~ mouse | Backspace stop+save | Points: %d'):format(#points))
                BeginTextCommandDisplayHelp('pointDevHelp')
                EndTextCommandDisplayHelp(0, false, false, -1)

                -- E (38): add current position
                if IsControlJustReleased(0, 38) then
                    local coords = GetEntityCoords(PlayerPedId()) - vector3(0.0, 0.0, 1.0)
                    local last = points[#points]
                    local dist = last and #(coords - last)
                    if dist and dist < MIN_DISTANCE then
                        notify({ 255, 150, 0 }, "Too close! (" .. mathRound(dist, 2) .. "m)")
                    elseif #points >= (Config.MaxPoints or 500) then
                        notify({ 255, 100, 100 }, "Point limit reached - stop and save first")
                    else
                        table.insert(points, coords)
                        local str = formatCoord(coords)
                        notify({ 0, 255, 100 }, ("Added #%d: %s"):format(#points, str))
                        SendNUIMessage({ action = 'add', index = #points, text = str })
                        highlightedIndex = #points
                        SendNUIMessage({ action = 'highlight', index = highlightedIndex })
                    end
                end

                -- Up (172): previous point, wraps
                if IsControlJustPressed(0, 172) and #points > 0 then
                    highlightedIndex = (not highlightedIndex or highlightedIndex <= 1) and #points or highlightedIndex - 1
                    SendNUIMessage({ action = 'highlight', index = highlightedIndex })
                end

                -- Down (173): next point, wraps
                if IsControlJustPressed(0, 173) and #points > 0 then
                    highlightedIndex = (not highlightedIndex or highlightedIndex >= #points) and 1 or highlightedIndex + 1
                    SendNUIMessage({ action = 'highlight', index = highlightedIndex })
                end

                -- Enter (191) or Left (174) / Right (175): delete the highlighted point
                if IsControlJustPressed(0, 191) or IsControlJustPressed(0, 174) or IsControlJustPressed(0, 175) then
                    deletePoint(highlightedIndex)
                end
            end
        end
    end)
end

local function stopSession()
    isCollecting = false
    mouseMode = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'hide' })

    if #points > 0 then
        TriggerServerEvent('tmd_coord_collector:save', points, currentLabel)
        notify({ 100, 255, 100 }, ("Saved %d coords for %s"):format(#points, currentLabel))
    else
        notify({ 255, 150, 0 }, "No coords collected - nothing saved")
    end

    points = {}
    currentLabel = "Unnamed"
    highlightedIndex = nil
end

-- NUI: label entered, start collecting (game controls stay active)
RegisterNUICallback('submitLabel', function(data, cb)
    currentLabel = (type(data.label) == 'string' and data.label ~= '') and data.label:sub(1, 64) or "Unnamed"
    isCollecting = true
    showingInput = false

    SendNUIMessage({ action = 'startCollection' })
    SetNuiFocus(false, false)
    startCollectionThread()

    notify({ 255, 215, 0 }, "Session started: " .. currentLabel .. " (Backspace or /pointdev to stop)")
    cb('ok')
end)

-- NUI: cancel on the label screen (button or ESC in the label box)
RegisterNUICallback('cancel', function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'hide' })
    showingInput = false
    notify({ 255, 100, 100 }, "Session cancelled")
    cb('ok')
end)

-- NUI: X button on a list entry
RegisterNUICallback('delete', function(data, cb)
    deletePoint(tonumber(data.index))
    cb('ok')
end)

-- NUI: ALT / ESC pressed while the cursor is showing
RegisterNUICallback('mouseOff', function(_, cb)
    setMouseMode(false)
    cb('ok')
end)

-- Server confirms permission, then we open the label box
RegisterNetEvent('tmd_coord_collector:open', function()
    if isCollecting or showingInput then return end
    showingInput = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'show' })
end)

-- /pointdev: stop and save the running session, or ask the server to open one
RegisterCommand('pointdev', function()
    if isCollecting then
        stopSession()
    elseif not showingInput then
        TriggerServerEvent('tmd_coord_collector:request')
    end
end, false)

-- Stop + save key (Backspace by default, rebindable)
RegisterCommand('+tmdcc_stop', function()
    if isCollecting and not mouseMode then stopSession() end
end, false)
RegisterCommand('-tmdcc_stop', function() end, false)
RegisterKeyMapping('+tmdcc_stop', 'TMD Coord Collector: stop + save', 'keyboard', Config.StopKey or 'BACK')

-- Mouse cursor toggle (Left ALT by default, rebindable)
RegisterCommand('+tmdcc_mouse', function()
    if isCollecting then setMouseMode(not mouseMode) end
end, false)
RegisterCommand('-tmdcc_mouse', function() end, false)
RegisterKeyMapping('+tmdcc_mouse', 'TMD Coord Collector: toggle mouse', 'keyboard', Config.MouseKey or 'LMENU')

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then SetNuiFocus(false, false) end
end)
