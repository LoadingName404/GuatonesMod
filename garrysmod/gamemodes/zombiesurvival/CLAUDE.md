# Zombie Survival — guía para Claude

Gamemode original **"Zombie Survival" por William "JetBoom" Moodhe** (noxiousnet.com) — 2436 archivos. Este servidor corre un fork con **balance fuertemente personalizado** (50 commits con prefijo `[ZS]`, mayormente de "Yun"): cientos de ajustes numéricos en armas, un cambio estructural grande (jugar **sin sigils**), una clase de zombi nueva, y varios fixes propios. Direcciones relacionadas: [[../../addons/d3bot/CLAUDE.md|D3bot]] (IA de bots), [[../../addons/zs_ulx_custom/CLAUDE.md|ZS ULX Custom]] (comandos de admin), [[../../addons/pointshop2/CLAUDE.md|PointShop2]] (`ps2/modules/zs_integration/` da puntos de PS2 por eventos de esta ronda).

## Carga

`gamemode/init.lua` (4505 líneas) es el bootstrap: `AddCSLuaFile` de todo el cliente, luego en servidor incluye en orden fijo `sh_globals` → `obj_*_extend_sv` → `loader.lua` → `shared.lua` → `sv_options` → `mapeditor` → `sv_playerspawnentities` → `sv_profiling` → `sv_sigils` → `sv_concommands` → `itemstocks/sv_stock` → `vault/server` → `skillweb/sv_registry` + `sv_skillweb` → `sv_zombieescape` → `zsbots/init` → `include_library("statistics")`.

`gamemode/loader.lua` define `include_library(folder)` (alias `include_folder`/`load_folder`): carga automáticamente cualquier carpeta con subcarpetas `server/`, `client/`, `shared/` (usado por `ammoexpand/`, `inventory/`, `player_movement/`, `perf/`, `statistics/`). **Para agregar un sistema nuevo de este tipo, basta crear la carpeta con esa estructura y llamar `include_library("nombre")` una vez** — no hace falta registrar archivo por archivo.

Las **clases de zombi** (`gamemode/zombieclasses/`) y los **componentes de entidad** (`entities/entities/`, `entities/weapons/`) usan su propio mecanismo de auto-descubrimiento (`file.Find`), explicado abajo.

## Sigils — DESACTIVADOS en este servidor

`GM.MaxSigils = 0` en `sh_options.lua` (commit `6f4f2e38`, "a petición de los jugadores"). Aunque todo el código de sigils sigue intacto (`sh_sigils.lua`, `sv_sigils.lua`, `prop_obj_sigil`, `weapon_zs_sigilplacer`, `weapon_zs_sigilfragment`, `weapon_zs_corruptedfragment`), `GM:SetUseSigils` solo se activa si `NumSigils() > 0` **y** `MaxSigils > 0` — con `MaxSigils` en 0 esto nunca pasa sin importar cuántos `prop_obj_sigil` tenga el mapa. Consecuencias:
- Los items `sigfragment`/`corfragment` y el corruptedfragment están comentados en `sh_options.lua` (no comprables).
- El skill `SKILL_WARP` ("-15% sigil teleportation time") fue **renombrado y repropósito a `SKILL_SLIP`** ("Slipstream": +80% velocidad de fase por barricada, -7.25 velocidad) — ver `skillweb/registry.lua`, commit `0dddb731`.
- El skill de desbloqueo de fragmento corrupto (`SKILL_U_CORRUPTEDFRAGMENT`) fue eliminado del árbol.
- Las habilidades de rango de melee "Lanky I/II" ahora tienen `-25% melee knockback` como contrapartida (antes no tenían downside), porque sin sigils el incentivo es correr, no plantarse.
- `classtab.Sanity` (desbloqueo de clase de zombi por % de sigils corruptos) nunca se cumple — si una clase solo tiene `Sanity` y no `Wave`, **nunca se desbloquea** en este servidor. Revisar esto antes de asumir que una clase "no funciona" por bug.

