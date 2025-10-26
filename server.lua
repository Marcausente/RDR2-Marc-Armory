local RSGCore = exports['rsg-core']:GetCoreObject()

local jobName = Config.JobName or 'vlarmory'
local armoryState = {}

local function initArmoryState()
    armoryState = {}
    for i, t in pairs(Config.Armories or {}) do
        if t.enabled then armoryState[i] = false end
    end
end

local function getNearestIndex(coords)
    local bestIndex, bestDist
    if not coords then return 1 end
    for i, t in pairs(Config.Armories or {}) do
        if t.enabled and t.servicePoint then
            local p = t.servicePoint
            local dx, dy, dz = (coords.x - p.x), (coords.y - p.y), (coords.z - p.z)
            local dist = (dx * dx) + (dy * dy) + (dz * dz)
            if not bestDist or dist < bestDist then
                bestDist = dist
                bestIndex = i
            end
        end
    end
    return bestIndex or 1
end

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    initArmoryState()
    print(('[%s] Recurso iniciado correctamente'):format(GetCurrentResourceName()))
end)

initArmoryState()

RegisterNetEvent('marc_armory:server:toggleDuty', function()
    local src = source
    local Player = RSGCore.Functions.GetPlayer(src)
    if not Player then return end
    if not Player.PlayerData.job or Player.PlayerData.job.name ~= jobName then
        TriggerClientEvent('ox_lib:notify', src, {
            title = (Config.Texts and Config.Texts.wrongJob) or 'Trabajo incorrecto',
            type = 'error',
            duration = 3000,
        })
        return
    end

    if Player.PlayerData.job.onduty then
        Player.Functions.SetJobDuty(false)
        TriggerClientEvent('ox_lib:notify', src, {
            title = (Config.Texts and Config.Texts.offDuty) or 'Fuera de servicio',
            type = 'info',
            duration = 3000,
        })
    else
        Player.Functions.SetJobDuty(true)
        TriggerClientEvent('ox_lib:notify', src, {
            title = (Config.Texts and Config.Texts.onDuty) or 'En servicio',
            type = 'success',
            duration = 3000,
        })
    end

    TriggerEvent('RSGCore:Server:SetDuty', src, Player.PlayerData.job.onduty)
    TriggerClientEvent('RSGCore:Client:SetDuty', src, Player.PlayerData.job.onduty)
end)

RegisterNetEvent('marc_armory:server:announceStatus', function(isOpen)
    local src = source
    local Player = RSGCore.Functions.GetPlayer(src)
    if not Player then return end
    if not Player.PlayerData.job or Player.PlayerData.job.name ~= jobName then return end
    if not Player.PlayerData.job.onduty then
        TriggerClientEvent('ox_lib:notify', src, {
            title = (Config.Texts and Config.Texts.needDuty) or 'Debes estar de servicio',
            type = 'error',
            duration = 2500,
        })
        return
    end

    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)
    local idx = getNearestIndex(coords)
    armoryState[idx] = not not isOpen

    local armory = Config.Armories[idx]
    local armoryName = (armory and armory.name) or 'Armería'
    local pattern = isOpen and ((Config.Texts and Config.Texts.openedPattern) or '%s ha abierto')
        or ((Config.Texts and Config.Texts.closedPattern) or '%s ha cerrado')
    local msg = string.format(pattern, armoryName)
    local typ = isOpen and ((Config.Texts and Config.Texts.openedType) or 'success')
        or ((Config.Texts and Config.Texts.closedType) or 'inform')
    local dur = (Config.Texts and Config.Texts.broadcastDuration) or 3000

    TriggerClientEvent('ox_lib:notify', -1, {
        title = msg,
        type = typ,
        duration = dur,
    })

    TriggerClientEvent('marc_armory:client:updateState', -1, idx, armoryState[idx])
end)

RSGCore.Functions.CreateCallback('marc_armory:getStates', function(_, cb)
    cb(armoryState)
end)

-- Evento para abrir almacenes
RegisterNetEvent('marc_armory:server:openStorage', function(stashName)
    local src = source
    local Player = RSGCore.Functions.GetPlayer(src)
    if not Player then return end
    if not Player.PlayerData.job or Player.PlayerData.job.name ~= jobName then return end
    if not Player.PlayerData.job.onduty then
        TriggerClientEvent('ox_lib:notify', src, {
            title = (Config.Texts and Config.Texts.needDuty) or 'Debes estar de servicio',
            type = 'error',
            duration = 2500,
        })
        return
    end

    -- Buscar la configuración del almacén
    local storageData = nil
    for _, storage in pairs(Config.Storage or {}) do
        if storage.stashName == stashName then
            storageData = storage
            break
        end
    end

    if not storageData then
        print(('[marc_armory] Almacén no encontrado: %s'):format(stashName))
        return
    end

    -- Abrir el almacén usando rsg-inventory
    exports['rsg-inventory']:OpenInventory(src, stashName, {
        maxweight = storageData.maxWeight,
        slots = storageData.slots,
        label = storageData.name,
        coords = storageData.coords
    })
end)
