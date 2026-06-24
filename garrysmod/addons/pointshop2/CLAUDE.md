# PointShop 2 — guía para Claude

Tienda de items por puntos (skins, hats, trails, playermodels, etc.) por **Kamshak** — mismo autor que [[../libk/CLAUDE.md|LibK]], y construido directamente encima de él (`LibK.InitializeAddon`, `class`/middleclass, `DatabaseModel`, `BaseController`, `PermissionInterface`, promesas). **Leer primero el CLAUDE.md de LibK** si no se conocen esos patrones — aquí no se repiten.

A diferencia de PAC3, este addon **sí tiene parches/personalizaciones locales reales** (ver "Personalizaciones de este servidor" abajo) — no tratarlo como vanilla puro.

## Dos addons en una carpeta: KInventory + Pointshop2

```
lua/autorun/ps2_kinv_init.lua      → LibK.InitializeAddon{ addonName="KInventory", luaroot="kinv" }
lua/autorun/pointshop2_init.lua    → LibK.InitializeAddon{ addonName="Pointshop2", luaroot="ps2", requires={"KInventory"} }
```
**KInventory (`lua/kinv/`)** es un sistema de inventario genérico independiente (slots, stacks, persistencia de items) — Pointshop2 es uno de sus consumidores. `Pointshop2 = KInventory` (alias literal, ver `ps2/shared/sh_0_pointshop2.lua` línea 1: *"mean hack to share databases"*). Por eso código de Pointshop2 llama indistintamente `Pointshop2.X` o `KInventory.X` para lo mismo.

```
lua/kinv/
  shared/sh_0_kinventory.lua    # Núcleo: KInventory.Items (registro de clases de item), KInventory.ITEMS (instancias vivas)
  shared/sh_z_itemloader.lua    # Carga lua/kinv/items/**.lua (prefijo "z_" = se carga al final, después de que todo lo demás registró sus bases)
  items/pointshop/              # Clases base de item específicas de Pointshop2: base_hat, base_trail, base_playermodel, base_single_use, jumppack
  server/sv_kinventory.lua, sv_inventory.lua, sv_inventorycontroller.lua, sv_item.lua
  client/cl_*.lua                # Paneles de inventario genéricos (DInventory, DItemSlot, DItemStack, etc.)
```

## Carga de Pointshop2 (`lua/ps2/`)

```
ps2/shared/sh_0_pointshop2.lua    # Núcleo: Pointshop2.GetRegisteredItems, item hooks (ActivateItemHooks/AddItemHook),
                                    # RPC cliente↔servidor (PS2_ItemClientRPC/PS2_ItemServerRPC), GenerateItemClass
ps2/shared/sh_model_*.lua          # Modelos ORM (DatabaseModel): itempersistence, itemmapping, equipmentslot,
                                    # categorysettings, settings, storedoutfit, wallet, server
ps2/shared/sh_moduleloader.lua     # Pointshop2.LoadModules(): recorre ps2/modules/*/sh_module.lua en un entorno
                                    # aislado (sandbox) para leer MODULE.Name/RestrictGamemodes ANTES de decidir
                                    # si incluye el resto de archivos del módulo — así un módulo para otro gamemode
                                    # ni siquiera compila sus archivos cl_/sv_.
ps2/server/sv_pointshopcontroller*.lua   # Pointshop2Controller (:include(BaseController)) — toda la lógica de
                                    # compra/venta/equip, partido en archivos por área: _outfits, _ranks, _servers,
                                    # _settings, _shop, _userdetails, _wallet, _importexport
ps2/client/cl_pointshop2view.lua + cl_dpointshopframe.lua + tabs/  # Todo el menú (shop_tab, inventory_tab, management_tab)
ps2/modules/                       # Ver siguiente sección
ps2/updatescripts/*.lua            # Migraciones de esquema/datos por versión (2.1.0 → 2.26.0) — mismo mecanismo
                                    # que sv_versioning.lua de LibK. No editar un script viejo; agregar uno nuevo
                                    # con el número de versión correspondiente si se necesita una migración.
```

### Control de acceso (`sv_pointshopcontroller.lua`)

Una tabla `permissions` mapea método del controller → permiso requerido (`pointshop2 manageitems`, `manageusers`, `createitems`, `reset`, `manageservers`, o `"Everyone"` para acciones de jugador normal como `buyItem`/`equipItem`). Se valida vía `PermissionInterface.query` (de LibK, agnóstico al admin mod). Hay **3 integraciones de admin mod en paralelo** que otorgan estos permisos: `lua/ulx/modules/sh/sh_pointshop2.lua` (ULX), `lua/sam/modules/sh_pointshop2.lua` (SAM), `lua/ev_plugins/sv_pointshop2.lua` (Evolve/DarkRP-fork). Si se agrega un permiso nuevo al controller, replicarlo en los 3.

## Sistema de módulos (`ps2/modules/<nombre>/sh_module.lua`)

