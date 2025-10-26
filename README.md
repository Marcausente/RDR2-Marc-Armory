# Marc Armory - Sistema de Armería para RedM

Sistema completo de gestión de armería para servidores RedM con RSG Framework.

## 📋 Características

- ✅ Sistema de entrada/salida de servicio (on/off duty)
- ✅ Blips dinámicos que cambian de color según estado (abierto/cerrado)
- ✅ Anuncios globales de apertura/cierre
- ✅ Integración completa con ox_lib y ox_target
- ✅ Configuración totalmente personalizable
- ✅ Soporte para múltiples armerías

## 🎮 Uso

### Para Empleados

1. **Entrar de Servicio**: Acércate al punto de servicio y presiona `E`
2. **Menú de Armería**: Presiona `F5` mientras estás de servicio
   - Anunciar apertura
   - Anunciar cierre
3. **Salir de Servicio**: Vuelve al punto de servicio y presiona `E`

### Comandos

- `/armory_menu` - Abrir menú de armería (alternativa a F5)
- `/coords` - Obtener coordenadas actuales (útil para configuración)

## ⚙️ Configuración

### Job Information
- **Nombre del Job**: `vlarmory`
- **Label**: Armería Valentine
- **Tipo**: business

### Rangos
| Grado | Nombre     | Pago | Boss |
|-------|------------|------|------|
| 0     | Aprendiz   | $10  | No   |
| 1     | Trabajador | $20  | No   |
| 2     | Encargado  | $35  | Sí   |

### Ubicaciones

**Armería Valentine**
- Coordenadas: `-282.67, 777.69, 119.50`
- Heading: `189.06`
- Radio de interacción: `2.0`

### Personalización

Edita `config.lua` para:
- Añadir más armerías
- Cambiar colores de blips
- Modificar textos y notificaciones
- Ajustar coordenadas

## 📦 Dependencias

- `rsg-core` - Framework principal
- `ox_lib` - Sistema de UI y notificaciones
- `ox_target` - Sistema de interacción

## 🔧 Instalación

1. Copia la carpeta `marc_armory` en `resources/[cfx-default]/[local]/`
2. Añade `ensure marc_armory` en tu `server.cfg`
3. Reinicia el servidor
4. El job se creará automáticamente al iniciar el recurso

## 📝 Notas

- El script crea automáticamente el job `vlarmory` si no existe
- Los blips se actualizan en tiempo real para todos los jugadores
- Solo los empleados de servicio pueden usar el menú

## 🎨 Características Futuras (Sugerencias)

- [ ] Sistema de venta de armas
- [ ] Catálogo de productos
- [ ] Sistema de reparación de armas
- [ ] Venta de munición
- [ ] Estadísticas de ventas
- [ ] Sistema de crafting

## 👨‍💻 Autor

Desarrollado por Marc para RedM con RSG Framework

---

**Versión**: 1.0.0
**Framework**: RSG Core
**Licencia**: MIT

