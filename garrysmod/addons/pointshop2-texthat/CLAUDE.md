# PointShop2 Texthat — guía para Claude

DLC oficial de **Kamshak** para [[../pointshop2/CLAUDE.md|PointShop2]] (mismo autor, mismo repo upstream `Kamshak/ps2-texthat`): un hat tipo `text` de PAC3 cuyo contenido el jugador puede editar desde el menú de inventario. Addon chico (8 archivos), con solo ediciones cosméticas locales (textos en español) — no hay reescrituras de lógica como en pointshop2-achievements.

## Cómo se conecta a PointShop2

No define su propio módulo (`sh_module.lua`) — en vez de eso, `lua/ps2/modules/pointshop2/sh_texthat.lua` escucha el hook `PS2_ModulesLoaded` y se inyecta a sí mismo como blueprint dentro del módulo **"Pointshop 2 DLC"** ya existente (`MODULE.Blueprints` += `{label="Text Hat", base="base_texthat", creator="DTextHatCreator"}`). También registra su crédito vía `PS2_PopulateCredits`. Si se agrega otro mini-DLC parecido a este, seguir el mismo patrón (hookear `PS2_ModulesLoaded`, no crear un módulo nuevo) en vez de duplicar infraestructura.

## Estructura

```
lua/kinv/items/pointshop/sh_base_texthat.lua
    # Clase de item (KInventory), hereda de base_hat.
    # - self.saveFields incluye "text" (se persiste).
    # - Cliente: ITEM:Think busca la parte PAC "Hello" dentro del outfit del item (FindPACPart) y le
    #   setea el texto/color cada frame (Pointshop2.AddItemHook("Think", ...) y ("PostDrawOpaqueRenderables", ...)).
    # - UserSetText(text) es RPC: cliente pide cambio -> servidor trunca a 16 chars, guarda, y hace
    #   ClientRPC("SetText", ...) para reflejarlo a todos los clientes que vean al jugador.
    # - generateFromPersistence() construye el outfit PAC del hat en código (grupo "my outfit" con una
    #   parte `text` llamada "Hello") en vez de cargarlo de un archivo .pac — si se necesita cambiar el
    #   aspecto base del hat (fuente, ángulo, posición del texto), es ESTE outfit hardcodeado el que hay que tocar.

lua/ps2/modules/pointshop2/
  sh_texthat.lua                       # El hook de integración descrito arriba.
  texthat/sh_model_texthatpersistence.lua  # DatabaseModel: tabla ps2_texthatpersistence (color, outlineColor,
                                        # rainbow, size) con belongsTo -> Pointshop2.ItemPersistence (onDelete CASCADE).
                                        # Incluye Pointshop2.EasyExport (mixin de PointShop2 para export/import de items).
  texthat/cl_DTextHatCreator.lua        # Panel de creación (al armar el item en el editor de management)
  texthat/cl_DTexthatItemDescription.lua # Panel en el inventario: DTextEntry + botón "Modificar Texto" -> item:UserSetText(...)
  texthat/cl_DTexthatItemIcon.lua, cl_DFormColorPicker.lua, cl_texthatpreview.lua  # Íconos/preview/selector de color
```

## Notas

- El límite de 16 caracteres está duplicado en 2 lugares: `cl_DTexthatItemDescription.lua` (`AllowInput`, solo UX) y `sv` de `sh_base_texthat.lua` (`string.sub(text, 1, 16)`, la validación real). Si se cambia el límite, **cambiarlo en ambos** — el client-side es solo cosmético y no protege de nada.
- Textos de UI (placeholder, tooltip, label del botón) ya fueron traducidos al español localmente (commit `e59d81ea` y posteriores) — no son el texto original de Kamshak, no "corregir" de vuelta a inglés sin querer.
- El outfit PAC base se identifica por el `UniqueID` de grupo `3385648173`, devuelto también por `getOutfitForModel()` — si se edita esa tabla a mano, mantener esos IDs consistentes entre sí.
