# ZS ULX Custom — guía para Claude

Addon **escrito enteramente para este servidor** (commit único `9a1ea9e0`, parte de un update grande de balance de Zombie Survival que agregó la clase "Dire Zombie", reescribió el skillweb y ajustó armas/precios — esos otros cambios viven en los archivos del gamemode Zombie Survival, no en este addon). Este addon es solo el módulo de comandos ULX para administrar partidas de ZS: `lua/ulx/modules/sh/zsulxcustom.lua`, un único archivo, categoría XGUI **"Noon ZS Module"** ("Noon" = el nombre del fork/balance custom de ZS que corre este servidor, con sigils, skillweb y clases propias más allá del Zombie Survival base — ver [[../d3bot/CLAUDE.md|D3bot]] para la IA de los zombis).

## Activación condicionada al gamemode

Todo el archivo está envuelto en:
```lua
if engine.ActiveGamemode() == "zombiesurvival"
   or engine.ActiveGamemode() == string.lower("zombiesurvivaldiversion")
   or engine.ActiveGamemode() == string.lower("zombiesurvivalmen") then
```
Es decir, este servidor corre (o corrió) **al menos 3 variantes internas de ZS** (`zombiesurvival`, `zombiesurvivaldiversion`, `zombiesurvivalmen`) y este módulo de comandos aplica a las 3. Si se agrega un comando nuevo aquí, no asumir que solo existe el gamemode `zombiesurvival` — y si se agrega una 4ta variante, agregarla a este `if` o el módulo completo no se registra.

## Comandos (todos bajo categoría "Noon ZS Module")

| Comando | Acceso | Qué hace |
|---|---|---|
| `!rerollsigils` | — | Re-tira la posición/selección de sigils del mapa |
| `!applyskills` | — | Fuerza la reaplicación del skillweb a un jugador |
| `!giveweapon` | — | Da un arma de ZS por nombre interno (autocompletado armado desde `ulx.weapon_list`, generado dinámicamente al cargar) |
| `!forceboss` | superadmin | Fuerza a un objetivo a convertirse en jefe (boss) de wave |
| `!redeem` | superadmin | Convierte zombis válidos (`IsValidZombie`) de vuelta a humano (`:Redeem()`) |
| `!reloadmap` | — | Recarga el mapa actual |
| `!addpoints` | — | Da/quita puntos de ZS a objetivos |
| `!ase` / `!rse` | — | Apply/Remove Status Effect — aplica o quita un efecto de estado por X segundos |
| `!slayallbots` | — | Mata a todos los bots zombi (D3bot) |
| `!setwaveend` / `!setwavestart` | — | Ajustan en caliente la duración de wave / tiempo hasta el inicio de wave |
| `!setclass` | — | Fuerza la clase de zombi de un objetivo |
| `!addinvitem` / `!takeinvitem` | — | Da/quita un componente o trinket del inventario de ZS de un objetivo (autocompletado vía `ulx.item_list`) |
| `!ghost` / `!unghost` | superadmin | Modo cámara libre para admins: `!ghost` solo funciona si estás vivo y humano (`IsValidLivingHuman`), guarda tu posición en `Ghostpos` y te pone en `Spectate(OBS_MODE_ROAMING)`; los bots deberían ignorarte. `!unghost` falla si actualmente eres zombi vivo, si no te respawnea en `Ghostpos` y te quita todo el equipo. |
| `!remnail` | — | Quita clavos/nailing de props de un jugador (fix para props bugueados) |
| `!fbring` | — | Trae a un objetivo a tu posición ignorando física/colisión normal |
| `!createzspawn` | — | Crea un nido/spawn de zombis en el punto apuntado |
| `!endround` | — | Termina la ronda antes de tiempo, declarando ganador humano o zombi a mano |
| `!clearloot` | — | Borra todo el loot dropeado en el mapa |
| `!setwave` | — | Salta directamente a una wave específica |
| `!sgiveammo` / `!giveheldammo` | — | Dan munición — `giveheldammo` específicamente para el arma actualmente equipada del objetivo |

## Convención al modificar

- `ulx.weapon_list` y `ulx.item_list` se autogeneran/declaran al cargar el archivo para alimentar el autocompletado de `!giveweapon`/`!addinvitem`/`!takeinvitem` — si el gamemode de ZS agrega un arma o componente nuevo, confirmar que aparece en esas listas (revisar la generación al inicio del archivo) antes de asumir que el comando "no encuentra" el item nuevo.
- Todos los logs usan `ulx.fancyLogAdmin` siguiendo el patrón estándar de ULX (`#A`, `#T`) — mantenerlo así para que los echoes de chat/consola se vean consistentes con el resto de comandos ULX del servidor.
- Antes de la migración a este addon, el comando de colocar sigils (`Sigilplacer`, en el gamemode) usaba SteamIDs hardcodeados para decidir quién podía usarlo; el update que creó este addon lo cambió a grupos de admin/superadmin — si se agrega un comando nuevo acá que requiera permisos especiales, usar grupos de [[../ulib/CLAUDE.md|ULib]] (`ULib.ACCESS_*` o `ucl.query`), nunca un SteamID hardcodeado.
