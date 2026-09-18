# tts_voice — notas del addon

Addon de TTS (texto-a-voz) para el chat, usando Piper vía un bridge HTTP externo.
Funciona en TODOS los gamemodes. Depende de **Pointshop2 (PS2)** para el sistema
de voces equipables.

## Flujo end-to-end

1. Jugador escribe en el chat → `PlayerSay` (server).
2. Servidor chequea que tenga una voz equipada en el slot PS2 `"TTS Voice"`.
   Si no tiene nada equipado, no se genera audio (no gasta CPU de Piper ni HTTP).
3. Servidor hace `HTTP POST` al bridge local Piper (`BRIDGE_URL`) con
   `{ text, steamid, voice }`, autenticado con header `X-Relay-Token`.
4. El bridge (Python/Flask, paquete `app/` — `config.py`, `tts.py`, etc.)
   genera el audio y devuelve `{ ok, filename }`. El archivo se sirve
   estático desde FastDL. Hay dos instancias: producción en `/opt/relay-gmod`
   (puerto 9001, fuera de este repo) y una copia de dev/test en
   [relay-gmod/](../../../../relay-gmod) en la raíz de este mismo repo
   (puerto 9002, se levanta a mano con `venv/bin/python run.py`). Ambas
   comparten el mismo directorio de cache/FastDL (`FASTDL_TTS_DIR`), así que
   generar audio en test no duplica nada en producción.
5. Servidor arma la URL completa (`FASTDL_BASE_URL .. filename`) y, por cada
   jugador conectado, llama a
   `hook.Run("PlayerCanSeePlayersChat", text, teamChat, listener, ply)` — el
   mismo hook que el engine usa para decidir quién ve un mensaje de chat de
   TEXTO — para decidir si ese jugador recibe el mensaje `"TTS_Play"`
   (entidad jugador, URL, seq). Ya no hay `net.Broadcast()` (ver sección
   abajo sobre por qué chat y no voz).
6. Cliente recibe y reproduce con `sound.PlayURL` en 3D sobre el jugador
   (`"3d noblock"`, siguiendo su posición cada `Think` con
   `channel:SetPos(ply:GetShootPos())`).

No se modifica el texto del chat — el audio es 100% en paralelo al chat normal.

## Archivos

- [lua/autorun/server/sv_tts.lua.example](lua/autorun/server/sv_tts.lua.example)
  — plantilla tracked en git. El real (`sv_tts.lua`, con el `RELAY_TOKEN`
  real) está en `.gitignore` — copiar el `.example` sin el sufijo y
  completar `BRIDGE_URL`/`RELAY_TOKEN` para activarlo. Define el namespace
  global `TTS_Voice.Speak(ply, text, teamChat)` (chequeo de voz equipada,
  POST al bridge, y fan-out vía `PlayerCanSeePlayersChat` — ver sección
  abajo, ya no `net.Broadcast` ni `PlayerCanHearPlayersVoice`), y un hook
  `PlayerSay` que simplemente lo llama con el `teamChat` que le pasa el
  engine. Cualquier otro archivo del addon puede generar TTS llamando a
  `TTS_Voice.Speak` directamente (ver adaptador de TTT abajo).
- [lua/autorun/server/sv_tts_ttt_radio.lua](lua/autorun/server/sv_tts_ttt_radio.lua)
  — adaptador específico de TTT para la radio rápida (ver sección
  dedicada abajo). No se toca a mano por gamemode: sale de inmediato si el
  gamemode activo no es `terrortown`.
- [lua/autorun/client/cl_tts.lua](lua/autorun/client/cl_tts.lua) — recibe
  `"TTS_Play"`, reproduce con `sound.PlayURL` en 3D sobre el jugador,
  siguiendo su posición cada Think.
