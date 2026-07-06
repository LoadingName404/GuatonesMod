# ActMod <-> PointShop2 DLC — guía para Claude

Addon puente **hecho a medida para este servidor**: permite bloquear emotes de [[../guatonesmod-actmod/CLAUDE.md|GuatonesMod ActMod]] y desbloquearlos comprando un item en [[../pointshop2/CLAUDE.md|PointShop2]]. No modifica ningún archivo de `lua/actmod/` ni del core de PS2 — todo vive acá y se engancha vía hooks/módulos que ambos addons ya exponen para integraciones externas.

## Por qué existe en 2 capas (no solo el candado visual)

El sistema de "candado" nativo de ActMod (`A_AM.ActMod.ActLck` + `pl.GetTable_Avs`, en `am_actmod.lua`/`am_actmod_vgi.lua`) es **enteramente client-authoritative** — el propio cliente calcula y guarda su progreso de logros y solo lo manda al servidor para que otros jugadores vean el badge. Sirve para la UX (ícono `iblocked_01.png`, popup al hacer click), pero un cliente modificado podría ignorarlo. Por eso la integración tiene dos partes independientes:

1. **Gate real (servidor)** — `lua/ps2/modules/actmod_integration/sv_actmodhooks.lua` se engancha a `ActMod_sv_DontStartAct`/`ActMod_sv_DontStartGesture`, que ActMod ya llama vía `hook.Call(...)` en `AAStart` (`lua/actmod/bessys/am_sys_1_sv.lua`) antes de reproducir cualquier act. Si el jugador no tiene el item de PS2 correspondiente, el hook devuelve `true` y el emote se cancela server-side. Esto es lo que realmente importa para seguridad.
2. **Candado visual (cliente)** — `cl_actmod_lockicon.lua` alimenta las mismas tablas nativas (`ActLck`/`GetTable_Avs`) que ActMod ya usa para dibujar el candado y bloquear el click en el menú, así no hace falta tocar ni un archivo de `lua/actmod/`.

### `actmod_sv_avs 0` (logros nativos desactivados)

Este servidor corre con `actmod_sv_avs 0`. El propio ActMod envuelve **todo** el código que lee `ActLck`/`GetTable_Avs` para setear `e.GLok` en el menú (`menu_emotes.lua`/`menu_emotes_vr.lua`) dentro de `if GetConVar("actmod_sv_avs"):GetInt() > 0 then ... end` — con la convar en 0 ese `timer.Simple` nunca corre, `e.GLok` se queda en `nil`, y el emote se puede usar/guardar sin aviso aunque nuestras tablas digan que está bloqueado.

Lo que **no** está gateado por esa convar es el chequeo dentro de `e.DoClick`: `if s.GLok == true then A_AM.ActMod:ASa(s) return end` (bloquea el uso + sonido/flash de "Locked" nativo). Por eso `cl_actmod_lockicon.lua` no depende de que ActMod calcule `GLok` solo: cada 0.25s (hook `Think`) recorre los hijos de `A_AM.ActMod.Actoji.Frame` buscando paneles con `.Actoji` que coincidan con un emote bloqueado nuestro, y les fuerza `panel.GLok` directamente. Así el candado/bloqueo funciona igual con `actmod_sv_avs` en 0 o en 1, sin tocar `menu_emotes.lua` ni depender de esa convar. Si en algún momento se activa `actmod_sv_avs 1`, ambos mecanismos coexisten sin pisarse (el nativo solo toca sus propias claves `Avs_aX_X`, nosotros solo tocamos las nuestras `PS2_<className>`).

## Estructura

```
lua/kinv/items/pointshop/
  sh_base_emote_unlock.lua     # Base de PS2 (hereda base_pointshop_item). Un item de esta clase
                                 # en el inventario del jugador = "posee" el emote. No es equipable
                                 # ni consumible (CanBeUsed = false), es un token de propiedad.
  sh_item_emote_golfclap.lua   # Item concreto de PRUEBA: ITEM.static.EmoteIds = {"amod_fortnite_golfclap"}
                                 # (lista, no string — un mismo item puede desbloquear varios emotes = pack).
                                 # Al no tener "_base_" en el nombre de archivo, KInventory lo trata
                                 # como item comprable normal (no requiere blueprint/creator ni DB).

lua/ps2/modules/actmod_integration/
  sh_module.lua      # Pointshop2.RegisterModule (Blueprints vacío: los items de esta prueba son
                       # estáticos, no se crean desde el panel de admin).
  sv_actmodhooks.lua  # Server: net string "PS2ActMod_SyncLocks", hooks ActMod_sv_DontStartAct/
                       # ActMod_sv_DontStartGesture (bloqueo real), y PS2_PlayerFullyLoaded /
                       # PS2_PurchasedItem (hooks de PS2, ver sv_pointshopcontroller*.lua) para
                       # sincronizar al cliente qué emotes tiene desbloqueados.
  cl_actmod_lockicon.lua  # Client: puebla A_AM.ActMod.ActLck y LocalPlayer().GetTable_Avs con
                           # claves "PS2_<className>" para reusar el candado nativo, y ademas
                           # fuerza panel.GLok directamente sobre los botones del menu abierto
                           # (ver seccion "actmod_sv_avs 0" abajo) para que funcione sin depender
                           # de esa convar.
```

