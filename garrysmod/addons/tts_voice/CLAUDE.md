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
5. Servidor arma la URL completa (`FASTDL_BASE_URL .. filename`) y hace
   `net.Broadcast()` del mensaje `"TTS_Play"` (entidad jugador, URL, seq number).
6. Cliente recibe, reproduce el audio en 3D sobre el jugador con
   `sound.PlayURL(url, "3d noblock", ...)`, siguiendo su posición cada `Think`
   (`channel:SetPos(ply:GetShootPos())`).

No se modifica el texto del chat — el audio es 100% en paralelo al chat normal.

## Archivos

- [lua/autorun/server/sv_tts.lua.example](lua/autorun/server/sv_tts.lua.example)
  — plantilla tracked en git. El real (`sv_tts.lua`, con el `RELAY_TOKEN`
  real) está en `.gitignore` — copiar el `.example` sin el sufijo y
  completar `BRIDGE_URL`/`RELAY_TOKEN` para activarlo. Mismo hook
  `PlayerSay`, arma el POST al bridge, hace `net.Broadcast("TTS_Play")`.
- [lua/autorun/client/cl_tts.lua](lua/autorun/client/cl_tts.lua) — recibe
  `"TTS_Play"`, reproduce con `sound.PlayURL`, sigue al jugador cada Think.
- [lua/kinv/items/pointshop/sh_base_tts_voice.lua](lua/kinv/items/pointshop/sh_base_tts_voice.lua)
  — item base PS2 `base_tts_voice`. Fuerza slot exclusivo `"TTS Voice"` vía
  `CanBeEquippedInSlot`. Sin ícono propio (hereda el placeholder rojo de
  `base_pointshop_item`).
- [lua/kinv/items/pointshop/sh_item_ttsvoice_daniela.lua](lua/kinv/items/pointshop/sh_item_ttsvoice_daniela.lua)
  — voz `es_ar_daniela`, 50000 points.
- [lua/kinv/items/pointshop/sh_item_ttsvoice_jorge.lua](lua/kinv/items/pointshop/sh_item_ttsvoice_jorge.lua)
  — voz `jorge` (Loquendo), 50000 points.
- [lua/kinv/items/pointshop/sh_item_ttsvoice_sharvard.lua](lua/kinv/items/pointshop/sh_item_ttsvoice_sharvard.lua)
  — voz `es_es_sharvard`, 50000 points.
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
  se manda como `net.WriteUInt(mySeq, 32)` en el broadcast.
- **Client**: `latestSeq[ply]` guarda el seq más reciente pedido por jugador.
  Cuando `sound.PlayURL` termina de descargar, si `latestSeq[ply] ~= seq`
  el audio ya quedó obsoleto (llegó uno más nuevo mientras descargaba) y se
  descarta sin reproducir. Así el audio más reciente de un jugador siempre
  gana, incluso con respuestas del bridge fuera de orden.
- Al llegar un nuevo `TTS_Play` de un jugador, `StopCurrent(ply)` corta lo
  que esté sonando de ese jugador antes de arrancar lo nuevo.

## Cosas para tener en mente / posible deuda técnica

- No hay ícono real para los items de voz (heredan el placeholder rojo).
  Ver comentario en `sh_base_tts_voice.lua` para el patrón a seguir
  (`sh_base_hat.lua` / `sh_base_emote_unlock.lua`).
- El diccionario `VOICES` vive en `app/config.py` del relay (dentro de
  `relay-gmod/` en dev, `/opt/relay-gmod` en prod, fuera de este addon) —
  cualquier cambio de `VoiceId` requiere coordinarse con ese archivo.
- Flujo para promover un cambio de dev a prod: probar en `relay-gmod/`
  (puerto 9002) y, una vez validado, replicar el/los archivo(s) `.py`
  cambiados en `/opt/relay-gmod/app/` y hacer `systemctl restart
  relay-gmod.service`.
