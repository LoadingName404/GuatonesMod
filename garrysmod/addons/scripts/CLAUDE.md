# scripts — guía para Claude

Este "addon" no es un addon cohesivo: es una **carpeta contenedora de scripts sueltos e independientes** escritos para este servidor, cada uno resolviendo un problema distinto (anti-AFK, anti-VPN, logs a Discord, configuración por gamemode, fixes puntuales de otros addons, etc.). No comparten código entre sí salvo por convención de ubicación. Tratar cada archivo de esta página como su propia unidad — no asumir que un cambio en uno afecta a otro salvo que se diga explícitamente.

## El despachador central: `lua/autorun/gm_initializer.lua`

Todo lo que vive en `lua/guatonesmod/gamemode_scripts/**` **no se autocarga**. Este archivo (que sí corre solo, por estar en `lua/autorun/`) lee `engine.ActiveGamemode()` contra una tabla `GM_SCRIPTS` y decide qué incluir, separando `server` (solo se incluye en servidor), `client` (se manda con `AddCSLuaFile` pero solo se ejecuta en cliente) y `shared` (ambos). Usa `pcall(include, ...)` por archivo, así que un archivo listado que no existe en disco no rompe nada — solo imprime `[ERR]` en consola al boot.

**Para que cualquier archivo nuevo de `gamemode_scripts/` se ejecute, hay que agregarlo a `GM_SCRIPTS` en este archivo.** Crear el archivo solo no alcanza (a diferencia del patrón `file.Find` automático que usan PAC3/LibK/PointShop2).

Otros addons de este repo dependen de este mecanismo para activarse condicionalmente por gamemode — ver [[../d3bot/CLAUDE.md|D3bot]] (solo carga en `zombiesurvival`, vía `zombiesurvival/d3bot.lua`) y [[../simfphys/CLAUDE.md|simfphys]] (solo carga en `hlrally`/`sandbox`, vía `default/simfphys/simfphys_init.lua`).

## `lua/autorun/` — siempre activos (todos los gamemodes)

| Archivo | Qué hace |
|---|---|
| `gm_initializer.lua` | El despachador descrito arriba. Corre en ambos realms (server y client) — **no** agregarle `if not SERVER then return end`, rompería la carga de los archivos `client`/`shared`. |
| `server/gm_commands_sv.lua` | Al boot (`hook.Add("Initialize", ...)`), ejecuta una lista de comandos de consola (`game.ConsoleCommand`) específica del gamemode activo (tabla `gmCommands`) y del mapa activo (tabla `mapCommands`). Es donde viven todos los ajustes de balance por gamemode: gravedad, daño de caída, melee fix, karma de TTT, límites de ronda, etc. **Para tunear un gamemode, este es el primer archivo a mirar** — casi seguro la convar que se busca ya está seteada (o comentada) acá. |
| `server/afk_kicker.lua` | Anti-AFK genérico para **todos** los gamemodes: avisa a los 5 min sin tocar tecla (`KeyPress`), kickea a los 10. Independiente del `afk_killer.lua` de TTT (ver abajo) — ese mata en vez de kickear, y solo en ciertos gamemodes. |
| `server/resource_workshop.lua` | `resource.AddWorkshop(id)` para forzar descarga de contenido de Workshop a los clientes. 3 niveles: global (siempre), por mapa (`WORKSHOP_POR_MAPA`), por gamemode (`WORKSHOP_POR_GAMEMODE`). **Para añadir un addon de Workshop a un gamemode**, agregar su ID acá, no instalarlo como addon local si ya existe en Workshop. |
| `server/sv_chat_blacklist.lua` | Ban automático (SteamID + intento de ban por IP vía `ulx banid`/`banip`) si el chat, el nombre, o el nombre de conexión (`gameevent.Listen("player_connect")`) contiene alguna palabra de `PALABRAS_PROHIBIDAS` (links de Discord de hacks/cheats conocidos). Permanente por defecto (`TIEMPO_BAN_MINUTOS = 0`). Si aparece un nuevo link de hack/cheat circulando, agregarlo a esa lista. |
| `server/sv_loadingurl_gamemode.lua` | Setea `sv_loadingurl` dinámicamente a `https://loadingurl.guatonesmod.cl/<gamemode>/<mapa>` en `InitPostEntity` y `PostCleanupMap` (cambio de mapa). El server externo decide qué pantalla de carga mostrar según esa URL — no hay fallback local si esa URL no resuelve para esa combinación gamemode/mapa. |
| `server/discord_bans.lua.example` | **Inactivo hasta renombrar** (quitar `.example`) y poner token real. Reenvía altas/bajas de ban de ULX (`ULib.HOOK_USER_BANNED`/`HOOK_USER_UNBANNED`) a un relay local HTTP que las publica en Discord. Excluye explícitamente los bans de karma de TTT (los maneja `ttt_karma_progressive_ban.lua` con su propio embed, para no duplicar). |
| `server/discord_connections.lua.example` | Inactivo. Reenvía al relay cada intento de conexión (`CheckPassword`), join (`PlayerInitialSpawn`) y disconnect. |
| `server/discord_status.lua.example` | Inactivo. Reporta estado del server (mapa, gamemode, jugadores) al relay en boot/join/leave/shutdown, con debounce de 3s para no espamear en joins seguidos. |
| `server/vpn_kicker.lua.example` | Inactivo. Consulta al relay (que a su vez usa proxycheck.io) si la IP que conecta es VPN; cachea resultado por IP y kickea. Tiene reintento con backoff (hasta 10 intentos de 1s) mientras el relay resuelve la consulta async. |

