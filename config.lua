Config = Config or {}

-- Nombre del job de la armería
Config.JobName = 'vlarmory'

-- Lista de armerías configurables
Config.Armories = {
    {
        name = 'Armería de Marc',
        jobName = 'vlarmory',
        enabled = true,
        blip = vector3(-281.30, 780.80, 121.15),  -- Ajustado posición del blip
        servicePoint = vector3(-282.67, 777.69, 119.50),  -- Punto de servicio en la entrada
        heading = 189.06,
        radius = 2.0,
    },
    {
        name = 'Armeria de Pepe',
        jobName = 'rharmory',
        enabled = true,
        blip = vector3(1322.93, -1321.54, 77.89),  -- Blip en Rhodes
        servicePoint = vector3(1330.0, -1320.50, 77.89),  -- Punto de servicio en Rhodes
        heading = 0.0,
        radius = 2.0,
    },
}

-- Datos del blip
Config.Blip = {
    label = 'Armería',
    sprite = 'blip_shop_gunsmith',
    scale = 1.0,
    openColor = 6,   -- verde
    closedColor = 31,  -- rojo
    openModifier = 'BLIP_MODIFIER_MP_COLOR_8',
    closedModifier = 'BLIP_MODIFIER_MP_COLOR_27',
}

-- Almacenes de la armería
Config.Storage = {
    -- Almacenes de Valentine (Armería de Marc)
    {
        name = 'VL Armeria Herramientas',
        coords = vector3(-280.31, 777.50, 119.50),
        radius = 2.5,
        stashName = 'vl_armory_tools_storage',
        maxWeight = 100000,
        slots = 50,
    },
    {
        name = 'VL Armeria Armas',
        coords = vector3(-278.50, 777.50, 119.50),
        radius = 2.5,
        stashName = 'vl_armory_weapons_storage',
        maxWeight = 150000,
        slots = 50,
    },
    -- Almacenes de Rhodes (Armería de Pepe)
    {
        name = 'Rhodes Almacen Herramientas',
        coords = vector3(1328.80, -1324.80, 77.89),
        radius = 2.5,
        stashName = 'rh_armory_tools_storage',
        maxWeight = 100000,
        slots = 50,
    },
    {
        name = 'Rhodes Almacen Armas',
        coords = vector3(1320.30, -1326.01, 77.88),
        radius = 2.5,
        stashName = 'rh_armory_weapons_storage',
        maxWeight = 150000,
        slots = 50,
    },
}

-- Textos utilizados en la UI/notificaciones
Config.Texts = {
    prompt = 'E - Entrar/Salir de servicio',
    onDuty = 'Has comenzado tu turno en la armería',
    offDuty = 'Has terminado tu turno',
    wrongJob = 'No trabajas en esta armería',
    needDuty = 'Debes estar de servicio para usar esto',
    openOption = 'Abrir armería',
    closeOption = 'Cerrar armería',
    openedPattern = '%s está ahora abierta',
    closedPattern = '%s ha cerrado',
    broadcastDuration = 3000,
    openedType = 'success',
    closedType = 'inform',
    storage = 'E - Abrir almacén',
}
