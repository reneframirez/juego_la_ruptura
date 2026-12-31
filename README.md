# La Ruptura
Juego de guerra en primera persona. Godot 4.8, renderizador Compatibilidad.

- `juego/` Proyecto de Godot recuperado de la edición 0.6.1. Abrir `project.godot` con Godot 4.8.
- `herramientas/` Scripts usados para recuperar el código y exportar los recursos.
- `LEEME_RECUPERADO.txt` Qué se recuperó y qué falta.

**No borrar `juego/.godot/imported`**: contiene las texturas, los modelos y los sonidos del juego.

## Versión 0.7 (rama `version-0.7`)

Movimiento, gancho, 60 FPS, armas con disparos especiales y modo Carrera de armas. Detalle en `NOVEDADES_0.7.1.txt`.

- Pruebas: `godot --headless --fixed-fps 60 --path juego -- <prueba>`, con `qa07-mov`, `qa07-armas`, `qa07-gancho0` a `6` y `qa07-carrera0` a `6` (un mapa cada una).
- LAN: dos copias con `qa07-lan-host` y `qa07-lan-cliente`, o `qa07-carr-host` y `qa07-carr-cliente`.
- Empaquetar: exportar con el preset `Windows` y combinar con el `.pck` de la 0.6.1 usando `herramientas/empaquetar.gd`. El exportador solo no basta, porque no están las imágenes originales, solo las importadas.
