-- HUD System - Server Side
local playerFuel = {}
local FUEL_CONSUMPTION_RATE = 0.5 -- Her saniye %0.5 benzin tüketimi
local MAX_FUEL = 100

addEventHandler("onPlayerJoin", root, function()
    playerFuel[source] = MAX_FUEL
end)

addEventHandler("onPlayerQuit", root, function()
    playerFuel[source] = nil
end)

function getPlayerFuel(player)
    return playerFuel[player] or 0
end

function setPlayerFuel(player, amount)
    if playerFuel[player] then
        playerFuel[player] = math.max(0, math.min(MAX_FUEL, amount))
    end
end

-- Benzin tüketimi timer
setTimer(function()
    for player, fuel in pairs(playerFuel) do
        if isElement(player) and getPedOccupiedVehicle(player) then
            local veh = getPedOccupiedVehicle(player)
            if getVehicleEngineState(veh) then
                playerFuel[player] = math.max(0, fuel - FUEL_CONSUMPTION_RATE)
                
                -- Benzin bittiyse motoru durdur
                if playerFuel[player] <= 0 then
                    setVehicleEngineState(veh, false)
                end
            end
        end
    end
end, 1000, 0)

-- Araç içine girince benzin kontrolü
addEventHandler("onPlayerVehicleEnter", root, function(veh)
    if not playerFuel[source] then
        playerFuel[source] = MAX_FUEL
    end
end)

-- Araçtan çıkınca benzin kaydet
addEventHandler("onPlayerVehicleExit", root, function(veh)
    -- Benzin zaten playerFuel'da kayıtlı
end)

-- Komut: Benzin doldur (admin için)
addCommandHandler("fillfuel", function(player, cmd, targetName)
    if targetName then
        local target = getPlayerFromName(targetName)
        if target then
            playerFuel[target] = MAX_FUEL
            outputChatBox("[HUD] " .. getPlayerName(target) .. " benzin dolduruldu!", player, 0, 255, 0)
            outputChatBox("[HUD] Benzininiz dolduruldu!", target, 0, 255, 0)
        else
            outputChatBox("[HUD] Oyuncu bulunamadı!", player, 255, 0, 0)
        end
    else
        playerFuel[player] = MAX_FUEL
        outputChatBox("[HUD] Benzininiz dolduruldu!", player, 0, 255, 0)
    end
end)