**Si se reactivan los sigils en el futuro, hay que revertir el rebalanceo de skills también** (no es solo subir `MaxSigils`).

## Dos sistemas de bots independientes — solo uno está realmente activo

- **`gamemode/zsbots/init.lua`** (650 líneas): IA de bots **nativa** del gamemode (`ZSBOTS`, pathing simple sin navmesh). Sus hooks (`StartCommand`, `Think`, `PlayerTick`, etc.) solo se activan si `#Bots > 0`, y la única forma de poblar esa tabla es `ZSBOTS:CreateBot(...)` — **no encontrada invocada desde ningún otro archivo de este gamemode ni de los addons del servidor**. Tratar como sistema dormido/no usado en este servidor salvo que se confirme lo contrario.
- **[[../../addons/d3bot/CLAUDE.md|D3bot]]**: el que realmente puebla zombis bot en este servidor, vía navmesh y `sv_zs_bot_handler`. Completamente independiente de `ZSBOTS` (no hay referencias cruzadas en el código).

Si se reporta un bug "raro" de bots en ZS, confirmar primero cuál de los dos sistemas está realmente corriendo antes de buscar la causa.

## Skillweb (`gamemode/skillweb/`)

- `registry.lua` (1261 líneas): define cada `SKILL_*` (constante numérica), `GM:AddSkill(id, nombre, descripción, x, y, {conexiones}, árbol)` (posición en el árbol visual + a qué otros skills conecta) y `GM:AddSkillModifier(id, MODIFICADOR, cantidad)` (efecto numérico real). **Este es el archivo a tocar para cualquier cambio de balance de habilidades.**
- `sh_skillweb.lua`: lógica de aplicación — `meta:ApplySkills()` corre al spawnear humano, compara `DesiredActiveSkills` vs `UnlockedSkills` y llama las funciones de cada skill (`GM.SkillFunctions[id]`) al activar/desactivar. `meta:ApplyTrinkets()` aplica por separado el efecto de trinkets equipados (no se puede "decidir" en caliente, a diferencia de skills). Niveles: `GM:LevelForXP`/`XPForLevel` (curva cuadrática, `MaxLevel = 50`).
- `sv_skillweb.lua`/`sv_registry.lua`: red (sincroniza desbloqueos/activos al cliente) y persistencia (junto con `vault/server.lua`).
- `cl_skillweb.lua` (1330 líneas): UI del árbol de habilidades (`GAMEMODE:ToggleSkillWeb()`, atado a la tecla Spare1 en equipo humano, ver `GM:ShowSpare1` en `init.lua`).

## Clases de zombi (`gamemode/zombieclasses/`)

`GM:RegisterZombieClasses()` (en `sh_zombieclasses.lua`) escanea `zombieclasses/*.lua` (un archivo = una clase) **y** `zombieclasses/<carpeta>/{client,server}.lua` (clases más grandes partidas por realm). Cada clase puebla una tabla global `CLASS` con campos como `CLASS.Name`, `CLASS.Health`, `CLASS.Speed`, `CLASS.Points` (normalmente `Health / GM.HumanoidZombiePointRatio`), `CLASS.SWEP`, `CLASS.Wave` (fracción 0-1 del total de waves en la que se desbloquea), `CLASS.Boss`, y métodos opcionales (`CLASS:Move`, `CLASS:OnKilled`, `CLASS:ProcessDamage`, etc.). `CLASS.Base = "nombre"` hereda de otra clase ya registrada vía `table.Inherit` (sin heredar `BetterVersion`/`Infliction`/`Hidden`/`Unlocked`/`Disabled`/`Order`/`IsDefault`).

**Clase local agregada en este servidor**: `zombieclasses/zombie_dire.lua` ("Dire Zombie", commit `9a1ea9e0`) — 300 HP, velocidad 185, se desbloquea en wave 3/6, hereda de `zombie` base, con su propia lógica de "second wind" (revivir una vez al recibir un golpe que lo mataría, igual al patrón de `freshdead`/`eradicator`). Para agregar una clase nueva, copiar este archivo como plantilla.

