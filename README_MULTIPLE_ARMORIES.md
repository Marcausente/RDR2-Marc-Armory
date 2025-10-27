# Sistema de Múltiples Armerías - marc_armory

## Descripción
Sistema de armerías múltiples que permite crear diferentes ubicaciones de armerías, cada una con su propio blip, zona de servicio y almacenes.

## Armerías Configuradas

### 🔫 Armería de Marc (Valentine)
- **Ubicación**: `vector3(-281.30, 780.80, 121.15)`
- **Punto de Servicio**: `vector3(-282.67, 777.69, 119.50)`
- **Heading**: 189.06°
- **Estado**: ✅ Habilitada

### 🔫 Armeria de Pepe (Rhodes)
- **Ubicación**: `vector3(1322.93, -1321.54, 77.89)`
- **Punto de Servicio**: `vector3(1322.93, -1321.54, 77.89)`
- **Heading**: 0.0°
- **Estado**: ✅ Habilitada

## Características del Sistema

### 🎯 Sistema de Blips
- **Múltiples blips**: Cada armería tiene su propio blip en el mapa
- **Nombres únicos**: Cada blip muestra el nombre específico de la armería
- **Estados dinámicos**: Los blips cambian de color según el estado (abierto/cerrado)
- **Sprite**: `blip_shop_gunsmith` para todas las armerías

### 🔧 Sistema de Servicio
- **Puntos de servicio**: Cada armería tiene su propio punto de entrada/salida de servicio
- **Zonas de interacción**: ox_target para cada ubicación
- **Verificación de job**: Solo empleados con job `vlarmory` pueden usar
- **Estado independiente**: Cada armería puede estar abierta/cerrada independientemente

### 📦 Sistema de Almacenes
- **Almacenes compartidos**: Todos los empleados comparten los mismos almacenes
- **Ubicaciones fijas**: Los almacenes están en ubicaciones específicas
- **Acceso universal**: Cualquier empleado puede acceder desde cualquier armería

## Configuración

### Añadir Nueva Armería
Para añadir una nueva armería, edita `config.lua`:

```lua
Config.Armories = {
    {
        name = 'Nombre de la Armería',
        enabled = true,
        blip = vector3(x, y, z),           -- Posición del blip en el mapa
        servicePoint = vector3(x, y, z),   -- Punto de servicio
        heading = 0.0,                     -- Orientación
        radius = 2.0,                      -- Radio de interacción
    },
    -- ... más armerías
}
```

### Parámetros de Configuración
- **name**: Nombre que aparecerá en el blip y menús
- **enabled**: `true` para habilitar, `false` para deshabilitar
- **blip**: Coordenadas donde aparecerá el blip en el mapa
- **servicePoint**: Coordenadas del punto de interacción para entrar/salir de servicio
- **heading**: Orientación del punto de servicio (opcional)
- **radius**: Radio de la zona de interacción (opcional, por defecto 2.0)

## Funcionalidades

### Para Empleados de Armería
1. **Entrar/Salir de Servicio**: En cualquier punto de servicio de armería
2. **Anunciar Apertura/Cierre**: Desde cualquier armería
3. **Acceder a Almacenes**: Desde cualquier ubicación de almacén
4. **Reparar Armas**: Con Kit de Reparación de Armero
5. **Limpiar Armas**: Con Trapo para Armas

### Sistema de Estados
- **Estado Global**: El estado de servicio es global para todas las armerías
- **Anuncios Independientes**: Cada armería puede anunciar su apertura/cierre
- **Blips Dinámicos**: Los blips cambian de color según el estado

## Items Exclusivos

### 🔧 Kit de Reparación de Armero
- **Nombre**: `armory_repair_kit`
- **Función**: Repara armas al 100% de durabilidad
- **Tiempo**: 30 segundos con animación repetitiva
- **Restricción**: Solo empleados de armería

### 🧹 Trapo para Armas
- **Nombre**: `weapon_cleaning_rag`
- **Función**: Limpia armas visualmente
- **Tiempo**: 15 segundos con animación repetitiva
- **Restricción**: Solo empleados de armería

## Comandos

### Para Jugadores
- **F5**: Abrir menú de armería (si está cerca de un punto de servicio)
- **ox_target**: Interactuar con puntos de servicio y almacenes

### Para Administradores
- **/coords**: Obtener coordenadas actuales para configurar nuevas armerías

## Estructura de Archivos

```
marc_armory/
├── config.lua          # Configuración de armerías y almacenes
├── server.lua          # Lógica del servidor
├── client.lua          # Blips, zonas de interacción y UI
├── fxmanifest.lua      # Manifest del recurso
└── README_MULTIPLE_ARMORIES.md  # Esta documentación
```

## Troubleshooting

### Blip No Aparece
- Verificar que `enabled = true` en la configuración
- Verificar que las coordenadas del blip son correctas
- Reiniciar el recurso `marc_armory`

### No Puedo Interactuar
- Verificar que tienes el job `vlarmory`
- Verificar que las coordenadas del `servicePoint` son correctas
- Verificar que estás dentro del radio de interacción

### Almacenes No Funcionan
- Verificar que `rsg-inventory` está funcionando
- Verificar que las coordenadas de los almacenes son correctas
- Verificar que tienes permisos de empleado

## Notas Técnicas

- **Escalabilidad**: Fácil añadir nuevas armerías modificando solo `config.lua`
- **Rendimiento**: Los blips y zonas se crean una sola vez al iniciar
- **Persistencia**: Los estados se mantienen durante la sesión del servidor
- **Compatibilidad**: Funciona con el sistema existente sin cambios mayores
