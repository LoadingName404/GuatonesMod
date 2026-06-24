# LibK — guía para Claude

Framework base de GMod por **Kamshak**: ORM/DB (MySQL/SQLite), sistema de permisos, RPC view/controller cliente-servidor (MVC-ish), promesas, y un conjunto de librerías de terceros cargadas en entornos aislados. No es un addon de juego en sí — otros addons/gamemodes de este servidor probablemente dependen de `LibK.*` (ORM, `BaseController`, `PermissionInterface`, `Deferred`/promesas). Antes de borrar o renombrar algo de aquí, comprobar si otro addon lo usa (`grep -r "LibK\." ../`).

**Addons de este servidor construidos sobre LibK** (todos usan el patrón `class`+`DatabaseModel`+`LibK.InitializeAddon` documentado abajo): [[../pointshop2/CLAUDE.md|PointShop2]] (y su sub-sistema KInventory), [[../pointshop2-achievements/CLAUDE.md|PointShop2 Achievements]], [[../pointshop2-texthat/CLAUDE.md|PointShop2 Texthat]], [[../ps2-gamble-1.3.1/CLAUDE.md|PS2 Gamble]]. `PermissionInterface.query` además es lo que consulta [[../ulib/CLAUDE.md|ULib]] (`ULib.ucl.query`) si ULX/ULib están instalados — ver ese addon para el detalle de grupos/permisos.

`addon.txt` dice explícitamente: *"Do not modify or redistribute without written consent of the author"*. Esto es código de un tercero (igual que el core de ActMod) — los cambios para necesidades de este servidor deben ir en archivos nuevos, no reescribiendo los `sv_libk_*`/`sh_*` originales.

## Carga (`lua/autorun/_libk_loader.lua`)

Orden fijo: 1) todo `lua/libk/shared/*.lua` ordenado alfabéticamente (por eso el prefijo numérico `0_`, `1_`, `2_` en los 3 primeros — dependencias: middleclass → promises → libk core) 2) en servidor, todo `lua/libk/server/*.lua`, luego `shared/sh_KPlayer.lua` se vuelve a incluir al final a propósito ("Need to include models last") 3) en cliente, todo `lua/libk/client/*.lua`.

## Conceptos clave

- **`class(...)` / `middleclass`** (`shared/0_sh_middleclass.lua`): sistema de OOP usado en todo LibK. `Clase:include(Mixin)` mezcla métodos (patrón usado por `DatabaseModel`, `Singleton`, `BaseController`).
- **Promesas** (`shared/1_sh_promises.lua`): `Deferred()` / `:Promise()` / `:Then()` / `:Resolve()` / `:Reject()`. Toda operación async de LibK (DB, RPC, hooks de init) las usa en vez de callbacks sueltos.
- **`LibK.InitPostEntityPromise` / `LibK.InitializePromise`**: usar `:Then()` sobre estas en vez de `hook.Add("Initialize"/"InitPostEntity", ...)` si el código depende de que LibK ya esté listo.
- **`KLog(nivel, msg, ...)` / `KLogf`**: logging propio (1 Error, 2 Warning, 3 Importante, 4 Debug). Solo se imprime nivel ≤2 o si `LibK.Debug == true`.

## ORM (`server/sv_libk_model.lua` + `DatabaseModel`)

Patrón para definir un modelo persistido (ver `shared/sh_KPlayer.lua` como ejemplo real):
```lua
LibK.Algo = class( "Algo" )
LibK.Algo.static.DB = "LibK"                 -- nombre de conexión (ver sv_libk_config.lua)
LibK.Algo.static.model = {
    tableName = "libk_algo",
    fields = {
        nombre_columna = "tipo",            -- tipos especiales: "playerUid", "player", "createdTime", "updatedTime", "string", etc.
    }
}
LibK.Algo:include( DatabaseModel )           -- agrega find/save/getDbEntries/etc.
```
La tabla SQL se crea/migra sola al definir el modelo (`onTableInitialized`/`tablesInitialized` en `sv_libk_model.lua`). Para queries fuera de los helpers, usar `DATABASES[db].Query(...)` / `DATABASES[db].SQLStr(str)` (escape), nunca concatenar strings de usuario sin `SQLStr`.