**Sobre los `.lua.example`**: son plantillas con `RELAY_TOKEN = "CHANGEME..."` — TODOS los `.example` de este repo están así porque contienen tokens/links de APIs privadas que no pueden ser públicos (incluye también `sv_tts.lua.example` del addon `tts_voice`, y `relay-gmod/.env.example` para el relay mismo — ver abajo). Sus contrapartes reales sin `.example` (o el `.env` real) están en `.gitignore` (no se versionan). Para activar una feature: copiar el `.example` sin el sufijo y completar las credenciales — pero el archivo real nunca se commitea.

**El relay NO es Node.js**: el viejo `relay.js`/`relay.js.example` quedó obsoleto y fue reemplazado por un relay en Python (Flask). Hay dos instancias:
- **Producción**: `/opt/relay-gmod` (fuera de este repo, sin `.env.example` propio porque no vive en ningún git). Corre como servicio systemd `relay-gmod.service`, escucha en `127.0.0.1:9001`, y Apache lo expone públicamente en `relay.guatonesmod.cl` (proxy a `/webhook` y `/tts`).
- **Desarrollo/test**: [`relay-gmod/`](../../../../relay-gmod) en la raíz de este mismo repo — copia del código de producción para probar cambios antes de promoverlos. Se levanta a mano (`venv/bin/python run.py`, sin systemd) en el puerto `9002`. Config vía `relay-gmod/.env` (gitignored) / `relay-gmod/.env.example` (tracked, placeholders).