- [lua/kinv/items/pointshop/sh_base_tts_voice.lua](lua/kinv/items/pointshop/sh_base_tts_voice.lua)
  — item base PS2 `base_tts_voice`. Fuerza slot exclusivo `"TTS Voice"` vía
  `CanBeEquippedInSlot`. Sin ícono propio (hereda el placeholder rojo de
  `base_pointshop_item`).
- [lua/kinv/items/pointshop/sh_item_ttsvoice_daniela.lua](lua/kinv/items/pointshop/sh_item_ttsvoice_daniela.lua)
  — voz `es_ar_daniela`, 50000 points.
- [lua/kinv/items/pointshop/sh_item_ttsvoice_jorge.lua](lua/kinv/items/pointshop/sh_item_ttsvoice_jorge.lua)
  — voz `jorge_loquendo` (Loquendo), 50000 points.
- [lua/kinv/items/pointshop/sh_item_ttsvoice_juan.lua](lua/kinv/items/pointshop/sh_item_ttsvoice_juan.lua)
  — voz `juan_loquendo` (Loquendo), 50000 points.
- [lua/kinv/items/pointshop/sh_item_ttsvoice_miku.lua](lua/kinv/items/pointshop/sh_item_ttsvoice_miku.lua)
  — voz `hatsume_miku`, 50000 points.
- [lua/kinv/items/pointshop/sh_item_ttsvoice_teto.lua](lua/kinv/items/pointshop/sh_item_ttsvoice_teto.lua)
  — voz `kasane_teto`, 50000 points.
- [lua/ps2/modules/tts_voice/sh_module.lua](lua/ps2/modules/tts_voice/sh_module.lua)
  — registro del módulo PS2 (`Pointshop2.RegisterModule`), sin blueprints
  (items estáticos, no craftables desde el panel admin).
- [lua/ps2/modules/tts_voice/sh_slot.lua](lua/ps2/modules/tts_voice/sh_slot.lua)
  — crea el slot de equipo `"TTS Voice"` (`Pointshop2.AddEquipmentSlot`),
  prioridad `5`, mismo patrón que el slot `"Model"` del core de PS2.

## Configuración server-side (sv_tts.lua)

```lua
local BRIDGE_URL       = "<url del bridge Piper>"    -- test: http://127.0.0.1:9002/tts, prod: http://127.0.0.1:9001/tts
local RELAY_TOKEN       = "<token compartido>"        -- debe matchear RELAY_TOKEN del .env del relay que se use
local FASTDL_BASE_URL   = "<url pública de la carpeta piper/ en FastDL>"
local MAX_TEXT_LEN      = 200
local EXCLUDED_PREFIXES = { "!", "/", "@", "." } -- no genera TTS para comandos
```

Los valores reales viven en [sv_tts.lua](lua/autorun/server/sv_tts.lua)
(gitignored, no en este doc ni en el `.example`). Este GMod de test apunta
al relay de dev/test (`relay-gmod/`, puerto 9002), no al de producción.
`RELAY_TOKEN` es un secreto — coordinar con quien mantiene el relay
(`relay-gmod/` para dev, `/opt/relay-gmod` para prod) si se rota.

## Cómo agregar una voz nueva

1. Crear `lua/kinv/items/pointshop/sh_item_ttsvoice_<nombre>.lua` con
   `ITEM.baseClass = "base_tts_voice"`, `ITEM.static.VoiceId = "<key exacta en VOICES de config.py>"`,
   `ITEM.static.Price = { points = ... }`.
2. La `VoiceId` DEBE coincidir exacto con una key del diccionario `VOICES`
   en `app/config.py` del relay — agregarla primero en `relay-gmod/`
   (dev/test) y, una vez probada, replicarla en `/opt/relay-gmod`
   (producción).
3. No hace falta tocar el slot ni el módulo — ya aceptan cualquier item con
   `baseClass = "base_tts_voice"`.

## Concurrencia / anti-race (importante si se toca el flujo)

