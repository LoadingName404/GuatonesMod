# Cinema — guía para Claude

Gamemode de terceros **"Cinema"** (sala de cine virtual: asientos, pantalla, reproductor de video) — 745 archivos, casi todo contenido (mapa `cinema_theatron`). Vanilla: solo se agregó completo y se sumó un mapa después (`dccedba3`, `c0c68ce5`), sin parches de lógica.

## Carga: loader recursivo por módulo

`gamemode/sh_load.lua` define `Loader.Load(carpeta)`: recorre recursivamente `gamemode/<carpeta>/**`, e incluye cada archivo según su prefijo (`cl_` → solo cliente, `sh_` → ambos, `sv_`/`init.lua` → solo servidor) — patrón muy similar al `include_library` de [[../zombiesurvival/CLAUDE.md|Zombie Survival]] pero recursivo (anida subcarpetas sin límite). **Para agregar un módulo nuevo, basta con crear la carpeta bajo `gamemode/modules/<nombre>/` con esos prefijos** y llamar `Loader.Load("modules/<nombre>")` desde donde corresponda (ver `gamemode/init.lua`).

## Módulos (`gamemode/modules/`)

`control` (control remoto del reproductor), `location` (zonas/salas), `names`, `playermodel`, `scoreboard`, `seats` (sistema de asientos), `taunts`, `theater` (lógica central de la sala de cine — reproducción de video, sincronización), `warning` (probablemente avisos de contenido). `gamemode/extensions/` son utilidades genéricas (`sh_table`, `sh_string`, `sh_math`, `sh_vector`, `sh_url`, `sh_util`) reusables por cualquier módulo — revisar ahí antes de reimplementar un helper.

## Integración con este servidor

[[../../addons/scripts/CLAUDE.md|scripts]] activa proximity voice chat para este gamemode (`gm_initializer.lua`) y aplica convars vía `gm_commands_sv.lua` (gravedad, daño de caída, etc., igual que para el resto de gamemodes no combativos).

## Convención al modificar

Sin parches locales todavía. Si se necesita un cambio, usar el mismo patrón de módulo (`gamemode/modules/<nombre>/`) en vez de editar `init.lua`/`shared.lua` directamente, para mantener la estructura modular que ya trae el gamemode.
