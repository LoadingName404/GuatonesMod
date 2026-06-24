# D3bot — guía para Claude

IA de bots zombi/superviviente para GMod, gamemode **Zombie Survival**. Fork de AzBot. Guía completa de uso/config para humanos en [README.es.md](README.es.md). Este archivo es solo para orientarse rápido al modificar código y no releer todo el árbol cada vez.

## ⚠️ Este addon NO se autocarga — lo arranca otro addon

`lua/autorun/` de este addon está **vacío**. D3bot no tiene su propio bootstrap activo: lo arranca `garrysmod/addons/scripts/lua/autorun/gm_initializer.lua` (otro addon), que decide **qué gamemode_scripts cargar según `engine.ActiveGamemode()`**. D3bot solo se incluye cuando el gamemode activo es `zombiesurvival`, vía la entrada `zombiesurvival.shared = {"zombiesurvival/d3bot.lua"}` de `GM_SCRIPTS` en ese archivo, que apunta a `garrysmod/addons/scripts/lua/guatonesmod/gamemode_scripts/zombiesurvival/d3bot.lua`.

Ese archivo (no este addon) es el verdadero punto de entrada: llama `include("d3bot/azlib.lua")("D3bot", {...})` con la lista de archivos `1_`/`2_` del core, luego incluye a mano los `sh_*`/`cl_*`/`sv_*` (en vez de por `file.Find` automático), y solo al final, **si `engine.ActiveGamemode() == "zombiesurvival"`** (chequeo redundante con el de arriba, por las dudas), incluye `sv_zs_bot_handler/{node_metadata,supervisor,handle,basics}.lua`.

**Implicancias para cualquier cambio en este addon:**
- En cualquier gamemode que no sea `zombiesurvival`, absolutamente nada de D3bot se carga — no hay bots, no hay editor de navmesh, nada.
- **Inconsistencia a tener presente**: este chequeo compara contra el string exacto `"zombiesurvival"`. El addon [[../zs_ulx_custom/CLAUDE.md|ZS ULX Custom]] (comandos de admin para zombis/bots) en cambio acepta **3 variantes** de gamemode (`zombiesurvival`, `zombiesurvivaldiversion`, `zombiesurvivalmen`). Si este servidor llega a correr alguna de esas 2 variantes, los comandos de admin de ZS ULX Custom van a estar disponibles pero **D3bot no va a cargar ni un bot** — confirmar el gamemode exacto antes de reportar "los bots no aparecen" como bug de D3bot.
- Si se agrega un archivo nuevo al core de D3bot (`lua/d3bot/*.lua`), **hay que registrar su `include`/`AddCSLuaFile` a mano en `zombiesurvival/d3bot.lua`** (el otro addon) — no basta con crear el archivo, a diferencia de lo que el patrón `azlib.lua` podría sugerir.
- GMod fusiona el árbol `lua/` de todos los addons en un único filesystem virtual, por eso `include("d3bot/azlib.lua")` desde el addon `scripts` resuelve igual al archivo físico en `addons/d3bot/lua/d3bot/azlib.lua`.

## Estructura

```
lua/d3bot/
  azlib.lua              # Mini-framework de carga: crea la tabla `lib` (= D3bot) y helpers from()/include
  sh_*.lua                # Shared: utilidades, async, extensiones de Entity
  cl_*.lua                # Cliente: convars, UI de meshing
  sv_*.lua                # Servidor: config, navmesh generation, paths, benchmark, debug, nombres
  1_*.lua / 2_*.lua       # Prefijo numérico = orden de carga explícito (navmesh primero, luego UI de mapa)
  names/                  # Listas de nombres para bots (sv_config.BotNameFile elige cuál)
  vgui/meshing_main.lua   # Panel VGUI del editor de navmesh (cliente)
  sv_zs_bot_handler/      # Lógica específica de Zombie Survival (decide qué bots spawnear y cómo se comportan)
    handle.lua            # Carga todo en handlers/*.lua automáticamente (file.Find)
    supervisor.lua         # Calcula cuántos bots debe haber (fórmula de waves/jugadores) — usa sv_config
    basics.lua             # Lógica común: suicidio/retarget en nodos Wall
    node_metadata.lua      # Metadata de nodos/enlaces específica del handler (no del navmesh genérico)
    handlers/              # Un archivo por tipo de bot (selector + comportamiento)
lua/ulx/modules/sh/d3bot.lua   # Comandos de admin ULX (!bot ..., !botmod, !human)
lua/zombiesurvival/gamemode/languages/d3bot_*.lua  # Traducciones de strings de chat/UI
data/d3bot/navmesh/map/<mapa>.txt   # Navmeshes (van en garrysmod/data/, NO en addons/)
documentation/lookup-acceleration/  # Notas internas sobre estructuras de aceleración espacial del navmesh
```