Cada carpeta es un módulo independiente que se auto-registra con `Pointshop2.RegisterModule(MODULE)`. Campos relevantes de `MODULE`:
- `RestrictGamemodes = {"nombre_gamemode"}` — si está presente, el módulo solo carga cuando `engine.ActiveGamemode()` coincide. Sin este campo, carga siempre.
- `Blueprints` — tipos de item comprables que aporta este módulo (label, clase base de KInventory, ícono, panel creador).
- `Settings.Server` / `Settings.Shared` — settings configurables desde el panel de administración, persistidos en DB.

Módulos de integración por gamemode presentes: `prophunt_integration`, `ttt_integration`, `zs_integration` (Zombie Survival), `thehidden_integration`, `slender_integration` (Stop It Slender!), `slenderprxe_integration`, `guesswho_integration`, `mu_integration` (Murder). Cada uno trae su propio `sv_*hooks.lua` (otorga puntos por eventos del gamemode) y `sh_prevent_visuals.lua` (oculta cosméticos de PS2 que romperían ese gamemode, ej. ocultar un hat que delataría al asesino/slender). **Para integrar un gamemode nuevo, copiar la estructura de uno existente similar** (`zs_integration` o `slender_integration` para "rondas con rol especial").

**Módulos que viven en addons separados de este repo** (mismo mecanismo, instalados aparte): [[../pointshop2-achievements/CLAUDE.md|PointShop2 Achievements]] (logros, hecho a medida para este servidor), [[../pointshop2-texthat/CLAUDE.md|PointShop2 Texthat]] (hat de texto editable, DLC oficial de Kamshak), [[../ps2-gamble-1.3.1/CLAUDE.md|PS2 Gamble]] (tragamonedas, DLC oficial de Kamshak). Los 2 DLC oficiales se enganchan al módulo **"Pointshop 2 DLC"** (no crean uno propio) vía `hook.Add("PS2_ModulesLoaded", ...)` — ver esos CLAUDE.md para el patrón si se agrega otro mini-DLC.

## Personalizaciones de este servidor (no asumir que es upstream sin tocar)

- **`sh_0_pointshop2.lua` — throttle de hooks de alta frecuencia** (commit `f9fe5438`, "Mantenimiento"): `Pointshop2.AddItemHook` aplica throttle a `Think`/`HUDPaint`/`RenderScreenspaceEffects` (~20 ticks/seg en vez de 60-300) porque eran hooks de items ejecutándose sin necesidad a full framerate. Si se agrega un hook de item nuevo de alta frecuencia, replicar este patrón (`_ps2_highfreq` + `_ps2_next_tick`) en vez de dejarlo correr sin límite.
- **`slender_integration/` fue reescrito a medida** (commit `a93950c8`): soporta múltiples Slenders simultáneos (el original asumía uno + un bot), quitó el bot, y agrega recompensas configurables (`MODULE.Settings.Server.RoundWin`: puntos por victoria del Slender, por sobrevivir, por juntar todas las notas). Si algo se rompe en este módulo, no es comportamiento de PS2 original — revisar `sv_slenderhooks.lua` primero.
- **Traducciones/labels en `cl_clientSettings.lua` y `cl_z_DPointshopClientSettings.lua`** fueron editados y parcialmente revertidos (commits `27f7d30a` / `29cc456e`) — si una opción del menú de cliente tiene un texto raro, puede ser intencional de esa traducción, no un bug.
- Se eliminaron del repo archivos de empaquetado del proyecto original (`README.md`, `build.js`, `yarn.lock`, `wercker.yml`, `.gmodignore`, `3rdpartylegalnotices.txt`) — son metadata de build de Kamshak (ver `package.json` con scripts de `scriptfodder-publish`), no afectan el addon en runtime y no hace falta restaurarlos.

## Integración con PAC3

`ps2/shared/sh_pacprotect.lua` engancha `PrePACConfigApply` y `PrePACEditorOpen` ([[../pac3/CLAUDE.md|PAC3]]) para restringir el uso de PAC a quien tenga el permiso `pointshop2 usepac`, si el setting `BasicSettings.LimitPACAccess` está activo. Si PAC3 deja de funcionar para algunos jugadores en este servidor, revisar primero ese setting antes de tocar PAC3.

## Cuidado con `PS` vs `Pointshop2`

[[../ulxcustom/CLAUDE.md|ULXCustom]] (`cc_extras.lua`) trae comandos (`!brag`, `!viewpoints`, `!givepoints`) escritos contra la API del **PointShop 1** clásico (global `PS`, métodos `PS_GetPoints`/`PS_GivePoints`) — no contra `Pointshop2`/`PS2_*` de este addon. Como `PS` no existe en este servidor, esos comandos nunca se registran (es código muerto en ese addon). Si se quiere esa funcionalidad, hay que reescribirla contra `Pointshop2.GetSetting`/`ply.PS2_Wallet`/etc., no asumir que ya funciona.
