# GuatonesMod ActMod — guía para Claude

Addon de emotes/animaciones (estilo Fortnite/PUBG/TikTok) para GMod. El core (`lua/actmod/`) es **código de terceros minificado/ofuscado** (nombres de 2-4 letras, sin comentarios, archivos de 500-2300 líneas) del autor original (AhmedMake400). **No reescribir ni "limpiar" el core** — todo lo que se necesita tocar para este servidor va en archivos propios nuevos (parches/fixes), nunca editando los `am_actmod_*.lua` directamente. Ver [README.es.md](README.es.md) para uso/convars orientado a jugador/admin; este archivo es solo para no tener que releer 8000+ líneas de código ofuscado cada vez que se toca algo.

**El contenido (modelos/materiales/sonidos) vive en otro addon**: `addons/guatonesmod-actmod-content/` — ~1477 archivos, **cero código Lua**, solo assets (`models/`, `materials/`, `sound/actmod`). Se separó del addon de código después de crear `lua/autorun/client/cl_guatones_streaming.lua`. Si falta un modelo/sonido de una animación o hay que agregar contenido nuevo, es ahí donde va — no en este addon.

## Por qué nunca editar el core directamente

`lua/autorun/sutep_actmod.lua` (el loader principal) tiene una rutina `Chfg(ruta, etiqueta, {tamañoEsperado, mtimeEsperado}, ...)` que carga cada archivo de `lua/actmod/` y compara su tamaño/fecha contra valores hardcodeados (ver llamadas en `SetChfg()`, ~línea 910). Es un sistema de integridad tipo DRM del addon original:
- Si el tamaño/mtime no coincide, marca `A_AM.ActMod.GFilsz[etiqueta] = "False"` y eso **rompe funcionalidad real** (ej. bloquea la carga de "custom acts" — ver el bug documentado en `sutep_actmod_fix.lua` con `GFilszFld`).
- Por eso cualquier cambio de comportamiento se hace con parches externos que se cargan después y sobreescriven/envuelven funciones (`A_AM.ActMod:algo = function...`), nunca modificando el archivo original del paquete.

## Arquitectura de carga

```
lua/autorun/
  sutep_actmod.lua          # Loader principal de terceros. Define Chfg()/SetChfg() y el orden
                              # exacto de carga de lua/actmod/*.lua (ver la lista de Chfg(...) ahí).
  sutep_actmod_fix.lua       # FIXES PROPIOS de este servidor — ver sección abajo.
  sutep_actmod_debug.lua     # Modo debug propio (DEBUG_ACTMOD flag) para diagnosticar emotes externos.
  am_ttestta.lua, am_camv_addeffs.lua, am_fortnite_timeless.lua  # Efectos extra de terceros (AM4/cámara).
  baseanim_am4.lua           # Menú/sistema de animaciones AM4, independiente del menú principal de ActMod.
  *loadam.lua                # Registran modelos de animación vía hook "PreLoadAnimations" de DynaBase
                              # (uno por pack: artistpack, fivexthirty, wos, etc.) — patrón idéntico en todos.
  client/cl_guatones_streaming.lua  # PROPIO: streamea audio de emotes por FastDL en vez de Workshop.

lua/actmod/                  # Core de terceros (NO TOCAR directamente, ver arriba)
  am_actmod.lua               # Base: A_AM.ActMod, ATabData, etc.
  am_actmod_act*.lua           # Sistema de "acts" (animaciones registradas) — el más grande (~2350 líneas)
  am_actmod_avs.lua            # Subsistema "avs" (cámara/visión durante emote)
  am_actmod_cam.lua            # Cámara durante animación
  am_actmod_ent.lua            # Entidades/efectos de partículas asociados a emotes
  am_actmod_fon.lua            # Actoji (sistema de fotos), solo cliente
  am_actmod_hok.lua            # Hooks de movimiento/gestos
  am_actmod_lan.lua            # Sistema de idiomas interno (distinto de lua/actmod/lang/)
  am_actmod_shr.lua            # Tablas compartidas (nombres de animaciones base)
  am_actmod_vgi.lua            # Lógica de UI compartida por los menús de vgi/, solo cliente
  am_act_fortnite_pack1.lua, am_act_pubg_pack1.lua  # Paquetes de emotes (registran "acts")
  bessys/                      # "Sistema B" — Actoji, sync de animación, flex facial, gestos.
                                 # am_sys_1_*/am_sys_2_* = networking cliente-servidor del sistema de acts.
  vgi/                          # Paneles VGUI de los menús (emotes, opciones, about, change, listerr, ltd, vr)
  refix/                       # Parches DEL PROPIO ActMod para compatibilidad con otros addons
                                 # (glue/HandleUpdateAnimationHooks, outfitter, wOS WoundedLimp) — de terceros,
                                 # activados condicionalmente si esos otros addons existen.
  am_animc/                    # Datos de animación individuales (un archivo por emote/mocap)
  lang/                        # Traducciones de UI (en, de, fp, ru, tr, ch)
```

## Parches propios de este servidor (dónde tocar si hay que arreglar algo)

Todo lo específico de este servidor (no del addon original) vive en estos 3 archivos de `lua/autorun/`, todos documentados con comentarios en español explicando el bug y el fix:

- **`sutep_actmod_fix.lua`**: registra network strings (`A_AM.ActMod.SvToCl_Tab`, `ClToSv_Tab`, `GuatonesActMod.AmAnimcFiles`) antes de que el core las registre (para evitar errores si un cliente conecta muy rápido); envuelve `A_AM.ActMod:aLoadAllTablAS` para anular temporalmente `GFilszFld` y permitir que carguen los "custom acts" (commission hub); parchea `file.Find` en cliente para inyectar archivos de `am_animc/` que llegan vía `AddCSLuaFile` y por eso son invisibles a `file.Find` normal.
- **`sutep_actmod_debug.lua`**: imprime estado interno (`GFilsz`, `GFilszFld`, acts cargados) cuando `DEBUG_ACTMOD = true`. Usar esto para diagnosticar antes de tocar nada del core.
- **`client/cl_guatones_streaming.lua`**: reemplaza la descarga por Workshop del audio de emotes por streaming desde FastDL (`BASE_URL`). Replica a propósito la lógica de volumen/permisos de `A_aSond` del core (comentado como "Mirrors ActMod's...") — si el core cambia esa lógica, hay que sincronizar aquí a mano.

Si se necesita un fix nuevo: agregar un archivo nuevo en `lua/autorun/` (mismo patrón: comentario explicando el bug + hook/override), no editar `sutep_actmod.lua` ni nada en `lua/actmod/`.

## Convenciones

- Variable global del addon original: `A_AM.ActMod`. Casi todo cuelga de esa tabla.
- `lua/actmod/lang/l_*.lua` es el sistema de idiomas del **menú** (UI); no confundir con `am_actmod_lan.lua` que es la infraestructura interna que los carga.
- Los archivos `*loadam.lua` en autorun siguen siempre el mismo patrón (`hook.Add("PreLoadAnimations", ...)` + `IncludeModel` por género) — para añadir un pack de modelos nuevo, copiar uno existente y cambiar las rutas de modelo.
- ConVars `actmod_sv_*` (servidor/admin) y `actmod_cl_*` (cliente) están listadas con su efecto en [README.es.md](README.es.md) — consultarlo antes de buscarlas en el código ofuscado.