- **Server**: `seqCounter[sid64]` incrementa por cada mensaje del jugador;
  se manda como `net.WriteUInt(mySeq, 32)` en cada `net.Send` a los oyentes.
- **Client**: `latestSeq[ply]` guarda el seq más reciente pedido por jugador.
  Cuando `sound.PlayURL` termina de descargar, si `latestSeq[ply] ~= seq`
  el audio ya quedó obsoleto (llegó uno más nuevo mientras descargaba) y se
  descarta sin reproducir. Así el audio más reciente de un jugador siempre
  gana, incluso con respuestas del bridge fuera de orden.
- Al llegar un nuevo `TTS_Play` de un jugador, `StopCurrent(ply)` corta lo
  que esté sonando de ese jugador antes de arrancar lo nuevo.

## Quién recibe el mensaje — `PlayerCanSeePlayersChat` (no voz, no `net.Broadcast`)

**Por qué chat y no voz:** la primera versión de este fan-out usaba
`GM:PlayerCanHearPlayersVoice` (el hook de voz real). Se cambió a
`GM:PlayerCanSeePlayersChat` porque el TTS es la versión hablada de lo que
se **escribió en el chat** — el criterio correcto de "quién lo recibe" es
el mismo que decide quién ve ese mensaje de texto, no el de la voz (que
tiene sus propias reglas — `ttt_locational_voice`, `traitor_gvoice`, mute
states de espectador — pensadas para micrófono real, y que en TTT
puntualmente **no coinciden** con la visibilidad real del chat: por
ejemplo `PlayerCanHearPlayersVoice` ahí bloquea explícitamente
`listener == speaker`, es decir con ese hook nadie se escuchaba a sí mismo
al escribir — bug real que hubo acá con el esquema anterior).

`GM:PlayerCanSeePlayersChat(strText, bTeamOnly, pListener, pSpeaker)` es el
hook nativo (definido en
[base/gamemode/player.lua](../../gamemodes/base/gamemode/player.lua),
default: si es team-chat exige mismo equipo, si no siempre visible) que
cada gamemode puede sobreescribir para sus propias reglas de chat — TTT lo
hace en
[terrortown/gamemode/gamemsg.lua](../../gamemodes/terrortown/gamemode/gamemsg.lua):

```lua
function GM:PlayerCanSeePlayersChat(text, team_only, listener, speaker)
   ...
   if (GetRoundState() ~= ROUND_ACTIVE) or
   (not GetConVar("ttt_limit_spectator_chat"):GetBool()) or
   (not DetectiveMode()) or
   (not sTeam and ((team_only and not speaker:IsSpecial()) or (not team_only))) or
   (not sTeam and team_only and speaker:GetRole() == listener:GetRole()) or
   (sTeam and lTeam) then
      return true
   end
   return false
end
```

Verificado a mano contra los casos que importan (con los defaults de este
server: ronda activa, `ttt_limit_spectator_chat` y `ttt_sherlock_mode` en
`1`) — **todo emerge de esta única función, sin necesitar nada específico
de TTT en este addon**:

- **Vivo habla normal (`team_only=false`)** → visible para todos, vivos y
  muertos (rama `not sTeam and (not team_only)`). Los muertos siempre ven
  a los vivos — el patrón clásico de espectador.
- **Muerto/espectador habla** (`sTeam=true`) → solo lo ven otros
  muertos/espectadores (rama `sTeam and lTeam`); un vivo no cae en
  ninguna rama → `false`. Esto es lo que ya describía el usuario: "los
  vivos no pueden ver los mensajes de los muertos del chat".
