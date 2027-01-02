# La Ruptura
Juego de guerra en primera persona. Godot 4.8, renderizador Compatibilidad.

- `juego/` Proyecto de Godot recuperado de la edición 0.6.1. Abrir `project.godot` con Godot 4.8.
- `herramientas/` Scripts usados para recuperar el código y exportar los recursos.
- `LEEME_RECUPERADO.txt` Qué se recuperó y qué falta.

**No borrar `juego/.godot/imported`**: contiene las texturas, los modelos y los sonidos del juego.

## Versión 0.7 (rama `version-0.7`)

Movimiento, gancho, 60 FPS, armas con disparos especiales y modo Carrera de armas. Detalle en `NOVEDADES_0.7.1.txt`.

La 0.7.2 renueva los gráficos de supervivencia y Valparaíso y los efectos de disparo (`NOVEDADES_0.7.2.txt`, fuentes en `CREDITOS.txt`). Las texturas se generan con `herramientas/verde.py`, `porteno.py` y `efectos.py`.

La 0.8 de prueba rehace «El puente del ocaso» con luz horneada, y trae fusil y manos nuevos (`NOVEDADES_0.8.txt`). Se genera con `herramientas/ocaso08/`, con la variable `OCASO` apuntando a una carpeta de trabajo vacía y en este orden: `bajar.py`, `obra.py`, `luz.py carta`, `luz.py sol 20`, `luz.py todo 32`, `cielo.py`, `fusil.py`, `fusil_luz.py`, `sale.py malla luz tex manchas fusil` y `arma.gd`. Usan Blender como módulo de Python (`bpy`). Capturas: `qa07-ocaso1` y `qa07-manos0`.

La 0.9 lleva ese estilo al resto (`NOVEDADES_0.9.txt`). Primero `ocaso08/bajar.py` y `mapas08/sale.py tex` (15 capas) y `ocaso08/arma.gd tex`. Después, por mapa y con `herramientas/mapas08/` (variables `MAPAS` y `VOLCADO`): volcar la geometría con `qa07-volcar<n>`, `config.py`, `viste.py <n>` (Valparaíso: `valpo.py viste`), `luz.py carta|sol|todo`, `cielos.py`, `sale.py malla luz` y `ocaso08/arma.gd` con `mapa=<n>`. Armas: `ocaso08/armas.py`, `armas_luz.py`, `sale.py armas pulido`. Personajes: `ocaso08/gente.gd saca`, `gente.py`, `gente.gd arma` y `gente.gd armas`. Capturas: `qa07-mapa<mapa><calidad>`, `qa07-gente<mapa>`, `qa07-camp<etapa>` y `qa07-manos0|1`.

- Pruebas: `godot --headless --fixed-fps 60 --path juego -- <prueba>`, con `qa07-mov`, `qa07-armas`, `qa07-gancho0` a `6` y `qa07-carrera0` a `6` (un mapa cada una).
- Capturas: `qa07-valle1` y `qa07-valpo1` (el número es la calidad, de 0 a 4). Con `mide` al final miden el tiempo por cuadro.
- LAN: dos copias con `qa07-lan-host` y `qa07-lan-cliente`, o `qa07-carr-host` y `qa07-carr-cliente`.
- Empaquetar: exportar con el preset `Windows` y combinar con el `.pck` de la 0.6.1 usando `herramientas/empaquetar.gd`. El exportador solo no basta, porque no están las imágenes originales, solo las importadas.

La 0.10 (`NOVEDADES_0.10.txt`) agrega la defensa del maletín (`Golpe299.gd`, fase `CARGA` de `Asalto.gd`), el suavizado entre pasos de física (`Suave10.gd`), la preparación de materiales en la carga (`Calentar10.gd`) y la unión de piezas sueltas (`Juntar10.gd`). Pruebas: `qa07-maletin`, `qa07-male-host|cliente`, `qa07-rondas<modo><mapa>` (partidas de bots), `qa07-suave`, `qa07-cpu<modo><mapa>`, `qa07-piezas<mapa><calidad>` y `qa07-trabas<mapa>`.

La 0.11 (`NOVEDADES_0.11.txt`) agrega Valparaíso grande para Golpe y fuga, Sabotaje y Bandera. `Frentes25.gd` decide cuándo se usa (`toca_grande`) y lo carga `Valpo10.gd`. El plano vive en `herramientas/valpo10/plano.py` (`mide`, o `mapa juego/frentes/zona7.json`), `dibuja.py` lo dibuja y `casas.py viste` lo convierte en casas y calles, además de agregar letreros y plantas a `zona7.json`: siempre se corre después de `plano.py mapa`. Luego, con `OCASO=<trabajo>/m7`: `mapas08/config.py`, `luz.py carta|sol|todo`, `casas.py lamparas` (luz de los interiores), `casas.py malla`, `mapas08/sale.py luz` y `ocaso08/arma.gd` con `mapa=7 malla luz`. Reutiliza el fondo y el cielo de `m6`. Pruebas: `qa07-grande`, `qa07-rondas<modo>6<semilla>` y las fotos `qa07-barrio<calidad><0 a 2>`.

La 0.12 (`NOVEDADES_0.12.txt`) agrega versión grande a los demás mapas y el Valle de los Titanes. Los planos salen de `herramientas/grandes/plano.py` (escribe `juego/frentes/grande<n>.json` y `zona8.json`); `vestir.py <id>` los convierte en geometría, `bolsillos.py` corre después de `vestir.py 15` y luego siguen `mapas08/luz.py carta|sol|todo`, `grandes/interior.py <id>`, `mapas08/sale.py malla luz` y `ocaso08/arma.gd`. Identificadores: 10 a 15 los grandes de los mapas 0 a 5, 8 el valle corto y 18 el grande. Pruebas: `qa07-grande<0 a 7>`, `qa07-gancho<0 a 7, 10 a 17>`, `qa07-male<mapa>-host|cliente`; fotos `qa07-amplio<mapa><calidad>`, `qa07-menus` y `qa07-postal<mapa>`.

La 0.13 (`NOVEDADES_0.13.txt`) agrega **El Último Tren** (fase 9): `Tren13.gd` lleva las reglas y el estado compartido `d`, `Bosque13.gd` construye lo que se suma al Bosque Rojo grande (con `Pieza13.gd`), `Visor13.gd` dibuja la interfaz y `Persona13.gdshader` los personajes de `tren13/`. La noche usa los parámetros globales de shader de `project.godot` (`noche13`, `linterna13`, `mira13`, `fuego13_*`). Diseño en `docs/ultimo_tren`. Pruebas: `qa07-tren1`, `qa07-tren2`, `qa07-trenguarda`, `qa07-trensigilo`, `qa07-tren-host|cliente`; fotos `qa07-trenvista<a|c|d|e|f|m|p>`; costo `qa07-trenmide<0|1>` con `CAL=<calidad>`. Sonidos, retrato y portada salen de `herramientas/tren13/sonidos.py` y `extras.gd`.

Desde la 0.12, el paquete se aligera antes de combinarlo con `empaquetar.gd`: `herramientas/aligerar.py 93 <base> <nueva>` recomprime texturas (necesita `pip install webp pillow`) y `herramientas/crudo.gd` guarda sin compresión interna los `.res` de `ocaso08`, para que el ZIP los comprima mejor. Solo cambian el paquete, no el proyecto.