`GM:SpawnBossZombie` (en `init.lua`) tiene un **escalado de vida de boss agregado localmente** ("Escalado de Boss Zombie original", commit `65f930cb`): después del spawn normal (que pone HP por defecto), sobreescribe con `hp_dinamica = 1250 + (num_humanos * 300)` — la vida del boss escala con la cantidad de humanos vivos. Si un boss parece "demasiado tanque" o "muy débil", este es el cálculo a revisar, no las stats base de la clase.

## Inventario, vault y economía

- **Inventario** (`gamemode/inventory/`): sistema de crafteo de componentes/trinkets/consumibles (`INVCAT_TRINKETS`/`COMPONENTS`/`CONSUMABLES`). `GM:AddWeaponBreakdownRecipe(arma, resultado)` define qué componente sale de desarmar un arma; `GM.Assemblies[arma_resultado] = {componente, arma_base}` define combinaciones para craftear un arma a partir de otra + un componente — ambas tablas están en `inventory/shared/sh_inventory.lua`. Si se agrega un arma craftable nueva, registrar ambas entradas (breakdown del arma que la compone, assembly de la resultante).
- **Vault** (`gamemode/vault/`): persistencia de progreso **en archivos planos serializados**, NO en base de datos — `data/zombiesurvival_vault/<últimos 2 chars del steamid64>/<steamid64>.txt`, formato propio (`Serialize`/`Deserialize`, ver `sh_serialization.lua`). Guarda XP, nivel de remort, skills desbloqueados/activos (comprimidos a bits), puntos en vault. **Totalmente independiente de PointShop2/LibK** — no asumir que el progreso de ZS vive en MySQL.
- **Ammo expand** (`gamemode/ammoexpand/`): permite registrar tipos de munición custom más allá del límite nativo de Source (`CUSTOM_AMMO`, override de `game.AddAmmoType`/`GetAmmoID`/etc.) — usado sobre todo para munición de componentes, no de armas regulares.
- **Item stocks** (`gamemode/itemstocks/`): sistema de "stock" limitado por ronda para ciertos items (ver `Stocks` en `AddInventoryItemData`).

## `sh_options.lua` / `sh_globals.lua` — donde vive casi todo el balance

- `sh_options.lua` (813 líneas): categorías de item (`ITEMCAT_*`), `GM.AmmoCache[tipo]` (munición inicial por tipo, subida localmente para la mayoría de tipos según el commit de balance `9a1ea9e0`), `GM:AddStartingItem(...)`/`GM:AddPointShopItem(...)` (registran cada arma comprable, organizadas en comentarios por "Tier 1" a "Tier 5" — el tier es solo organizativo salvo que `GM.LockItemTiers = true`, que bloquea comprar tier N antes de la wave N).
- `sh_globals.lua` (329 líneas): constantes globales de balance — `GM.NumberOfWaves` (**"the gamemode will BREAK if this is not 6!!"**, no tocar), `GM.MaxNails` (clavos máximos por prop, actualmente `4`, revertido de un intento de bajarlo a 3 — commit `989b1a3b`), `GM.ExtraHealthPerExtraNail`, pesos de props cargables (`fe0fbe75`), comisiones de crates/cajas.

**Patrón de modificación de armas**: la inmensa mayoría de los ~50 commits `[ZS]` son diffs de 1-10 líneas en archivos individuales de `entities/weapons/weapon_zs_*.lua` (daño, knockback, delay, tier/precio). **No asumir que un arma tiene los stats "vanilla" de JetBoom ZS** — antes de tocar una, correr `git log -- entities/weapons/weapon_zs_<nombre>.lua` para ver si ya fue ajustada y por qué.

## Espectadores y voice chat — `TEAM_SPECTATOR` prácticamente no se usa

