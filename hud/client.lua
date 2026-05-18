-- HUD System - Client Side
local hudFont = nil
local screenW, screenH = guiGetScreenSize()

-- HUD ayarları
local HUD_SCALE = 1.0
local HUD_OPACITY = 200
local HUD_COLOR_BG = tocolor(0, 0, 0, 180)
local HUD_COLOR_TEXT = tocolor(255, 255, 255, 255)
local HUD_COLOR_GREEN = tocolor(0, 255, 0, 255)
local HUD_COLOR_YELLOW = tocolor(255, 255, 0, 255)
local HUD_COLOR_RED = tocolor(255, 0, 0, 255)
local HUD_COLOR_BLUE = tocolor(0, 136, 255, 255)
local HUD_COLOR_ORANGE = tocolor(255, 165, 0, 255)

-- Font yükle
function loadHUDFont()
    hudFont = dxCreateFont("fonts/Tungsten-Bold.ttf", 16)
    if not hudFont then
        outputChatBox("[HUD] Font yüklenemedi, varsayılan font kullanılıyor!")
        hudFont = "default-bold"
    end
end

addEventHandler("onClientResourceStart", resourceRoot, function()
    loadHUDFont()
end)

-- Yardımcı fonksiyonlar
function dxDrawTextCustom(text, x, y, w, h, color, scale, alignX, alignY, clip, wordBreak, postGUI, colorCoded, subPixelPositioning, fRotation, fRotationCenterX, fRotationCenterY)
    dxDrawText(text, x, y, x + w, y + h, color, scale, hudFont, alignX or "left", alignY or "top", clip or false, wordBreak or false, postGUI or false, colorCoded or false, subPixelPositioning or false, fRotation or 0, fRotationCenterX or 0, fRotationCenterY or 0)
end

function dxDrawRectangleCustom(x, y, w, h, color, postGUI)
    dxDrawRectangle(x, y, w, h, color, postGUI or false)
end

-- Araç bilgileri
function getVehicleSpeed(veh)
    local vx, vy, vz = getElementVelocity(veh)
    local speed = math.sqrt(vx^2 + vy^2 + vz^2) * 180
    return math.floor(speed)
end

function getVehicleGear(speed)
    if speed == 0 then return "N" end
    if speed < 30 then return "1" end
    if speed < 60 then return "2" end
    if speed < 90 then return "3" end
    if speed < 120 then return "4" end
    return "5"
end

function getVehicleHealthPercent(veh)
    local health = getElementHealth(veh)
    return math.max(0, math.min(100, (health - 250) / 7.5))
end

function getVehicleName(veh)
    local model = getElementModel(veh)
    local name = getVehicleNameFromModel(model)
    return name or "Bilinmeyen"
end

-- Silah bilgileri
function getWeaponInfo()
    local weapon = getPedWeapon(localPlayer)
    if weapon == 0 then return "Yumruk", 0, 0 end
    
    local weaponName = getWeaponNameFromID(weapon)
    local ammo = getPedTotalAmmo(localPlayer)
    local clip = getPedAmmoInClip(localPlayer)
    
    -- Türkçe isimler
    local weaponNames = {
        ["Brass Knuckles"] = "Yumruk",
        ["Golf Club"] = "Golf Sopası",
        ["Night Stick"] = "Baton",
        ["Knife"] = "Bıçak",
        ["Baseball Bat"] = "Beyzbol Sopası",
        ["Shovel"] = "Kürek",
        ["Pool Cue"] = "Bilardo Sopası",
        ["Katana"] = "Katana",
        ["Chainsaw"] = "Testere",
        ["Purple Dildo"] = "Purple Dildo",
        ["White Dildo"] = "White Dildo",
        ["Long White Dildo"] = "Long White Dildo",
        ["Flowers"] = "Çiçek",
        ["Cane"] = "Baston",
        ["Grenade"] = "El Bombası",
        ["Tear Gas"] = "Biber Gazı",
        ["Molotov Cocktail"] = "Molotof",
        ["Colt 45"] = "Colt 45",
        ["Silenced Pistol"] = "Tabanca",
        ["Desert Eagle"] = "Desert Eagle",
        ["Normal Shotgun"] = "Pompalı",
        ["Sawnoff Shotgun"] = "Kesik Pompalı",
        ["Combat Shotgun"] = "Combat Pompalı",
        ["Uzi"] = "Uzi",
        ["MP5"] = "MP5",
        ["AK47"] = "AK-47",
        ["M4"] = "M4",
        ["Tec9"] = "Tec-9",
        ["Rifle"] = "Tüfek",
        ["Sniper Rifle"] = "Keskin Nişancı",
        ["Rocket Launcher"] = "Roketatar",
        ["Heat Seaker"] = "Güdümlü Roket",
        ["Flamethrower"] = "Alev Makinesi",
        ["Minigun"] = "Minigun",
        ["Satchel Charges"] = "C4",
        ["Detonator"] = "Detonatör",
        ["Spray Can"] = "Sprey",
        ["Fire Extinguisher"] = "Yangın Söndürücü",
        ["Camera"] = "Kamera",
        ["Night Vision Goggles"] = "Gece Görüşü",
        ["Infrared Vision Goggles"] = "Kızılötesi",
        ["Parachute"] = "Paraşüt"
    }
    
    local displayName = weaponNames[weaponName] or weaponName
    return displayName, ammo, clip
