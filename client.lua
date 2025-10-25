local RSGCore = exports['rsg-core']:GetCoreObject()

local JOB_NAME = Config.JobName or 'tabernero'
local blips = {}
local targetZones = {}
local openState = {}

local function isCorrectJob()
    local data = RSGCore.Functions.GetPlayerData()
    return data and data.job and data.job.name == JOB_NAME
end

local function isOnDuty()
    local data = RSGCore.Functions.GetPlayerData()
    return data and data.job and data.job.name == JOB_NAME and data.job.onduty == true
end

local function applyBlipColor(blip, isOpen)
    if not blip then return end
    local color = nil
    local modifier = nil
    if Config.Blip then
        color = (isOpen and Config.Blip.openColor) or Config.Blip.closedColor or Config.Blip.color
        modifier = isOpen and Config.Blip.openModifier or Config.Blip.closedModifier
    end
    if color and type(SetBlipColour) == 'function' then
        pcall(SetBlipColour, blip, color)
    end
    if modifier and type(BlipAddModifier) == 'function' then
        pcall(BlipAddModifier, blip, joaat(modifier))
    end
end

local function createTavernBlip(coords, label, isOpen)
    local x, y, z = coords.x, coords.y, coords.z
    local blip

    if type(BlipAddForCoords) == 'function' then
        blip = BlipAddForCoords(joaat('BLIP_STYLE_CREATOR_DEFAULT'), x, y, z)
        local sprite = (Config.Blip and Config.Blip.sprite) or 'blip_saloon'
        if sprite and type(SetBlipSprite) == 'function' then
            pcall(SetBlipSprite, blip, joaat(sprite))
        end
        applyBlipColor(blip, isOpen)
        if Config.Blip and Config.Blip.scale then
            pcall(SetBlipScale, blip, Config.Blip.scale)
        end
        if label then
            pcall(SetBlipName, blip, label)
        end
    else
        -- Fallback para entornos sin natives modernos
        blip = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, x, y, z)
        Citizen.InvokeNative(0x74F74D3207ED525C, blip, joaat('blip_saloon'))
        Citizen.InvokeNative(0x662D364ABF16DE2F, blip, 1.0)
    end

    return blip
end

CreateThread(function()
    Wait(500)
    RSGCore.Functions.TriggerCallback('raid_tabernscript:getStates', function(states)
        for i, _ in pairs(Config.Taverns or {}) do
            openState[i] = states and states[i] or false
        end
        for i, t in pairs(Config.Taverns or {}) do
            if t.enabled and t.blip then
                local label = t.name or (Config.Blip and Config.Blip.label) or 'Taberna'
                blips[i] = createTavernBlip(t.blip, label, openState[i])
            end
        end
    end)
end)

RegisterCommand('coords', function()
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local h = GetEntityHeading(ped)
    local s = string.format('vector3(%.2f, %.2f, %.2f), heading = %.2f', c.x, c.y, c.z, h)
    print('[coords] ' .. s)
    if lib and lib.notify then
        lib.notify({ title = 'Coordenadas', description = s, type = 'inform', duration = 6000 })
    end
    if lib and lib.setClipboard then
        lib.setClipboard(s)
    end
end, false)

local function addTargetZone(index, t)
    local label = (Config.Texts and Config.Texts.prompt) or 'Entrar/Salir de servicio'
    local id = exports.ox_target:addSphereZone({
        coords = vec3(t.servicePoint.x, t.servicePoint.y, t.servicePoint.z),
        radius = t.radius or 2.0,
        debug = false,
        options = {
            {
                name = ('raid_tabernscript:toggle:%s'):format(index),
                icon = 'fa-solid fa-briefcase',
                label = label,
                distance = (t.radius or 2.0) + 0.5,
                onSelect = function()
                    TriggerServerEvent('raid_tabernscript:server:toggleDuty')
                end,
                canInteract = function()
                    return isCorrectJob()
                end,
            },
        },
    })
    targetZones[#targetZones + 1] = id
end

CreateThread(function()
    Wait(500)
    for i, t in pairs(Config.Taverns or {}) do
        if t.enabled and t.servicePoint then
            addTargetZone(i, t)
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, id in ipairs(targetZones) do
        pcall(function()
            exports.ox_target:removeZone(id)
        end)
    end
    targetZones = {}
end)

local function nearestIndex()
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local bestIndex, bestDist
    for i, t in pairs(Config.Taverns or {}) do
        if t.enabled and t.servicePoint then
            local d = #(c - t.servicePoint)
            if not bestDist or d < bestDist then
                bestDist = d
                bestIndex = i
            end
        end
    end
    return bestIndex or 1
end

local function openMenu()
    if not isCorrectJob() then
        if lib and lib.notify then
            lib.notify({ title = (Config.Texts and Config.Texts.wrongJob) or 'Trabajo incorrecto', type = 'error', duration = 2500 })
        end
        return
    end
    if not isOnDuty() then
        if lib and lib.notify then
            lib.notify({ title = (Config.Texts and Config.Texts.needDuty) or 'Debes estar de servicio', type = 'error', duration = 2500 })
        end
        return
    end

    local idx = nearestIndex()
    local tavern = Config.Taverns[idx]
    local title = (tavern and tavern.name) and ( tavern.name) or 'Taberna'
    local contextData = {
        id = 'raid_tabern_menu',
        title = title,
        options = {
            {
                title = (Config.Texts and Config.Texts.openOption) or 'Anunciar apertura',
                icon = 'fa-solid fa-door-open',
                onSelect = function()
                    TriggerServerEvent('raid_tabernscript:server:announceStatus', true)
                end,
            },
            {
                title = (Config.Texts and Config.Texts.closeOption) or 'Anunciar cierre',
                icon = 'fa-solid fa-door-closed',
                onSelect = function()
                    TriggerServerEvent('raid_tabernscript:server:announceStatus', false)
                end,
            },
        },
    }

    if lib and lib.registerContext then
        lib.registerContext(contextData)
        lib.showContext('raid_tabern_menu')
    elseif exports and exports['ox_lib'] and exports['ox_lib'].registerContext then
        exports['ox_lib']:registerContext(contextData)
        exports['ox_lib']:showContext('raid_tabern_menu')
    else
        print('[raid_tabernscript] ox_lib no disponible para mostrar el menu')
    end
end

RegisterCommand('tavern_menu', function()
    openMenu()
end, false)

RegisterCommand('+tavern_menu', function()
    openMenu()
end, false)

RegisterCommand('-tavern_menu', function() end, false)

if type(RegisterKeyMapping) == 'function' then
    RegisterKeyMapping('+tavern_menu', 'Taberna: Menu', 'keyboard', 'F5')
end

RegisterNetEvent('raid_tabernscript:client:updateState', function(index, isOpen)
    openState[index] = not not isOpen
    local t = Config.Taverns[index]
    if not t or not t.blip then return end

    local label = t.name or (Config.Blip and Config.Blip.label) or 'Taberna'
    local current = blips[index]
    if current and type(RemoveBlip) == 'function' then
        RemoveBlip(current)
        blips[index] = nil
    end

    blips[index] = createTavernBlip(t.blip, label, openState[index])
end)