- `GM:PlayerInitialSpawnRound` (`init.lua:2188`) asigna a **todo** jugador que se conecta `TEAM_HUMAN` o `TEAM_UNDEAD` de inmediato (según wave, si ya murió antes, etc.) — no hay ninguna ruta en este gamemode ni en los addons del servidor que haga `ChangeTeam(TEAM_SPECTATOR)`. `meta:IsSpectator()` (`obj_player_extend.lua:130`, `= Team() == TEAM_SPECTATOR`) y `player.GetAllSpectators()` (`sh_util.lua:13`) existen pero en la práctica **siempre devuelven vacío/false** en este servidor — son remanente del team default del engine, no un estado real alcanzable.
- **Humanos muertos no quedan "fantasma" esperando**: al morir un `TEAM_HUMAN`, `GM:DoPlayerDeath` llama `timer.Simple(0, function() DelayedChangeToZombie(pl) end)` (`init.lua:3775`) — se convierten en `TEAM_UNDEAD` casi en el mismo tick. No hay ventana real donde `Team() == TEAM_HUMAN` y `Alive() == false` se sostenga, a diferencia de The Hidden (ver [[../thehidden/CLAUDE.md|CLAUDE.md de Hidden]]).
- **Zombis muertos sí quedan en modo espectador, pero sin cambiar de equipo**: al morir un `TEAM_UNDEAD`, no hay `ChangeTeam` — quedan con `Alive() == false` y eventualmente `pl:Spectate(OBS_MODE_CHASE)` o `OBS_MODE_ROAMING)` (`init.lua` ~2595-2608, vía `pl.StartSpectating`/`pl.StartCrowing`) mientras siguen siendo `Team() == TEAM_UNDEAD` hasta que respawnean como zombi de nuevo. Esto es deliberado (van a volver a ser zombi) y no es un problema de "secreto" como en Hidden — los zombis no tienen razón de ocultarle nada a otros zombis muertos.
- **`GM:PlayerCanHearPlayersVoice`** (`shared.lua:596-598`, commit local): `return true, PTeam(listener) ~= PTeam(talker)` — todos pueden oír a todos; el segundo valor (spatial/global) depende solo del equipo: **mismo equipo → global** (humanos entre sí, zombis entre sí, sin atenuación por distancia), **equipos distintos → espacial** (humanos oyen zombis y viceversa solo si están cerca, con atenuación 3D normal). **A propósito no chequea `Alive()`** — no hay distinción muerto/vivo en este voice chat (a diferencia de [[../thehidden/CLAUDE.md|The Hidden]], que sí separa muertos/espectadores). Esto es consistente con lo de arriba: como acá no hay un estado "muerto persistente" real (humanos pasan a zombi casi al instante, zombis muertos siguen siendo del mismo equipo hasta respawnear), no hace falta ese chequeo.

## `meta:UnSpectate()` — wrapping no reentrante, causó stack overflow real

`obj_player_extend_sv.lua:1465` envuelve la función nativa de `Player:UnSpectate()` con el patrón `meta.OldX = meta.X; function meta:X() ... self:OldX() ... end`. Ese patrón **no es seguro si el archivo llega a ejecutarse más de una vez en el mismo proceso Lua** (recarga en caliente, `lua_run`, etc. — solo hay un `include("obj_player_extend_sv.lua")` en `init.lua:88`, así que una segunda ejecución tendría que venir de algo externo al código, no de un doble-include en el repo). Si eso pasa, en la segunda pasada `meta.UnSpectate` ya no es la función nativa sino el wrapper de la primera pasada, entonces `meta.OldUnSpectate` termina apuntando **al mismo wrapper** → `self:OldUnSpectate()` se llama a sí mismo para siempre → `[ERROR] stack overflow` en cadena de frames `OldUnSpectate` (reproducido en producción: jugador muere en solitario con D3bot activo, servidor se congela en bucle). **Arreglado** (`meta.OldUnSpectate = meta.OldUnSpectate or meta.UnSpectate`, más quitar el `obsm` sin definir que se pasaba a la llamada nativa) para que la captura de "old" solo pase la primera vez, sin importar cuántas veces se re-ejecute el archivo. Si se agregan wrappers similares (`meta.OldX = meta.X`) en este gamemode, usar el mismo patrón `meta.OldX = meta.OldX or meta.X` — no asumir que el archivo solo carga una vez.