end

-- HUD çizim fonksiyonları
function drawProgressBar(x, y, w, h, percent, color, bgColor, borderColor)
    -- Arka plan
    dxDrawRectangleCustom(x, y, w, h, bgColor or tocolor(50, 50, 50, 200))
    
    -- Doluluk
    local fillW = math.max(0, (w - 4) * (percent / 100))
    dxDrawRectangleCustom(x + 2, y + 2, fillW, h - 4, color)
    
    -- Kenarlık
    dxDrawRectangleCustom(x, y, w, 1, borderColor or tocolor(100, 100, 100, 255))
    dxDrawRectangleCustom(x, y + h - 1, w, 1, borderColor or tocolor(100, 100, 100, 255))
    dxDrawRectangleCustom(x, y, 1, h, borderColor or tocolor(100, 100, 100, 255))
    dxDrawRectangleCustom(x + w - 1, y, 1, h, borderColor or tocolor(100, 100, 100, 255))
end

function getColorForPercent(percent)
    if percent > 60 then return HUD_COLOR_GREEN end
    if percent > 30 then return HUD_COLOR_YELLOW end
    return HUD_COLOR_RED
end

-- Ana HUD çizim fonksiyonu
function drawHUD()
    local veh = getPedOccupiedVehicle(localPlayer)
    
    if veh then
        drawVehicleHUD(veh)
    else
        drawPedHUD()
    end
end