`azlib.lua` es el bootstrapper: construye una tabla `lib` global (`D3bot`) y cada archivo `*.lua` del core es `return function(lib) ... end`, recibiendo `lib` como upvalue. Al añadir un archivo nuevo al core, debe seguir ese patrón y registrarse donde se haga el `include`/`AddCSLuaFile` correspondiente (ver `azlib.lua` y los `1_`/`2_` existentes para el orden).

## Conceptos clave del navmesh

- **Nodo**: posición (punto o caja). **Enlace**: conexión entre 2 nodos (bidireccional por defecto).
- Los nodos/enlaces tienen **parámetros** (`Jump`, `Duck`, `Cost`, `Condition`, `Wall`, `See`, `Aim`, `Pouncing`, `Path=Ladder`, etc.) — ver tabla completa en [README.es.md](README.es.md#parámetros-de-nodos-y-enlaces). Si tocas pathfinding/movimiento de bots, revisa esa tabla antes de asumir el comportamiento de un parámetro.
- El pathfinding y la lógica de seguimiento de ruta están en `sv_path.lua`. La generación/import desde `nav_generate` de Source está en `sv_navmesh_generate.lua` y `sv_navmeta.lua` (este último solo corre si `D3bot.UsingSourceNav`).
- El núcleo del navmesh (estructuras de datos, serialización) vive en `1_navmesh.lua` (shared), `1_navmesh_sv.lua` (persistencia en disco, ruta `data/d3bot/navmesh/map/`), `1_navmesh_cl.lua` (recepción por red).
- El editor de navmesh en vivo (in-game) es `2_mapnavmeshui_sv.lua` + `2_mapnavmeshui_cl.lua` + `vgui/meshing_main.lua`, controlado por los convars en `cl_convars.lua`.

## Lógica de bots de Zombie Survival (`sv_zs_bot_handler/`)

- `supervisor.lua` decide **cuántos** bots debe haber, usando las fórmulas de `D3bot.ZombiesPerPlayer*` / `D3bot.SurvivorsPerPlayer` de `sv_config.lua` y los overrides de mapa (`BotMod`, `ZPH`, etc. via `!bot setmapparam`).
- `handle.lua` carga automáticamente todo lo que haya en `handlers/*.lua` (no hay que registrar manualmente un nuevo handler en otro archivo, basta con crear el archivo).
- Cada handler en `handlers/` define `HANDLER.SelectorFunction(zombieClassName, team)` (decide si este handler aplica a esa clase/equipo) y `HANDLER.Fallback` (si es el handler genérico de respaldo cuando ninguno más específico aplica). Ejemplo: `undead_headcrab.lua` y `undead_crow.lua` son específicos; `undead_fallback.lua` y `survivor_fallback.lua` son los genéricos.
- Para **añadir soporte a una nueva clase de zombi/bicho**: crear `handlers/<nombre>.lua` siguiendo el patrón de un handler existente similar (p.ej. copiar `undead_headcrab.lua` si tiene movimiento especial, o `undead_fallback.lua` si es un caminante normal), ajustar `BotClasses`, `SelectorFunction` y comportamiento (`AngOffshoot`, pounce, etc.).
- `node_metadata.lua` guarda metadata calculada en runtime sobre nodos/enlaces (distinta de los parámetros que el usuario fija con `!bot setparam`).

## Configuración y comandos de admin

- Toda la config está centralizada en `sv_config.lua` (variables `D3bot.*`). No hardcodear valores que ya existan ahí.
- Comandos de chat/consola (`!bot ...`, `d3bot ...`) están implementados en `lua/ulx/modules/sh/d3bot.lua` (requiere ULX/ULib). Si se agrega un comando nuevo, va ahí.
- Strings visibles al jugador (chat, UI) deben tener su traducción correspondiente en `lua/zombiesurvival/gamemode/languages/d3bot_*.lua` para cada idioma soportado — al menos inglés y español.

## Convenciones a respetar

- Prefijos de archivo `sh_`/`sv_`/`cl_` indican el realm (shared/server/client); no mezclar lógica de servidor en un archivo `cl_`.
- Prefijos numéricos (`1_`, `2_`) son orden de carga real, no cosmético — mantenerlo si se agregan archivos nuevos al mismo nivel.
- Los navmeshes de ejemplo están en `data/d3bot/navmesh/map/` dentro del addon, pero en producción deben copiarse a `garrysmod/data/d3bot/navmesh/map/` (fuera de `addons/`). No asumir que editar el navmesh del addon afecta el servidor en vivo.
- `D3bot.UseConsoleBots = true` desactiva nombres personalizados — tenlo en cuenta si tocas `sv_names.lua` o el spawn de bots.