- **Vivo con rol especial (Traidor/Detective) usa team-chat** (`team_only=true`,
  `speaker:IsSpecial()`) → en el juego real esto ni siquiera pasa por
  `net.Broadcast`/esta función: `GM:PlayerSay` (mismo archivo) lo desvía
  enteramente a `RoleChatMsg` (`net.Send(GetRoleFilter(role))`, solo
  jugadores con ese mismo rol, vivos o muertos). Pero la propia
  `PlayerCanSeePlayersChat` **igual** reproduce la regla correcta para nuestro
  fan-out: la rama `not sTeam and team_only and speaker:GetRole() == listener:GetRole()`
  da `true` únicamente cuando el listener comparte rol con el hablante —
  o sea, un inocente nunca escucha el TTS del chat de traidor, exactamente
  lo pedido ("los inocentes no escuchan los audios de los traidores").

El server recorre `player.GetAll()` y por cada jugador llama
`hook.Run("PlayerCanSeePlayersChat", text, teamChat or false, listener, ply)`:

- Si devuelve `false`, ese jugador no recibe el `net.Send` en absoluto.
- Si ningún hook/gamemode devuelve nada (no debería pasar — el gamemode
  base siempre define esta función), fallback a `true` (todos lo reciben).
- **El que habla siempre recibe su propio mensaje** (`listener == ply`) —
  ese caso ni siquiera llama al hook; es una garantía defensiva (en la
  práctica ya da `true` en todos los gamemodes revisados, porque
  team/rol siempre coincide trivialmente con uno mismo).

Esto es automático — **no hace falta tocar este addon por cada gamemode**;
en cuanto un gamemode define o cambia su propia `GM:PlayerCanSeePlayersChat`,
el TTS lo respeta sin cambios acá. Si se agrega un gamemode nuevo sin
ninguna regla propia, cae en el default del gamemode base (mismo equipo
si es team-chat, si no siempre visible).

**`teamChat`**: el hook `PlayerSay` de `sv_tts.lua` le pasa a
`TTS_Voice.Speak` el mismo `teamChat` que le manda el engine (`true` si el
jugador usó la tecla de chat de equipo). Otros callers (como la radio de
TTT, ver abajo) pueden omitirlo — queda en `false`.

**Spatial**: ya no depende de ningún hook — siempre `true` (3D, sigue al
jugador). El concepto "global/2D sin atenuación" que tenía la versión
basada en voz se eliminó al dejar de usar `PlayerCanHearPlayersVoice`
(no hay un equivalente de "es espacial" en las reglas de chat); si hace
falta reintroducir un modo global para algún caso puntual, hay que decidir
de dónde sale esa señal, no asumirla de un hook que ya no se consulta.

**Costo**: pasa de un solo `net.Broadcast()` a hasta N `net.Send()`
individuales (uno por jugador que puede recibir), evaluados en el
callback `success` del HTTP al bridge (no en el hot path de `PlayerSay`).
Para las cantidades de jugadores típicas de este server no es un problema.

## Adaptador especifico de gamemode: radio rapida de TTT

[lua/autorun/server/sv_tts_ttt_radio.lua](lua/autorun/server/sv_tts_ttt_radio.lua)
— sale de inmediato (`if engine.ActiveGamemode() ~= "terrortown" then return end`)
en cualquier gamemode que no sea TTT, así que no interfiere en el resto.

Los comandos rápidos de radio de TTT (tecla de radio: Sí/No/Ayuda/Sospecho/
Es un traidor/etc., ver
[terrortown/gamemode/cl_voice.lua](../../gamemodes/terrortown/gamemode/cl_voice.lua),
`RADIO.Commands`) aparecen en el chat pero **no pasan por `PlayerSay`** —
van por `GM:TTTPlayerRadioCommand` + `net "TTT_RadioMsg"`
([terrortown/gamemode/gamemsg.lua](../../gamemodes/terrortown/gamemode/gamemsg.lua)),
así que `sv_tts.lua` nunca los veía y no generaban audio. Este archivo se
cuelga de `GM:TTTPlayerRadioCommand` (vía `hook.Add`, corre antes que la
función del gamemode) y arma su propio texto en español por `msg_name`
(`RADIO_PHRASES`), resolviendo el objetivo (`ResolveTargetName`: nick si es
jugador, `CORPSE.GetPlayerNick` si es cadáver, o una de las claves fijas
`quick_nobody`/`quick_disg`/`quick_corpse` si no hay objetivo concreto) y
llamando a `TTS_Voice.Speak(ply, text)` (sin `teamChat` — el radio siempre
lo manda un jugador vivo, y `PlayerCanSeePlayersChat` con `teamChat=false`
y hablante vivo da `true` para cualquier listener, o sea llega a todos —
que es justo como se comporta `TTT_RadioMsg` en el juego real,
`net.Broadcast` sin ningún filtro).

