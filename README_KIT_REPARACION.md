# Kit de Reparacion de Armero

## Descripción
Item profesional de reparación de armas que **SOLO** puede ser usado por jugadores con el trabajo de armero (`vlarmory`).

## Características

### 🔧 Funcionalidad
- Restaura la durabilidad de las armas al 100%
- Tiempo de reparación: 30 segundos
- Requiere tener el arma equipada para repararla
- **Animación**: El armero se agacha e inspecciona/trabaja en el arma durante la reparación

### 🛡️ Restricciones
- **Solo para armeros**: Si un jugador sin el trabajo de armero intenta usar el kit, recibirá un mensaje de error y el item NO se consumirá
- El jugador debe tener un arma equipada en las manos
- El kit se consume después de usarlo exitosamente

## Uso

1. El jugador debe tener el trabajo de armero (`vlarmory`)
2. Equipar el arma que desea reparar
3. Usar el item "Kit de Reparacion de Armero" desde el inventario
4. El personaje se agachará automáticamente y comenzará a inspeccionar/reparar el arma
5. Esperar 30 segundos mientras se completa la reparación (con animación)
6. El arma quedará restaurada al 100% de calidad

## Información del Item

```lua
name = 'kit_reparacion_armero'
label = 'Kit de Reparacion de Armero'
weight = 350
type = 'item'
image = 'weapon_repair_kit.png'
useable = true
shouldClose = true
description = 'Kit profesional de reparacion. Solo para armeros'
```

## Mensajes del Sistema

### Éxito
- **Título**: "Reparacion Exitosa"
- **Descripción**: "El arma ha sido reparada completamente"

### Errores
- **Sin trabajo de armero**: "Solo los armeros pueden usar este kit de reparacion profesional"
- **Sin arma equipada**: "Debes tener un arma equipada para repararla"
- **Sin kit en inventario**: "No tienes un Kit de Reparacion de Armero"
- **Arma no encontrada**: "No se encontro el arma equipada en tu inventario"

## Archivos Modificados

1. **rsg-core/shared/items.lua**: Se agregó el item `kit_reparacion_armero`
2. **marc_armory/server.lua**: 
   - Evento `RSGCore.Functions.CreateUseableItem` para verificar el trabajo
   - Evento `marc_armory:server:repairFromInventory` para reparar el arma
3. **marc_armory/client.lua**:
   - Evento `marc_armory:client:repairweapon` para manejar el proceso de reparación en el cliente

## Diferencias con weapon_repair_kit

| Característica | weapon_repair_kit | kit_reparacion_armero |
|---------------|-------------------|----------------------|
| Restricción de trabajo | No | Sí (solo armeros) |
| Tiempo de reparación | 30 segundos | 30 segundos |
| Restauración | 100% | 100% |
| Consumible | Sí | Sí |
| Animación | Básica | Agachado inspeccionando |

## Cómo dar el item en el juego

```lua
-- Comando para dar el item (admin)
/giveitem [player_id] kit_reparacion_armero [cantidad]

-- Desde código servidor
local Player = RSGCore.Functions.GetPlayer(src)
Player.Functions.AddItem('kit_reparacion_armero', 1)
```

## Notas Técnicas

- El sistema busca el arma equipada usando el hash del arma
- La verificación del trabajo se hace en el servidor para evitar exploits
- El inventario se bloquea durante la reparación para evitar duplicaciones
- Compatible con el sistema de degradación de armas de rsg-weapons