Ambas instancias mantienen el mismo puerto/rutas que tenía `relay.js` (`/webhook`, `/tts`), así que los `.lua.example` de Discord de abajo **no necesitan ningún cambio** — solo hay que apuntarlos al host:puerto correcto al activarlos. Estructura relevante del relay (paquete `app/` — `config.py`, `webhook.py`, `discord_relay.py`, `formatters.py`, `tts.py`, `vpn.py`, `cloudflare_ddns.py`):
- Valida cada request por header `X-Relay-Token` contra su propio `RELAY_TOKEN` (en `.env`) — debe ser idéntico al que pongan los `.lua` que le hablan.
- Canales (`WEBHOOKS` en `.env`): `status`, `ttt`, `connections`, `bans` — cada uno con su propia URL de webhook de Discord.
- Canal `vpn` es especial: no manda nada a Discord, solo hace de caché/proxy hacia `proxycheck.io` (`VPN_API_KEY`) para `vpn_kicker.lua`.
- Acepta 2 formatos de payload: `{channel, type, data}` (el relay arma el embed/mensaje con un `FORMATTERS[type]`, usado por `discord_bans`, `discord_connections`, `discord_status`, `discord_ttt_logs`) o `{channel, payload}` ya armado (formato "legado", usado por `ttt_karma_progressive_ban.lua.example`).
- Tiene batching (canal `connections`, agrupa líneas 5s) y debounce (mensajes `persistent`, como `status`, edita el mismo mensaje de Discord en vez de mandar uno nuevo cada vez).
- **Puerto configurable por `.env` (`RELAY_PORT`, default `9001`)** — en producción sigue siendo `9001`, así que `ttt_karma_progressive_ban.lua.example` usando `RELAY_URL = "http://127.0.0.1/webhook"` (sin `:9001`) **sigue siendo un bug real, no una variante intencional**: con esa URL el request iría al puerto 80 donde el relay no escucha. Corregir a `:9001` (o `:9002` si se prueba contra el relay de test) antes de activarlo.
- Si se activa una feature nueva del lado Lua, agregar su `type` correspondiente a `FORMATTERS` — primero en `relay-gmod/app/formatters.py` (test), validar, y después replicar el cambio en `/opt/relay-gmod/app/formatters.py` (producción) — si se quiere un embed formateado, o mandar `payload` ya armado si no.

## `lua/guatonesmod/gamemode_scripts/default/` — multi-gamemode, vía `GM_SCRIPTS`

| Archivo | Gamemodes que lo cargan (ver `GM_SCRIPTS`) | Qué hace |
|---|---|---|
| `proximity-voice-chat/sv_proximity.lua` + `cl_proximity.lua` | La mayoría (cinema_modded, deathrun, extremefootballthrowdown, melonbomber, sandbox, trashcompactor, youtoucheditlast — **no** terrortown/thehidden, esos lo desactivan a propósito vía `gm_commands_sv.lua`, ver comentario `"desactivado por codigo"`) | Voice chat espacial: volumen cae con distancia (`proximity_radius`), se atenúa si hay pared en medio o el hablante está bajo agua (`proximity_mute`), opcional que los muertos se escuchen global (`proximity_deadtalk`). El server solo decide quién puede oír a quién (`PlayerCanHearPlayersVoice`); el volumen real lo calcula cada cliente (`SetVoiceVolumeScale`) con su propio `util.TraceLine`. |
| `simfphys/simfphys_init.lua`, `simfphys_extra.lua`, `simfphys_prewar.lua` | `hlrally`, `sandbox` | Ver [[../simfphys/CLAUDE.md|simfphys]] — acá viven los vehículos que no trae el addon base. |

## `lua/guatonesmod/gamemode_scripts/murder/` — solo Murder

| Archivo | Qué hace |
|---|---|
| `sv_mu_ps2_identity.lua` | Al iniciar ronda (`OnStartRound`), a cada jugador del equipo Murder (team 2) le asigna nombre y modelo/skin de **otro jugador al azar** ("donante") tomado de su PointShop2 (`PS2_GetItemInSlot("Model")`) en vez del citizen genérico de Murder — así un asesino puede parecer cualquier otro jugador conectado, no solo un ciudadano random. Si el donante no tiene modelo de PS2, usa el citizen que el propio Murder ya le asignó como fallback. Tiene bastante instrumentación de debug (`mu_ps2id_debug`, default `1`) porque PS2 pisa el modelo con su propio `timer.Simple(1)` — este script aplica el suyo después (`mu_ps2id_delay`, default 1.5s) y verifica 1s más tarde si algo lo volvió a pisar, logueando traceback si pasa. Comando `mu_ps2id_status` (solo admin) para inspeccionar el estado en vivo. |

## `lua/guatonesmod/gamemode_scripts/terrortown/` — solo TTT

