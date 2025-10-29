local RSGCore = exports['rsg-core']:GetCoreObject()

local JOB_NAME = Config.JobName or 'vlarmory'
local blips = {}
local targetZones = {}
local openState = {}

local function isCorrectJob()
    local data = RSGCore.Functions.GetPlayerData()
    return data and data.job and data.job.name == JOB_NAME
end

local function isAnyArmoryJob()
    local data = RSGCore.Functions.GetPlayerData()
    if not data or not data.job then return false end
    
    for _, armory in pairs(Config.Armories or {}) do
        if data.job.name == armory.jobName then
            return true
        end
    end
    return false
end

local function isCorrectJobForArmory(armoryIndex)
    local data = RSGCore.Functions.GetPlayerData()
    if not data or not data.job then return false end
    
    local armory = Config.Armories[armoryIndex]
    if not armory then return false end
    
    return data.job.name == armory.jobName
end

local function isOnDuty()
    local data = RSGCore.Functions.GetPlayerData()
    if not data or not data.job then return false end
    
    -- Verificar si tiene algún job de armería y está de servicio
    for _, armory in pairs(Config.Armories or {}) do
        if data.job.name == armory.jobName and data.job.onduty then
            return true
        end
    end
    return false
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

local function createArmoryBlip(coords, label, isOpen)
    local x, y, z = coords.x, coords.y, coords.z
    local blip

    if type(BlipAddForCoords) == 'function' then
        blip = BlipAddForCoords(joaat('BLIP_STYLE_CREATOR_DEFAULT'), x, y, z)
        local sprite = (Config.Blip and Config.Blip.sprite) or 'blip_shop_gunsmith'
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
        Citizen.InvokeNative(0x74F74D3207ED525C, blip, joaat('blip_shop_gunsmith'))
        Citizen.InvokeNative(0x662D364ABF16DE2F, blip, 1.0)
    end

    return blip
end

-- Función para buscar el blip existente de la armería de Valentine
local function findExistingGunsmithBlip(coords, radius)
    local allBlips = GetBlipCoords()
    -- Nota: Esta función necesita natives específicos de RedM para buscar blips
    -- Por ahora, retornamos nil para usar el sistema sin modificar blips existentes
    return nil
end