Por qué no se reutiliza el sistema `LANG` de traducciones de TTT para armar
el texto: `LANG.Strings` (y `GetTranslation`/`GetParamTranslation`) solo
existen en `cl_lang.lua`, que se manda al cliente con `AddCSLuaFile` pero
**nunca se `include()` en el server** — no hay traducciones disponibles del
lado server. Por eso el texto en español está hardcodeado acá, en vez de
sacarlo del sistema de idiomas del gamemode.

**Trampa si se toca este archivo:** `hook.Call("TTTPlayerRadioCommand", ...)`
(el que dispara `gamemsg.lua` antes de hacer `net.Broadcast`) ejecuta
primero TODOS los hooks agregados con `hook.Add` para ese evento, y si
alguno devuelve un valor no-`nil`, corta ahí mismo — **ni siquiera llega a
llamar la función `GM:TTTPlayerRadioCommand` nativa** (el anti-spam de TTT,
que normalmente bloquearía el radio si se manda más rápido que cada 0.5s).
Por eso este hook nunca debe hacer `return true`/algo no-`nil`: haría que
el mensaje real de radio nunca le llegue a nadie. Y por la misma razón, el
anti-spam nativo de TTT (`ply.LastRadioCommand`) **todavía no corrió**
cuando este hook se ejecuta — no sirve para frenar el TTS. Se implementó
un debounce propio e independiente (`ply.TTS_LastRadioCommand`,
`RADIO_TTS_COOLDOWN = 0.5s`) solo para no saturar a Piper si alguien
mantiene apretada la tecla de radio; en la práctica casi nunca diverge del
anti-spam nativo (el cliente ya se autolimita a 0.5s en `cl_voice.lua`,
`RADIO.LastRadio.t`), pero un cliente modificado podría, en el peor caso,
hacer que el TTS diga una frase que el anti-spam nativo bloqueó en el chat
— no es grave (el sistema de `seq` corta cualquier audio anterior del
mismo jugador igual) pero vale la pena saberlo si se depura esto.

Este comando sí pasa por el mismo requisito de voz equipada y el mismo
fan-out por `PlayerCanSeePlayersChat` que el chat normal, porque
`TTS_Voice.Speak` es la función compartida (ver sección de arriba) — no
hay lógica duplicada de HTTP/envío en este archivo.

## Debug (server y cliente)

Para diagnosticar casos donde el audio no suena o tarda (sobre todo con
textos largos, donde Piper tarda más en generar):

- **Server**: convar `tts_debug 1` (consola del server). Loguea, por cada
  mensaje: truncado de texto, POST al bridge (tamaño de payload, voz), y la
  respuesta (código HTTP, tiempo transcurrido, filename o error), todo
  identificado por `seq`.
- **Cliente**: convar `cl_tts_debug 1` (consola del cliente, `FCVAR_ARCHIVE`
  así que persiste). Loguea, por cada `TTS_Play` recibido: llegada por red,
  inicio/fin de `sound.PlayURL` (tiempo de descarga+decode), si se descarta
  por obsoleto (llegó un `seq` más nuevo del mismo jugador mientras
  descargaba) o por error de descarga, y cuándo termina de reproducirse.