## Otras adiciones/fixes locales encontrados

- **`weapon_zs_photocam`** (commit `2966e6ef`): arma nueva agregada localmente, cámara de fotos en ZS (flash/zoom/jpeg) — no existe en el JetBoom ZS original. Su contraparte en The Hidden es `weapon_hdn_camera` (otro gamemode).
- **Función de daño específico a puertas** (commit `01a6c917`, en `init.lua`): nueva función para que SWEPs declaren daño especial contra puertas (ya usada por Martillo de Carpintero y Electrohammer) — pensada como respaldo "vanilla" de romper puertas de cara a quitar las patadas (kick) en ZS. Si una arma melee nueva necesita romper puertas de forma especial, usar este mecanismo en vez de uno nuevo.
- **Integración con MapVote — bug, no funciona realmente** (commit `8d51e08c`, en `init.lua` → `GM:LoadNextMap`): el código chequea `if MapVote and MapVote.Start then ... PMapVote.Start() ... end`, pero el global `MapVote` (sin "P") **nunca se define en este gamemode** — solo existe dentro de [[../prop_hunt/CLAUDE.md|Prop Hunt Enhanced]] (su mapvote bundleado propio). La condición es siempre falsa, así que `PMapVote.Start()` nunca se llama realmente acá. Mismo bug exacto en [[../deathrun/CLAUDE.md|DeathRun]] — ver ese CLAUDE.md para el detalle completo y el fix sugerido (chequear `PMapVote` directamente, no `MapVote`).
- **Tercera persona** (`gamemode/cl_thirdperson.lua`, archivo nativo del gamemode): existe en paralelo al sistema de tercera persona de [[../../addons/ulxcustom/CLAUDE.md|ULXCustom]] (`cc_util.lua`) — si hay un bug de cámara en ZS específicamente, revisar cuál de los dos está activo.
- Música del último humano agregada (`lasthuman2.ogg`, commit `a8ff5919`) y otros ajustes de audio/HUD puntuales.

## Estructura de directorios (referencia rápida)

```
gamemode/            # Lógica del gamemode (ver secciones arriba)
entities/entities/   # SENTs: logic_* (flujo de ronda: waves, winlose, classunlock, infliction, pickups...),
                      # status_* (buffs/debuffs, uno por estado), prop_*, projectile_*, trigger_*
entities/weapons/     # weapon_zs_base / basemelee / baseproj / basethrown / basetrinket / basefood (clases base)
                      # + ~190 armas weapon_zs_<nombre> concretas
content/              # Modelos/materiales/sonidos propios del gamemode (no confundir con addons de contenido separados)
gamemode/zombieclasses/  # Ver sección de clases arriba
gamemode/skillweb/       # Ver sección de skillweb arriba
gamemode/{inventory,vault,ammoexpand,itemstocks,player_movement,perf,statistics}/  # Sistemas vía include_library
gamemode/zsbots/         # Bot AI nativo (dormido, ver sección de bots arriba)
gamemode/gmapex/         # Sistema de entidades de mapa extendido (point_gmapexentity, serialización propia)
```

## Convención al modificar

- Para un ajuste de balance de un arma: editar el archivo `entities/weapons/weapon_zs_<nombre>.lua` directamente (es código de este gamemode, no de un addon de terceros vendored) y considerar un commit `[ZS]` siguiendo la convención existente.
- Para un cambio de skill: `skillweb/registry.lua`, recordando actualizar tanto `GM:AddSkill` (descripción visible) como `GM:AddSkillModifier` (efecto real) — están separados a propósito.
- Para un cambio de aparición/desbloqueo de clase de zombi: el campo relevante casi siempre es `CLASS.Wave` (fracción de las 6 waves) — confirmar que no se está usando `CLASS.Sanity` para algo que en este servidor nunca se cumple (sigils desactivados, ver arriba).