Estos archivos se cargan igual que si vivieran dentro de los addons `pointshop2`/`guatonesmod-actmod`: GMod fusiona el `lua/` de todos los addons en un mismo árbol, y tanto `KInventory.loadAllItems()` (`file.Find("kinv/items/*", "LUA")`) como `Pointshop2.LoadModules()` (`file.Find("ps2/modules/*", "LUA")`) escanean ese árbol fusionado — no hace falta ningún autorun de inicialización acá. Mismo mecanismo que ya usan [[../pointshop2-achievements/CLAUDE.md|PointShop2 Achievements]] y los otros DLC de PS2 que viven en addons separados.

## Cómo identificar el emote correcto (`EmoteIds`)

`ActMod_sv_DontStartAct` recibe el string crudo del act (`GetStrg`). Para comparar de forma consistente con lo que ActMod usa internamente en su propia tabla `ActLck`, hay que normalizar con `A_AM.ActMod:ReString(...)` (definida en `guatonesmod-actmod/lua/autorun/sutep_actmod.lua`), que solo recorta sufijos conocidos (`.png`, `._c1_.`, etc.) — no hay encoding/base64. El nombre base es el mismo que aparece como key en `A_AM.ActMod.AdScrpt[...]` dentro de `lua/actmod/am_act_fortnite_pack1.lua` / `am_act_pubg_pack1.lua` (ej. `"amod_fortnite_golfclap"`).

**Cuidado con `lua/actmod/am_animc/*.lua`** (packs tipo "artist dances"): cada entrada tiene DOS nombres distintos — la key externa de la tabla (ej. `["callaita_dance"]`) que es el identificador real del act (lo que se ve en `.Actoji`/`GetStrg`), y adentro un campo `Config.Anim` (ej. `"Amod_Callaita"`) que es solo el nombre interno de la secuencia/animación del modelo, no el act. Si `EmoteIds` usa el valor de `Anim` en vez de la key externa, `IsEmoteLocked`/`GetLockedEmoteMap` nunca encuentran coincidencia y el item queda sin efecto (compra pero nunca bloquea nada) — pasó exactamente esto con `sh_item_emote_artistemotepackpt2.lua`. Para verificar un `EmoteIds` nuevo, lo más confiable es abrir el menú de emotes con `ps2actmod_debug_dump`/`ps2actmod_debug_hover` (ver archivos `cl_debug_locks.lua`/`sv_debug_locks.lua`) y mirar el campo `Actoji=` real del botón, no adivinar desde el nombre del archivo/canción.

**Para agregar un emote bloqueado nuevo**: crear un nuevo `sh_item_emote_<nombre>.lua` en `lua/kinv/items/pointshop/` copiando `sh_item_emote_golfclap.lua`, cambiando `ITEM.static.EmoteIds` (lista) al/los nombre(s) real(es) del act y el precio/ícono. No hay que tocar nada más — el server y el cliente descubren los items bloqueados recorriendo `KInventory.Items` buscando `itemClass.EmoteIds`.

**Packs (un item que desbloquea varios emotes)**: solo hay que poner más de un string en `ITEM.static.EmoteIds = {"amod_x", "amod_y", ...}`. El estado de propiedad (¿lo tiene o no?) es siempre uno solo por `className` (`PS2_<className>` en `GetTable_Avs`), pero `cl_actmod_lockicon.lua` genera una entrada `ActLck`/`GetTable_Avs` aparte por cada emote del pack (`PS2_<className>#<indice>`) — porque `ActLck` solo admite un act (`T1`) por clave, y así el resto de menús nativos que leen `LokTabData` (`menu_about.lua`, `menu_change.lua`) también reconocen cada emote individual del pack. Todas esas entradas siempre reflejan el mismo "ok" que la canónica.

## Notas

- `ply.PS2_Inventory:getItems()` y la comparación por `item.class.className` siguen el mismo patrón que `Pointshop2.PlayerOwnsItem` (`ps2/server/sv_pointshop2.lua`), solo que por clase de item en vez de por instancia — porque acá lo que importa es "tiene *algún* item de este tipo", no un item específico.
- Si se vende el item de vuelta, el emote se re-bloquea solo (la comprobación es siempre "¿lo tiene ahora?", no hay estado persistente aparte del inventario de PS2).
- El ícono de los items de prueba usa un silkicon estándar (`icon16/lock_open.png`) porque este repo no trae materiales propios de PS2 en disco (vienen empaquetados aparte); para items reales conviene poner un ícono propio en `materials/`.