CreateThread(function()
    Wait(500)
    RSGCore.Functions.TriggerCallback('marc_armory:getStates', function(states)
        for i, _ in pairs(Config.Armories or {}) do
            openState[i] = states and states[i] or false
        end
        -- Solo crear blips si están configurados (no nil)
        for i, t in pairs(Config.Armories or {}) do
            if t.enabled and t.blip then
                local label = t.name or (Config.Blip and Config.Blip.label) or 'Armería'
                blips[i] = createArmoryBlip(t.blip, label, openState[i])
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
                name = ('marc_armory:toggle:%s'):format(index),
                icon = 'fa-solid fa-briefcase',
                label = label,
                distance = (t.radius or 2.0) + 0.5,
                onSelect = function()
                    TriggerServerEvent('marc_armory:server:toggleDuty')
                end,
                canInteract = function()
                    return isCorrectJobForArmory(index)
                end,
            },
        },
    })
    targetZones[#targetZones + 1] = id
end

CreateThread(function()
    Wait(500)
    for i, t in pairs(Config.Armories or {}) do
        if t.enabled and t.servicePoint then
            addTargetZone(i, t)
        end
    end
end)

-- Crear zonas de almacenamiento
local function addStorageZone(index, storage)
    local label = (Config.Texts and Config.Texts.storage) or 'Abrir almacén'
    local id = exports.ox_target:addSphereZone({
        coords = vec3(storage.coords.x, storage.coords.y, storage.coords.z),
        radius = storage.radius or 1.5,
        debug = false,
        options = {
            {
                name = ('marc_armory:storage:%s'):format(index),
                icon = 'fa-solid fa-box',
                label = label .. ' - ' .. storage.name,
                distance = (storage.radius or 1.5) + 0.5,
                onSelect = function()
                    TriggerServerEvent('marc_armory:server:openStorage', storage.stashName)
                end,
                canInteract = function()
                    return isAnyArmoryJob() and isOnDuty()
                end,
            },
        },
    })
    targetZones[#targetZones + 1] = id
end

CreateThread(function()
    Wait(500)
    for i, storage in pairs(Config.Storage or {}) do
        addStorageZone(i, storage)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    
    -- Limpiar zonas de interacción
    for _, id in ipairs(targetZones) do
        pcall(function()
            exports.ox_target:removeZone(id)
        end)
    end
    targetZones = {}
    
    -- Limpiar todos los blips creados por este recurso
    for _, blip in pairs(blips) do
        if blip and DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    blips = {}
end)

local function nearestIndex()
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local bestIndex, bestDist
    for i, t in pairs(Config.Armories or {}) do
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
    -- Verificación silenciosa del job (sin notificaciones de error)
    if not isAnyArmoryJob() then
        return false
    end
    
    if not isOnDuty() then
        if lib and lib.notify then
            lib.notify({ title = (Config.Texts and Config.Texts.needDuty) or 'Debes estar de servicio', type = 'error', duration = 2500 })
        end
        return false
    end

    local idx = nearestIndex()
    local armory = Config.Armories[idx]
    
    -- Verificar que el jugador tiene el job correcto para esta armería específica
    if not isCorrectJobForArmory(idx) then
        if lib and lib.notify then
            lib.notify({ 
                title = 'Trabajo Incorrecto', 
                description = 'No perteneces a ' .. (armory and armory.name or 'esta armería'),
                type = 'error', 
                duration = 3000 
            })
        end
        return false
    end
    local title = (armory and armory.name) and ( armory.name) or 'Armería'
    local contextData = {
        id = 'marc_armory_menu',
        title = title,
        options = {
            {
                title = (Config.Texts and Config.Texts.openOption) or 'Abrir armería',
                icon = 'fa-solid fa-door-open',
                onSelect = function()
                    TriggerServerEvent('marc_armory:server:announceStatus', true)
                end,
            },
            {
                title = (Config.Texts and Config.Texts.closeOption) or 'Cerrar armería',
                icon = 'fa-solid fa-door-closed',
                onSelect = function()
                    TriggerServerEvent('marc_armory:server:announceStatus', false)
                end,
            },
        },
    }

    if lib and lib.registerContext then
        lib.registerContext(contextData)
        lib.showContext('marc_armory_menu')
    elseif exports and exports['ox_lib'] and exports['ox_lib'].registerContext then
        exports['ox_lib']:registerContext(contextData)
        exports['ox_lib']:showContext('marc_armory_menu')
    else
        print('[marc_armory] ox_lib no disponible para mostrar el menu')
    end
    return true
end

-- Comando para abrir el menú de armería
RegisterCommand('armory_menu', function()
    openMenu()
end, false)

-- Comando unificado de F5 que detecta el job
RegisterCommand('job_menu_toggle', function()
    local playerData = RSGCore.Functions.GetPlayerData()
    if playerData and playerData.job then
        local jobName = playerData.job.name
        
        -- Verificar si es un job de armería
        local isArmoryJob = false
        for _, armory in pairs(Config.Armories or {}) do
            if jobName == armory.jobName then
                isArmoryJob = true
                break
            end
        end
        
        -- Ejecutar el menú correspondiente según el job
        if isArmoryJob then
            openMenu()
        elseif jobName == 'bwtabern' then
            ExecuteCommand('tavern_menu')
        elseif jobName == 'vlstore' or jobName == 'rhstore' then
            ExecuteCommand('generalstore_menu')
        end
        -- Puedes añadir más jobs aquí en el futuro
    end
end, false)

-- Map to keyboard L key (hash oficial de RSG-Core)
if type(RegisterKeyMapping) == 'function' then
    RegisterKeyMapping('job_menu_toggle', 'Menú de Trabajo (L)', 'keyboard', 'L')
else
    CreateThread(function()
        local L_KEY = 0x80F28E95 -- L (hash oficial de RSG-Core)
        while true do
            Wait(0)
            if IsControlJustReleased(0, L_KEY) then
                ExecuteCommand('job_menu_toggle')
            end
        end
    end)
end

RegisterNetEvent('marc_armory:client:updateState', function(index, isOpen)
    openState[index] = not not isOpen
    local t = Config.Armories[index]
    
    -- Solo actualizar blip si existe uno configurado
    if not t or not t.blip then 
        -- Si no hay blip configurado, solo actualizamos el estado interno
        return 
    end

    local label = t.name or (Config.Blip and Config.Blip.label) or 'Armería'
    local current = blips[index]
    if current and type(RemoveBlip) == 'function' then
        RemoveBlip(current)
        blips[index] = nil
    end

    blips[index] = createArmoryBlip(t.blip, label, openState[index])
end)

------------------------------------------
-- Reparar arma con Kit de Armero
------------------------------------------
RegisterNetEvent('marc_armory:client:repairweapon', function()
    local ped = PlayerPedId()
    local heldWeapon = Citizen.InvokeNative(0x8425C5F057012DAB, ped) -- GetPedCurrentHeldWeapon
    
    -- Verificar que hay un arma equipada
    if not heldWeapon or heldWeapon == -1569615261 then
        if lib and lib.notify then
            lib.notify({ 
                title = 'Sin Arma Equipada', 
                description = 'Debes tener un arma equipada para repararla',
                type = 'error', 
                duration = 3500 
            })
        end
        return
    end
    
    -- Verificar que el jugador tiene el kit
    local hasItem = RSGCore.Functions.HasItem('armory_repair_kit', 1)
    if not hasItem then
        if lib and lib.notify then
            lib.notify({ 
                title = 'Sin Kit', 
                description = 'No tienes un Kit de Reparacion de Armero',
                type = 'error', 
                duration = 3500 
            })
        end
        return
    end
    
    -- Bloquear inventario y comenzar animación
    LocalPlayer.state:set("inv_busy", true, true)
    
    -- Iniciar animación de reparación (se repetirá 6 veces)
    local function playRepairAnimation()
        TaskEmote(ped, 0, 2, joaat('KIT_EMOTE_ACTION_LETS_CRAFT_1'), true, true, true, true, true)
    end
    
    -- Reproducir animación 6 veces durante 30 segundos
    playRepairAnimation() -- Primera vez inmediatamente
    
    SetTimeout(5000, function() -- Segunda vez a los 5 segundos
        if LocalPlayer.state.inv_busy then
            playRepairAnimation()
        end
    end)
    
    SetTimeout(10000, function() -- Tercera vez a los 10 segundos
        if LocalPlayer.state.inv_busy then
            playRepairAnimation()
        end
    end)
    
    SetTimeout(15000, function() -- Cuarta vez a los 15 segundos
        if LocalPlayer.state.inv_busy then
            playRepairAnimation()
        end
    end)
    
    SetTimeout(20000, function() -- Quinta vez a los 20 segundos
        if LocalPlayer.state.inv_busy then
            playRepairAnimation()
        end
    end)
    
    SetTimeout(25000, function() -- Sexta vez a los 25 segundos
        if LocalPlayer.state.inv_busy then
            playRepairAnimation()
        end
    end)
    
    -- Barra de progreso de reparación
    if lib and lib.progressBar then
        lib.progressBar({
            duration = 30000, -- 30 segundos
            position = 'bottom',
            useWhileDead = false,
            canCancel = false,
            disable = {
                move = true,
                mouse = true,
            },
            label = 'Reparando arma profesionalmente...',
        })
    else
        Wait(30000) -- fallback
    end
    
    -- Limpiar animación
    ClearPedTasks(ped)
    
    -- Remover el item del inventario y enviar al servidor para reparar
    TriggerServerEvent('rsg-weapons:server:removeitem', 'armory_repair_kit', 1)
    TriggerServerEvent('marc_armory:server:repairFromInventory', heldWeapon)
    
    -- Desbloquear inventario
    LocalPlayer.state:set("inv_busy", false, true)
end)

------------------------------------------
-- Limpiar arma con trapo
------------------------------------------
RegisterNetEvent('marc_armory:client:cleanweapon', function()
    local ped = PlayerPedId()
    local heldWeapon = Citizen.InvokeNative(0x8425C5F057012DAB, ped) -- GetPedCurrentHeldWeapon
    
    -- Verificar que hay un arma equipada
    if not heldWeapon or heldWeapon == -1569615261 then
        if lib and lib.notify then
            lib.notify({ 
                title = 'Sin Arma Equipada', 
                description = 'Debes tener un arma equipada para limpiarla',
                type = 'error', 
                duration = 3500 
            })
        end
        return
    end
    
    -- Verificar que el jugador tiene el trapo
    local hasItem = RSGCore.Functions.HasItem('weapon_cleaning_rag', 1)
    if not hasItem then
        if lib and lib.notify then
            lib.notify({ 
                title = 'Sin Trapo', 
                description = 'No tienes un Trapo para Armas',
                type = 'error', 
                duration = 3500 
            })
        end
        return
    end
    
    -- Bloquear inventario y comenzar animación
    LocalPlayer.state:set("inv_busy", true, true)
    
    -- Iniciar animación de limpieza de armas (se repetirá 3 veces)
    local function playCleaningAnimation()
        TaskEmote(ped, 0, 2, joaat('KIT_EMOTE_ACTION_LETS_CRAFT_1'), true, true, true, true, true)
    end
    
    -- Reproducir animación 3 veces durante 15 segundos
    playCleaningAnimation() -- Primera vez inmediatamente
    
    SetTimeout(5000, function() -- Segunda vez a los 5 segundos
        if LocalPlayer.state.inv_busy then
            playCleaningAnimation()
        end
    end)
    
    SetTimeout(10000, function() -- Tercera vez a los 10 segundos
        if LocalPlayer.state.inv_busy then
            playCleaningAnimation()
        end
    end)
    
    -- Barra de progreso de limpieza
    if lib and lib.progressBar then
        lib.progressBar({
            duration = 15000, -- 15 segundos
            position = 'bottom',
            useWhileDead = false,
            canCancel = false,
            disable = {
                move = true,
                mouse = true,
            },
            label = 'Limpiando arma profesionalmente con trapo...',
        })
    else
        Wait(15000) -- fallback
    end
    
    -- Limpiar animación
    ClearPedTasks(ped)
    
    -- Remover el item del inventario y limpiar el arma
    TriggerServerEvent('rsg-weapons:server:removeitem', 'weapon_cleaning_rag', 1)
    
    -- Limpiar el arma usando el nativo CLEAN_WEAPON de Red Dead
    local weaponHash = heldWeapon
    if weaponHash and weaponHash ~= -1569615261 then
        -- Usar el nativo CLEAN_WEAPON (0x74C180030FDE4B69)
        -- Parámetros: ped, weaponHash, p2, p3
        Citizen.InvokeNative(0x74C180030FDE4B69, ped, weaponHash, 0, 0)
        
        -- Usar el sistema de rsg-weapons para limpiar en el inventario
        TriggerServerEvent('marc_armory:server:cleanFromInventory', weaponHash)
        
        if lib and lib.notify then
            lib.notify({
                title = 'Limpieza Exitosa',
                description = 'El arma ha sido limpiada completamente usando técnicas profesionales',
                type = 'success',
                duration = 3000,
            })
        end
    end
    
    -- Desbloquear inventario
    LocalPlayer.state:set("inv_busy", false, true)
end)

------------------------------------------
-- BOSSMENU - Sistema de gestión de armería
------------------------------------------

-- Verificar si es encargado (rango 2) de un job específico
local function isArmoryBoss(jobName)
    local data = RSGCore.Functions.GetPlayerData()
    if not data or not data.job then return false end
    
    if not jobName then
        jobName = Config.JobName or 'vlarmory'
    end
    
    return data.job.name == jobName and data.job.grade.level == 2 and data.job.isboss
end

-- Formatear números con comas
local function comma_value(amount)
    local formatted = tostring(amount)
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
        if (k == 0) then
            break
        end
    end
    return formatted
end

-- Coordenadas de bossmenu para cada armería
local bossMenuZones = {
    ['vlarmory'] = vector3(-280.24, 779.75, 119.87),
    ['rharmory'] = vector3(1323.39, -1322.61, 78.14),
}

-- Crear zonas de interacción para el bossmenu de cada armería
CreateThread(function()
    Wait(500)
    
    for i, armory in pairs(Config.Armories or {}) do
        if armory.enabled and armory.jobName and bossMenuZones[armory.jobName] then
            local bossCoords = bossMenuZones[armory.jobName]
            local jobName = armory.jobName
            
            exports.ox_target:addSphereZone({
                coords = vec3(bossCoords.x, bossCoords.y, bossCoords.z),
                radius = 2.0,
                debug = false,
                options = {
                    {
                        name = 'marc_armory:bossmenu:' .. jobName,
                        icon = 'fa-solid fa-briefcase',
                        label = 'Abrir Menú de Encargado',
                        distance = 2.5,
                        onSelect = function()
                            if isArmoryBoss(jobName) then
                                TriggerEvent('marc_armory:client:OpenBossMenu', jobName)
                            else
                                if lib and lib.notify then
                                    lib.notify({
                                        title = 'Acceso Denegado',
                                        description = 'Solo los encargados pueden acceder a este menú',
                                        type = 'error',
                                        duration = 3000,
                                    })
                                end
                            end
                        end,
                        canInteract = function()
                            return isArmoryBoss(jobName)
                        end,
                    },
                },
            })
        end
    end
end)

-- Menú principal del bossmenu
RegisterNetEvent('marc_armory:client:OpenBossMenu', function(jobName)
    -- Si no se pasa jobName, intentar obtenerlo del job actual del jugador
    if not jobName then
        local data = RSGCore.Functions.GetPlayerData()
        if data and data.job then
            jobName = data.job.name
        else
            jobName = Config.JobName or 'vlarmory'
        end
    end
    
    if not isArmoryBoss(jobName) then
        if lib and lib.notify then
            lib.notify({
                title = 'Acceso Denegado',
                description = 'Solo los encargados pueden acceder a este menú',
                type = 'error',
                duration = 3000,
            })
        end
        return
    end
    
    RSGCore.Functions.TriggerCallback('marc_armory:server:GetAccount', function(businessMoney)
        lib.registerContext({
            id = 'armory_boss_mainmenu_' .. jobName,
            title = 'Menú de Encargado',
            options = {
                {
                    title = 'Dinero del Negocio',
                    description = 'Dinero disponible: $' .. comma_value(businessMoney),
                    icon = 'fa-solid fa-sack-dollar',
                    disabled = true,
                },
                {
                    title = 'Sacar Dinero',
                    description = 'Retirar dinero de la caja del negocio',
                    icon = 'fa-solid fa-money-bill-transfer',
                    event = 'marc_armory:client:WithdrawMoney',
                    args = { money = businessMoney, jobName = jobName },
                    arrow = true,
                },
                {
                    title = 'Lista de Empleados',
                    description = 'Ver y gestionar empleados',
                    icon = 'fa-solid fa-list',
                    event = 'marc_armory:client:EmployeeList',
                    args = jobName,
                    arrow = true,
                },
                {
                    title = 'Contratar Empleado',
                    description = 'Contratar un jugador cercano',
                    icon = 'fa-solid fa-user-plus',
                    event = 'marc_armory:client:HireMenu',
                    args = jobName,
                    arrow = true,
                },
            }
        })
        lib.showContext('armory_boss_mainmenu_' .. jobName)
    end, jobName)
end)

-- Sacar dinero
RegisterNetEvent('marc_armory:client:WithdrawMoney', function(data)
    local money = type(data) == 'table' and data.money or data
    local jobName = type(data) == 'table' and data.jobName or nil
    
    if not jobName then
        local playerData = RSGCore.Functions.GetPlayerData()
        if playerData and playerData.job then
            jobName = playerData.job.name
        else
            jobName = Config.JobName or 'vlarmory'
        end
    end
    
    local input = lib.inputDialog('Sacar Dinero - Disponible: $' .. comma_value(money), {
        {
            label = 'Cantidad',
            type = 'number',
            required = true,
            icon = 'fa-solid fa-dollar-sign',
            min = 1,
            max = money
        },
    })
    
    if not input then return end
    
    local amount = tonumber(input[1])
    if amount and amount > 0 and amount <= money then
        TriggerServerEvent('marc_armory:server:withdrawMoney', amount, jobName)
    else
        if lib and lib.notify then
            lib.notify({
                title = 'Error',
                description = 'Cantidad inválida',
                type = 'error',
                duration = 3000,
            })
        end
    end
end)

-- Lista de empleados
RegisterNetEvent('marc_armory:client:EmployeeList', function(jobName)
    if not jobName then
        local playerData = RSGCore.Functions.GetPlayerData()
        if playerData and playerData.job then
            jobName = playerData.job.name
        else
            jobName = Config.JobName or 'vlarmory'
        end
    end
    
    -- Crear menú inmediatamente con el propio jugador para evitar cierre
    local baseOptions = {}
    local playerData = RSGCore.Functions.GetPlayerData()
    if playerData and playerData.job and playerData.job.name == jobName then
        local gradeName = (playerData.job.grade and playerData.job.grade.name) or 'Sin rango'
        local gradeLevel = (playerData.job.grade and playerData.job.grade.level) or 0
        local selfEntry = {
            empSource = playerData.citizenid,
            grade = { name = gradeName, level = gradeLevel },
            isboss = playerData.job.isboss,
            name = (playerData.job.onduty and '🟢 ' or '❌ ') .. playerData.charinfo.firstname .. ' ' .. playerData.charinfo.lastname
        }
        baseOptions[#baseOptions + 1] = {
            title = selfEntry.name,
            description = selfEntry.grade.name .. ' (Rango: ' .. selfEntry.grade.level .. ')',
            icon = 'fa-solid fa-circle-user',
            onSelect = function()
                TriggerEvent('marc_armory:client:ManageEmployee', { player = selfEntry, work = { name = jobName } })
            end,
            arrow = true,
        }
    end
    if #baseOptions == 0 then
        baseOptions[#baseOptions + 1] = { title = 'Cargando empleados...', disabled = true }
    end

        lib.registerContext({
            id = 'armory_employeelist_menu_' .. jobName,
            title = 'Lista de Empleados',
            menu = 'armory_boss_mainmenu_' .. jobName,
            position = 'top-right',
            options = baseOptions
        })
    lib.showContext('armory_employeelist_menu_' .. jobName)

    -- Cargar desde servidor y refrescar menú al llegar los datos
    RSGCore.Functions.TriggerCallback('marc_armory:server:GetEmployees', function(result)
        local options = {}
        if type(result) ~= 'table' then result = {} end
        local already = {}
        -- evitar duplicar self
        if playerData then already[playerData.citizenid] = true end
        for _, v in pairs(result) do
            local gradeName = (v.grade and v.grade.name) or 'Sin rango'
            local gradeLevel = (v.grade and v.grade.level) or 0
            already[v.empSource] = true
            options[#options + 1] = {
                title = v.name,
                description = gradeName .. ' (Rango: ' .. gradeLevel .. ')',
                icon = 'fa-solid fa-circle-user',
                onSelect = function()
                    TriggerEvent('marc_armory:client:ManageEmployee', { player = v, work = { name = jobName } })
                end,
                arrow = true,
            }
        end

        -- reañadir self si por alguna razón no está
        if playerData and not already[playerData.citizenid] and playerData.job and playerData.job.name == jobName then
            local gradeName = (playerData.job.grade and playerData.job.grade.name) or 'Sin rango'
            local gradeLevel = (playerData.job.grade and playerData.job.grade.level) or 0
            local selfEntry = {
                empSource = playerData.citizenid,
                grade = { name = gradeName, level = gradeLevel },
                isboss = playerData.job.isboss,
                name = (playerData.job.onduty and '🟢 ' or '❌ ') .. playerData.charinfo.firstname .. ' ' .. playerData.charinfo.lastname
            }
            options[#options + 1] = {
                title = selfEntry.name,
                description = selfEntry.grade.name .. ' (Rango: ' .. selfEntry.grade.level .. ')',
                icon = 'fa-solid fa-circle-user',
                onSelect = function()
                    TriggerEvent('marc_armory:client:ManageEmployee', { player = selfEntry, work = { name = jobName } })
                end,
                arrow = true,
            }
        end

        if #options == 0 then
            options[#options + 1] = { title = 'Sin empleados', description = 'No hay empleados registrados', disabled = true }
        end

        lib.registerContext({
            id = 'armory_employeelist_menu_' .. jobName,
            title = 'Lista de Empleados',
            menu = 'armory_boss_mainmenu_' .. jobName,
            position = 'top-right',
            options = options
        })
        lib.showContext('armory_employeelist_menu_' .. jobName)
    end, jobName)
end)

-- Gestionar empleado
RegisterNetEvent('marc_armory:client:ManageEmployee', function(data)
    print('[DEBUG] ManageEmployee called with data:', json.encode(data or {}))
    
    local jobName = (data and data.work and data.work.name) or Config.JobName or 'vlarmory'
    print('[DEBUG] Using jobName:', jobName)
    
    -- Verificar si el job existe en RSGCore.Shared.Jobs
    local jobGrades = nil
    if RSGCore.Shared.Jobs[jobName] and RSGCore.Shared.Jobs[jobName].grades then
        jobGrades = RSGCore.Shared.Jobs[jobName].grades
        print('[DEBUG] Using grades from RSGCore.Shared.Jobs for job:', jobName)
    else
        print('[WARNING] Job not found in RSGCore.Shared.Jobs:', jobName)
        print('[DEBUG] Available jobs:', json.encode(RSGCore.Shared.Jobs or {}))
        
        -- Fallback: usar grades por defecto para armerías
        jobGrades = {
            ['0'] = { name = 'Aprendiz', payment = 5 },
            ['1'] = { name = 'Armero', payment = 10 },
            ['2'] = { name = 'Encargado', isboss = true, payment = 20 },
        }
        print('[DEBUG] Using fallback grades for job:', jobName)
    end
    
    if not jobGrades then
        print('[ERROR] No job grades available for job:', jobName)
        return
    end
    
    local options = {}
    
    -- Crear una tabla temporal para ordenar los grades
    local sortedGrades = {}
    for k, v in pairs(jobGrades) do
        table.insert(sortedGrades, { key = k, value = v, level = tonumber(k) })
    end
    
    -- Ordenar por nivel de rango (mayor a menor)
    table.sort(sortedGrades, function(a, b)
        return a.level > b.level
    end)
    
    -- Crear las opciones en orden
    for _, grade in ipairs(sortedGrades) do
        options[#options + 1] = {
            title = 'Cambiar a ' .. grade.value.name,
            description = 'Rango: ' .. grade.key,
            icon = 'fa-solid fa-file-pen',
            serverEvent = 'marc_armory:server:GradeUpdate',
            args = { cid = data.player.empSource, grade = grade.level, gradename = grade.value.name, jobName = jobName }
        }
    end
    
    options[#options + 1] = {
        title = 'Despedir Empleado',
        icon = 'fa-solid fa-user-large-slash',
        serverEvent = 'marc_armory:server:FireEmployee',
        args = { cid = data.player.empSource, jobName = jobName },
        iconColor = 'red'
    }
    
    print('[DEBUG] Created', #options, 'options for employee management')
    
    lib.registerContext({
        id = 'armory_manageemployee_menu_' .. jobName,
        title = 'Gestionar Empleado',
        menu = 'armory_employeelist_menu_' .. jobName,
        onBack = function() end,
        position = 'top-right',
        options = options
    })
    lib.showContext('armory_manageemployee_menu_' .. jobName)
end)

-- Menú de contratación
RegisterNetEvent('marc_armory:client:HireMenu', function(jobName)
    if not jobName then
        local playerData = RSGCore.Functions.GetPlayerData()
        if playerData and playerData.job then
            jobName = playerData.job.name
        else
            jobName = Config.JobName or 'vlarmory'
        end
    end
    
    RSGCore.Functions.TriggerCallback('marc_armory:getplayers', function(players)
        local options = {}
        for _, v in pairs(players) do
            if v and v.sourceplayer ~= GetPlayerServerId(PlayerId()) then
                options[#options + 1] = {
                    title = v.name,
                    description = 'ID: ' .. v.sourceplayer .. ' - CitizenID: ' .. v.citizenid,
                    icon = 'fa-solid fa-user-check',
                    serverEvent = 'marc_armory:server:HireEmployee',
                    args = { player = v.sourceplayer, jobName = jobName },
                    arrow = true
                }
            end
        end
        
        if #options == 0 then
            options[#options + 1] = {
                title = 'Sin jugadores cercanos',
                description = 'No hay jugadores cerca para contratar (máx. 10 metros)',
                disabled = true,
            }
        end
        
        lib.registerContext({
            id = 'armory_hireemployees_menu_' .. jobName,
            title = 'Contratar Empleado',
            menu = 'armory_boss_mainmenu_' .. jobName,
            onBack = function() end,
            position = 'top-right',
            options = options
        })
        lib.showContext('armory_hireemployees_menu_' .. jobName)
    end)
end)