Ambos logs comparten el mismo `seq` por jugador, así que activando los dos
convars se puede seguir un mensaje puntual de punta a punta: cuánto tardó el
bridge, si el broadcast llegó a pasar, cuánto tardó la descarga en el
cliente y si terminó sonando o fue descartado. Los logs son no-op cuando el
convar está en `0` (sin costo en producción).

### Bug encontrado y arreglado: audio que "no suena" (race condition en cl_tts.lua)

Con `cl_tts_debug 1` se detectó que algunos mensajes reportaban
`reproduciendo` seguido inmediatamente (mismo segundo) de
`termino de reproducirse`, aunque `duracion` decía 1-2 segundos. El hook de
`Think` chequeaba `channel:GetState() ~= GMOD_CHANNEL_PLAYING` en su primera
ejecución, justo después de `channel:Play()` — pero el motor de audio puede
tardar un frame en reflejar el estado `PLAYING`. Si el primer `Think` corría
antes de eso, el código interpretaba "todavía no está sonando" como
"ya terminó" y mataba el canal con `Stop()` antes de que arrancara. No
tenía relación directa con el largo del texto; se notaba más con actividad
de audio seguida (varios TTS uno atrás del otro).

Fix: margen de gracia (`PLAY_GRACE = 0.35s`) en el hook — si el estado no es
`PLAYING` pero todavía no pasó ese margen desde `Play()`, se espera en vez
de cortar. Ver [cl_tts.lua](lua/autorun/client/cl_tts.lua).

## Íconos de los items de voz

Cada item concreto define `ITEM.material = "guatonesmod/ttspointshop/<nombre>.vmt"`
(materiales en
[guatonesmod-actmod-content/materials/guatonesmod/ttspointshop/](../guatonesmod-actmod-content/materials/guatonesmod/ttspointshop/)
— **no en este addon**, mismo patrón que `guatonesmod/actmodpointshop/` del
DLC de ActMod). Pero poner `ITEM.material` solo no alcanza: `sh_base_tts_voice.lua`
tiene que decirle a PS2 que use ese material, igual que hace
[sh_base_emote_unlock.lua](../actmod-poinshop2-dlc/lua/kinv/items/pointshop/sh_base_emote_unlock.lua)
del DLC de ActMod (item "token" plano, no un modelo 3D como los hats de
`sh_base_hat.lua`) — `ITEM.static:GetPointshopIconControl()` /
`GetPointshopLowendIconControl()` devolviendo `"DPointshopMaterialIcon"`,
y `ITEM:getIcon()` creando un `DPointshopMaterialInvIcon`. Sin eso, el
ítem sigue mostrando el placeholder rojo de `base_pointshop_item` aunque
`ITEM.material` esté seteado — bug real que hubo acá, arreglado agregando
esos tres métodos a `sh_base_tts_voice.lua`.

**Trampa encontrada al revisar los materiales**: `sharvard.vmt` tenía un
typo (`shavard.vmt`, sin la primera "r") que además apuntaba a un
`$basetexture` con el mismo typo — el `.vtf` en disco siempre se llamó
`sharvard.vtf` (bien escrito), así que ese material nunca hubiera
cargado. Renombrado el `.vmt` y corregido su `$basetexture` para que
coincidan. El resto de las voces (`daniela`, `jorge`, `juan`, `miku`,
`teto`) ya tenían el `.vmt`/`.vtf` bien apareados.

## Cosas para tener en mente / posible deuda técnica

- El diccionario `VOICES` vive en `app/config.py` del relay (dentro de
  `relay-gmod/` en dev, `/opt/relay-gmod` en prod, fuera de este addon) —
  cualquier cambio de `VoiceId` requiere coordinarse con ese archivo.
- Flujo para promover un cambio de dev a prod: probar en `relay-gmod/`
  (puerto 9002) y, una vez validado, replicar el/los archivo(s) `.py`
  cambiados en `/opt/relay-gmod/app/` y hacer `systemctl restart
  relay-gmod.service`.
