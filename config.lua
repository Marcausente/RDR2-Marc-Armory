Config = Config or {}

-- Nombre del job de la taberna
Config.JobName = 'bwtabern'

-- Lista de tabernas configurables
Config.Taverns = {
    {
        name = 'Blackwater Saloon',
        enabled = true,
        blip = vector3(-819.88, -1320.92, 43.68),
        servicePoint = vector3(-819.88, -1320.92, 43.68),
        radius = 2.0,
    },
}

-- Datos del blip
Config.Blip = {
    label = 'Taberna',
    sprite = 'blip_saloon',
    scale = 1.0,
    openColor = 6,   -- verde
    closedColor = 31,  -- rojo
    openModifier = 'BLIP_MODIFIER_MP_COLOR_8',
    closedModifier = 'BLIP_MODIFIER_MP_COLOR_27',
}

-- Textos utilizados en la UI/notificaciones
Config.Texts = {
    prompt = 'E - Entrar/Salir de servicio',
    onDuty = 'Has entrado de servicio',
    offDuty = 'Has salido de servicio',
    wrongJob = 'No perteneces a esta taberna',
    needDuty = 'Debes estar de servicio para usar esto',
    openOption = 'Anunciar apertura',
    closeOption = 'Anunciar cierre',
    openedPattern = '%s ha abierto',
    closedPattern = '%s ha cerrado',
    broadcastDuration = 3000,
    openedType = 'success',
    closedType = 'inform',
}