| Archivo | Qué hace |
|---|---|
| `actmod_ttt_fix.lua` | Al morir (`DoPlayerDeath`), restaura visual/movimiento del jugador (`SetNoDraw(false)`, `SetParent(nil)`, `MOVETYPE_WALK`) por si [[../guatonesmod-actmod/CLAUDE.md|ActMod]] lo dejó en un estado raro (animación de emote a medio reproducir), y parchea cualquier arma sin método `DampenDrop` (necesario para que el arma caiga bien al piso al morir el dueño) inyectándoselo en runtime. |
| `afk_killer.lua` | Anti-AFK específico de ronda: si un jugador vivo no se mueve `AFK_TIME` (180s) después de los primeros `ROUND_GRACE_TIME` (10s) de iniciada la ronda, lo **mata** (`ply:Kill()`, no kickea). Tiene su propia lista `ENABLED_GAMEMODES` interna (`terrortown`, `murder`, `zombiesurvival`) — pese a vivir en la carpeta `terrortown/`, también corre si el gamemode activo es `murder` o `zombiesurvival` (se carga igual porque está en la lista `server` de `terrortown` en `GM_SCRIPTS`, pero internamente decide por su cuenta si aplica). Independiente del `afk_kicker.lua` global de `autorun/server/`. |
| `discord_ttt_logs.lua.example` | Inactivo. Acumula eventos de daño/muerte durante la ronda (`EntityTakeDamage`, `DoPlayerDeath`) y al terminar (`TTTEndRound`) manda el resumen completo al relay Discord (mismo `127.0.0.1:9001/webhook` que los de `autorun/server/`). |
| `modo_sapo.lua` | Si en una ronda activa de TTT quedan `MAX_JUGADORES` (3) o menos vivos durante `TIEMPO_REQUERIDO` (60s) seguidos, activa "Modo Sapo": deja que los muertos/espectadores hablen y escriban en global a los vivos (normalmente no pueden) — pensado para que el final de ronda sea más entretenido de ver/comentar para los que ya murieron. Se desactiva solo al empezar/terminar la siguiente ronda. |
| `ttt_karma_progressive_ban.lua.example` | Inactivo. **Comentario interno desactualizado**: dice `Ubicación: lua/autorun/server/` pero el archivo real vive (y se carga) desde `gamemode_scripts/terrortown/` vía `GM_SCRIPTS` — no mover el archivo basándose en ese comentario. Dos fixes: (1) reemplaza el ban fijo de 15 min de TTT por karma bajo (`TTTKarmaLow` devuelve `false` para cancelar el ban nativo) con duración **exponencial** por SteamID64 persistida en `data/ttt_karma_bans/<steamid64>.txt` (15m → 30m → 60m → ...); (2) detecta jugadores que se desconectan en plena ronda con karma "en vivo" bajo el umbral (intentando evitar el ban) y los banea igual, con un multiplicador **x10**. Manda cada ban a Discord vía el relay, pero con `RELAY_URL = "http://127.0.0.1/webhook"` **sin el puerto `:9001`** — confirmado bug real (ver sección del relay arriba): el relay Python escucha en `:9001` (prod) / `:9002` (test), nunca en el `:80` implícito. Corregir antes de activar. |


## `lua/guatonesmod/gamemode_scripts/zombiesurvival/`

| Archivo | Qué hace |
|---|---|
| `d3bot.lua` | El bootstrap real de [[../d3bot/CLAUDE.md|D3bot]] — ver ese CLAUDE.md, no se repite acá. |

## Convenciones de este conjunto de scripts

- Naming: `sv_`/`cl_` indica realm cuando el archivo no tiene guard explícito al inicio (`if not SERVER then return end` / `if SERVER then return end` / `if CLIENT then return end`) — pero varios sí lo tienen igual aunque el nombre ya lo diga; no asumir el realm solo por el nombre, revisar la primera línea.
- Los archivos `.example` son la convención de este repo para "feature con secreto/token, desactivada hasta configurar" — para activar uno: copiarlo sin el sufijo `.example`, completar `RELAY_TOKEN`/credenciales, y confirmar que queda en `.gitignore` (ya debería, pero verificar antes de commitear).
- Cuando un script debe aplicar solo a ciertos gamemodes pero vive en una carpeta de `gamemode_scripts/<otro>/` (caso `afk_killer.lua`), filtra `engine.ActiveGamemode()` por su cuenta en vez de depender solo de en qué carpeta está — si se mueve un archivo de carpeta, revisar si tiene ese tipo de guard interno antes de asumir que cambiar la carpeta basta.