## Config y credenciales (`server/sv_libk_config.lua`)

- **No está en git** (`.gitignore` del addon lo excluye) porque contiene credenciales reales de MySQL. La plantilla pública es `server/sv_link_config.lua.example` — si se reconfigura la DB, copiar el patrón de ahí, no commitear el archivo real.
- `LibK.SQL.UseMysql = true/false` alterna MySQL vs SQLite (`sv.db`).

## RPC cliente-servidor (`server/sv_libk_BaseController.lua` + `client/cl_libk_baseView.lua`)

Patrón controller/view: una clase servidor incluye `BaseController` (vía `:include(BaseController)`) y llama `self:startView( viewName, "nombreFuncion", target, ...args )`, que serializa los args (objetos `class` → tabla con `_classname`, ver `generateNetTable` en `sh_util.lua`) y los manda por `vnet` (parte de GLib) al netstring `LibK_StartView`. El cliente despacha eso hacia el `NETINSTANCES[viewName]` correspondiente en `cl_libk_baseView.lua`. Para añadir una vista nueva: crear la clase view en cliente, registrar instancia en `NETINSTANCES`, y desde el controller servidor llamar `startView` con el mismo nombre.

## Permisos (`shared/sh_permissionInterface.lua` + `server/sv_permissionInterface.lua`)

`PermissionInterface.query(ply, access)` abstrae el addon de admin instalado (detecta ULib/ULX, sam, exsto, etc. en runtime). `PermissionInterface.banPlayer(...)` igual. Usar siempre esta interfaz en vez de llamar directo a `ULib`/`sam`/etc., para no acoplar el código a un admin mod específico.

## Versionado (`server/sv_versioning.lua`)

Usa `semver` (3rdparty). Compara la versión declarada del addon contra la guardada; si sube de versión minor/major corre scripts de migración en orden. Si se agrega una migración de esquema, seguir el patrón documentado en los comentarios de ese archivo (no improvisar otro mecanismo de migración).

## Librerías de terceros (`lua/libk/3rdparty/`)

Cargadas vía `LibK.loadThirdparty(nombre, autor, ...)` en `shared/sh_thirdparty.lua`, cada una en un **entorno aislado** (`createIsolatedEnvironment`) para evitar colisión de globals entre librerías. Se accede siempre por namespace, **nunca asumir que están en `_G`**:

| Namespace | Lib | Uso típico |
|---|---|---|
| `LibK.GLib` | `glib/` (de !cake) — framework enorme de containers/networking/reflection/rendering. Solo se usa una fracción (notablemente `LibK.GLib.vnet` para el RPC de `BaseController`). | Networking de paquetes grandes/fragmentados |
| `LibK.von` | `von.lua` | Serialización tipo JSON-ish para Lua |
| `LibK.luadata` | `luadata.lua` | Encode/decode de tablas Lua a string |
| `LibK.mysqloolib` | `mysqloolib.lua` (solo server) | Wrapper sobre `mysqloo` |
| `LibK.CircularQueue` | `circular_queue.lua` | Buffer circular |
| `LibK.GetUUID` | `uuid.lua` | Generación de UUIDs |
| `LibK.png` | `png.lua` | Decodificación de PNG |
| `LibK.version` | `semver.lua` | Comparación de versiones (usado por `sv_versioning.lua`) |

Si una vista/feature falla con "attempt to index nil" sobre algo de `glib`, lo primero a revisar es si `LibK.GLib` ya resolvió su promesa de carga — `glib.lua` se carga en 2 stages (`stage1`/`stage2`) y stage2 puede no estar disponible en cliente sin `sv_allowcslua`.

## UI (`lua/libk/client/`)

Paneles VGUI reutilizables: `cl_DCenteredImage`, `cl_DMenuHack` (permite `DermaMenu` con `DoModal`), `cl_DRTModelPanel` (RT model panel con fix de alpha), `cl_DSplitPanel`, `cl_libk_KPropertySheet`. `cl_libk_dermaskin.lua` registra la fuente `LibKText` (Segoe UI) y `cl_libk_gradient.lua` añade `draw.LinearGradientHSV`. Antes de escribir un panel nuevo, revisar si ya existe aquí.