-- Araç HUD
function drawVehicleHUD(veh)
    local speed = getVehicleSpeed(veh)
    local gear = getVehicleGear(speed)
    local health = getVehicleHealthPercent(veh)
    local fuel = getElementData(veh, "fuel") or 100
    local engineOn = getVehicleEngineState(veh)
    local vehName = getVehicleName(veh)
    
    -- Panel boyutları
    local panelW = 280 * HUD_SCALE
    local panelH = 180 * HUD_SCALE
    local panelX = screenW - panelW - 20
    local panelY = screenH - panelH - 20
    
    -- Arka plan
    dxDrawRectangleCustom(panelX, panelY, panelW, panelH, HUD_COLOR_BG)
    dxDrawRectangleCustom(panelX, panelY, panelW, 2, HUD_COLOR_GREEN)
    
    -- Başlık
    dxDrawTextCustom(vehName, panelX + 10, panelY + 5, panelW - 20, 20, HUD_COLOR_TEXT, 0.8 * HUD_SCALE, "left", "top")
    
    -- Hız göstergesi
    local speedY = panelY + 30
    dxDrawTextCustom("HIZ", panelX + 10, speedY, 60, 20, HUD_COLOR_TEXT, 0.7 * HUD_SCALE, "left", "top")
    dxDrawTextCustom(speed .. " km/h", panelX + 70, speedY - 5, panelW - 80, 40, HUD_COLOR_GREEN, 1.2 * HUD_SCALE, "right", "top")
    
    -- Vites göstergesi
    local gearY = speedY + 35
    dxDrawTextCustom("VİTES", panelX + 10, gearY, 60, 20, HUD_COLOR_TEXT, 0.7 * HUD_SCALE, "left", "top")
    dxDrawTextCustom(gear, panelX + 70, gearY - 5, 40, 40, HUD_COLOR_ORANGE, 1.2 * HUD_SCALE, "right", "top")
    
    -- Motor durumu
    local engineY = gearY + 30
    dxDrawTextCustom("MOTOR", panelX + 10, engineY, 60, 20, HUD_COLOR_TEXT, 0.7 * HUD_SCALE, "left", "top")
    local engineColor = engineOn and HUD_COLOR_GREEN or HUD_COLOR_RED
    local engineText = engineOn and "ÇALIŞIYOR" or "DURDU"
    dxDrawTextCustom(engineText, panelX + 70, engineY, panelW - 80, 20, engineColor, 0.8 * HUD_SCALE, "right", "top")
    
    -- Benzin çubuğu
    local fuelY = engineY + 30
    dxDrawTextCustom("BENZİN", panelX + 10, fuelY, 60, 20, HUD_COLOR_TEXT, 0.7 * HUD_SCALE, "left", "top")
    local fuelColor = getColorForPercent(fuel)
    drawProgressBar(panelX + 70, fuelY + 2, panelW - 80, 16, fuel, fuelColor, tocolor(50, 50, 50, 200), tocolor(100, 100, 100, 255))
    dxDrawTextCustom(math.floor(fuel) .. "%", panelX + panelW - 10, fuelY, 40, 20, fuelColor, 0.7 * HUD_SCALE, "right", "top")
    
    -- Hasar çubuğu
    local healthY = fuelY + 25
    dxDrawTextCustom("HASAR", panelX + 10, healthY, 60, 20, HUD_COLOR_TEXT, 0.7 * HUD_SCALE, "left", "top")
    local healthColor = getColorForPercent(health)
    drawProgressBar(panelX + 70, healthY + 2, panelW - 80, 16, health, healthColor, tocolor(50, 50, 50, 200), tocolor(100, 100, 100, 255))
    dxDrawTextCustom(math.floor(health) .. "%", panelX + panelW - 10, healthY, 40, 20, healthColor, 0.7 * HUD_SCALE, "right", "top")
end

-- Yaya HUD
function drawPedHUD()
    local weaponName, ammo, clip = getWeaponInfo()
    
    -- Panel boyutları
    local panelW = 200 * HUD_SCALE
    local panelH = 60 * HUD_SCALE
    local panelX = screenW - panelW - 20
    local panelY = (screenH / 2) - 50 -- Sağ ortanın biraz üstü
    
    -- Arka plan
    dxDrawRectangleCustom(panelX, panelY, panelW, panelH, HUD_COLOR_BG)
    dxDrawRectangleCustom(panelX, panelY, panelW, 2, HUD_COLOR_BLUE)
    
    -- Silah ismi
    dxDrawTextCustom(weaponName, panelX + 10, panelY + 5, panelW - 20, 25, HUD_COLOR_TEXT, 0.9 * HUD_SCALE, "left", "top")
    
    -- Mermi bilgisi
    local ammoText = ammo .. " / " .. clip
    dxDrawTextCustom(ammoText, panelX + 10, panelY + 30, panelW - 20, 25, HUD_COLOR_ORANGE, 0.8 * HUD_SCALE, "left", "top")
end

-- Render event
addEventHandler("onClientRender", root, drawHUD)

-- Araç içine girince/çıkınca benzin senkronizasyonu
addEventHandler("onClientPlayerVehicleEnter", localPlayer, function(veh)
    -- Server'dan benzin bilgisini al
    triggerServerEvent("hud:requestFuel", localPlayer)
end)

addEventHandler("onClientPlayerVehicleExit", localPlayer, function(veh)
    -- Benzin zaten server'da kayıtlı
end)

-- Server'dan benzin bilgisi alındığında
addEvent("hud:receiveFuel", true)
addEventHandler("hud:receiveFuel", root, function(fuel)
    local veh = getPedOccupiedVehicle(localPlayer)
    if veh then
        setElementData(veh, "fuel", fuel)
    end
end)

-- Benzin güncelleme timer
setTimer(function()
    local veh = getPedOccupiedVehicle(localPlayer)
    if veh then
        local fuel = getElementData(veh, "fuel")
        if fuel then
            setElementData(veh, "fuel", math.max(0, fuel - 0.5))
        end
    end
end, 1000, 0)