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
    
    -- Crear jobs para cada armería
    for _, armory in pairs(Config.Armories or {}) do
        if armory.enabled and armory.jobName then
            if not RSGCore.Shared.Jobs[armory.jobName] then
                local added, msg = exports['rsg-core']:AddJob(armory.jobName, {
                    name = armory.jobName,
                    label = armory.name,
                    type = 'armory',
                    defaultDuty = false,
                    offDutyPay = false,
                    grades = {
                        ['0'] = { name = 'Aprendiz', payment = 5 },
                        ['1'] = { name = 'Armero', payment = 10 },
                        ['2'] = { name = 'Encargado', isboss = true, payment = 20 },
                    },
                })

                if added then
                    print(('[%s] Job "%s" añadido al core'):format(GetCurrentResourceName(), armory.jobName))
                else
                    print(('[%s] No se pudo añadir job "%s": %s'):format(GetCurrentResourceName(), armory.jobName, msg or 'error'))
                end
            end
        end
    end
    
    initArmoryState()
    print(('[%s] Recurso iniciado correctamente'):format(GetCurrentResourceName()))
end)

initArmoryState()

RegisterNetEvent('marc_armory:server:toggleDuty', function()
    local src = source
    local Player = RSGCore.Functions.GetPlayer(src)
    if not Player then return end
    
    -- Obtener la armería más cercana
    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)
    local nearestIndex = getNearestIndex(coords)
    local nearestArmory = Config.Armories[nearestIndex]
    
    if not nearestArmory then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Error',
            description = 'No se encontró una armería cercana',
            type = 'error',
            duration = 3000,
        })
        return
    end
    
    -- Verificar que el jugador tiene el job correcto para esta armería
    if not Player.PlayerData.job or Player.PlayerData.job.name ~= nearestArmory.jobName then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Trabajo Incorrecto',
            description = 'No perteneces a ' .. nearestArmory.name,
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
    
    -- Obtener la armería más cercana
    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)
    local idx = getNearestIndex(coords)
    local nearestArmory = Config.Armories[idx]
    
    if not nearestArmory then return end
    
    -- Verificar que el jugador tiene el job correcto para esta armería
    if not Player.PlayerData.job or Player.PlayerData.job.name ~= nearestArmory.jobName then return end
    
    if not Player.PlayerData.job.onduty then
        TriggerClientEvent('ox_lib:notify', src, {
            title = (Config.Texts and Config.Texts.needDuty) or 'Debes estar de servicio',
            type = 'error',
            duration = 2500,
        })
        return
    end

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
    
    -- Verificar que el jugador tiene algún job de armería
    local hasArmoryJob = false
    for _, armory in pairs(Config.Armories or {}) do
        if Player.PlayerData.job and Player.PlayerData.job.name == armory.jobName then
            hasArmoryJob = true
            break
        end
    end
    
    if not hasArmoryJob then return end
    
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

------------------------------------------
-- Kit de Reparacion de Armero
------------------------------------------
RSGCore.Functions.CreateUseableItem('armory_repair_kit', function(source, item)
    local src = source
    local Player = RSGCore.Functions.GetPlayer(src)
    
    if not Player then return end
    
    -- Verificar si el jugador tiene algún trabajo de armería
    local hasArmoryJob = false
    for _, armory in pairs(Config.Armories or {}) do
        if Player.PlayerData.job and Player.PlayerData.job.name == armory.jobName then
            hasArmoryJob = true
            break
        end
    end
    
    if not hasArmoryJob then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Acceso Denegado',
            description = 'Solo los armeros pueden usar este kit de reparacion profesional',
            type = 'error',
            duration = 3500,
        })
        return
    end
    
    -- Si tiene el trabajo, permitir la reparación
    TriggerClientEvent('marc_armory:client:repairweapon', src)
end)

------------------------------------------
-- Trapo para Armas
------------------------------------------
RSGCore.Functions.CreateUseableItem('weapon_cleaning_rag', function(source, item)
    local src = source
    local Player = RSGCore.Functions.GetPlayer(src)
    
    if not Player then return end
    
    -- Verificar si el jugador tiene algún trabajo de armería
    local hasArmoryJob = false
    for _, armory in pairs(Config.Armories or {}) do
        if Player.PlayerData.job and Player.PlayerData.job.name == armory.jobName then
            hasArmoryJob = true
            break
        end
    end
    
    if not hasArmoryJob then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Acceso Denegado',
            description = 'Solo los armeros pueden usar este trapo profesional para limpiar armas',
            type = 'error',
            duration = 3500,
        })
        return
    end
    
    -- Si tiene el trabajo, permitir la limpieza
    TriggerClientEvent('marc_armory:client:cleanweapon', src)
end)

------------------------------------------
-- Reparar arma desde inventario (busca por hash del arma equipada)
------------------------------------------
RegisterNetEvent('marc_armory:server:repairFromInventory', function(weaponHash)
    local src = source
    local Player = RSGCore.Functions.GetPlayer(src)
    
    if not Player then return end
    
    -- Buscar el arma en el inventario del jugador que coincida con el hash
    local svslot = nil
    local weaponFound = false
    
    for _, v in pairs(Player.PlayerData.items) do
        if v.type == 'weapon' then
            -- Verificar si el nombre del arma coincide con el hash
            local itemHash = joaat(v.name)
            if itemHash == weaponHash then
                svslot = v.slot
                weaponFound = true
                
                -- Restaurar la calidad del arma al 100%
                Player.PlayerData.items[svslot].info.quality = 100.0
                
                TriggerClientEvent('ox_lib:notify', src, {
                    title = 'Reparacion Exitosa',
                    description = 'El arma ha sido reparada completamente',
                    type = 'success',
                    duration = 3000,
                })
                break
            end
        end
    end
    
    if weaponFound and svslot then
        Player.Functions.SetInventory(Player.PlayerData.items)
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Error',
            description = 'No se encontro el arma equipada en tu inventario',
            type = 'error',
            duration = 3000,
        })
    end
end)

------------------------------------------
-- Limpiar arma desde inventario (busca por hash del arma equipada)
------------------------------------------
RegisterNetEvent('marc_armory:server:cleanFromInventory', function(weaponHash)
    local src = source
    local Player = RSGCore.Functions.GetPlayer(src)
    
    if not Player then return end
    
    -- Buscar el arma en el inventario del jugador que coincida con el hash
    local svslot = nil
    local weaponFound = false
    
    for _, v in pairs(Player.PlayerData.items) do
        if v.type == 'weapon' then
            -- Verificar si el nombre del arma coincide con el hash
            local itemHash = joaat(v.name)
            if itemHash == weaponHash then
                svslot = v.slot
                weaponFound = true
                
                -- Limpiar la suciedad del arma (establecer dirtiness a 0)
                if Player.PlayerData.items[svslot].info.dirtiness then
                    Player.PlayerData.items[svslot].info.dirtiness = 0.0
                end
                
                TriggerClientEvent('ox_lib:notify', src, {
                    title = 'Limpieza Exitosa',
                    description = 'El arma ha sido limpiada completamente',
                    type = 'success',
                    duration = 3000,
                })
                break
            end
        end
    end
    
    if weaponFound and svslot then
        Player.Functions.SetInventory(Player.PlayerData.items)
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Error',
            description = 'No se encontro el arma equipada en tu inventario',
            type = 'error',
            duration = 3000,
        })
    end
end)