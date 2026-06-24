# PointShop2 Gamble — guía para Claude

DLC oficial de **Kamshak** para [[../pointshop2/CLAUDE.md|PointShop2]] (mismo autor/repo upstream `Kamshak/ps2-gamble`): una tragamonedas (slot machine) que apuesta puntos de PointShop2. Mismo patrón de integración que [[../pointshop2-texthat/CLAUDE.md|pointshop2-texthat]]: se inyecta en el módulo **"Pointshop 2 DLC"** vía `hook.Add("PS2_ModulesLoaded", ...)`, no define un módulo propio.

## Estructura

```
lua/ps2/modules/dlc/
  sh_gamble_dlc.lua            # Tablas de probabilidad/multiplicador, montos de apuesta, registro en
                                 # MODULE.Settings.Shared.GamblingSettings (BetMultiplier, GlobalSound)
  sv_GamblingController.lua    # Pointshop2.GamblingController :include(BaseController) — TODA la lógica
                                 # de tirada/RNG/pago vive en servidor, autoritativo.
  cl_GamblingView.lua          # Vista cliente (BaseController/view pattern de LibK)
  cl_DSlotsTab.lua, cl_DSlotsPanel.lua, cl_DSlotRow.lua   # UI de la tragamonedas
  cl_DPointshop2GamblingConfigurator.lua   # Panel de admin para editar GamblingSettings
materials/slotmachine/*.png    # 6 íconos de carrete: bar, lemon, strawberry, cherry, seven, gold (en orden de premio creciente)
sound/slots_win.wav
```

## Probabilidad y pago (`sh_gamble_dlc.lua` + `sv_GamblingController.lua`)

- `Pointshop2.Gambling.CHOICECOUNT = 29`: cada carrete tira un número 1-29, mapeado a un ícono por `GetItemNumberForChance` (rangos acumulativos: 1-2→gold(6), 3-5→seven(5), 6-9→cherry(4), 10-14→strawberry(3), 15-20→lemon(2), 21-29→bar(1)). **El orden de los rangos importa**: van de más raro/mayor pago a más común/menor pago. Si se ajusta la probabilidad de un ícono, hay que correr los demás umbrales, no solo cambiar uno.
- `WinMultiplier = {10, 20, 35, 55, 100, 250}` indexado 1-6 (bar→gold) — paga `bet * multiplicador` solo si **los 3 carretes caen en el mismo ícono**.
- `BetAmounts` se calcula como `{10,50,100,500,1000,5000} * BetMultiplier` (convar de admin) — recalculado en `PS2_OnSettingsUpdate` y al cargar settings en servidor. **Ya se ampliaron los montos localmente** (commit `85bc1613`): el original de Kamshop solo tenía `{10,50,100,1000}`, aquí se agregó `500` y `5000`.
- `spinLogic` siembra el RNG con `os.time() + math.random(os.time())` por carrete y toma la entrada 10/20/30 de cada secuencia — es deliberadamente más lento que un solo `math.random` para decorrelacionar los 3 carretes. **El servidor calcula el resultado completo, el cliente solo anima** — no hay forma de manipular el resultado desde el cliente.
- `GamblingController:simulateSpinning()` es una utilidad de diseño (no se llama en producción): corre 1000×10000 tiradas y promedia el balance para verificar el RTP (return to player) de las tablas de arriba. **Si se cambian `WinMultiplier`, `CHOICECOUNT` o los rangos de `GetItemNumberForChance`, correr esta función a mano en consola** (`Pointshop2.GamblingController:simulateSpinning()`) para confirmar que el casino no queda regalando puntos o robando demasiado.
- `startSpin` valida: saldo suficiente, que la apuesta sea uno de los `BetAmounts` válidos (no un monto arbitrario inventado por el cliente), y un cooldown de 1.6s entre tiradas (`ply.lastSpin`) — todo server-side, no confiar en validación de cliente si se toca este flujo.

## Notas

- Traducción a español parcial de la UI ya aplicada localmente (mismo commit `85bc1613`) — no es el texto original en inglés de Kamshak.
- Si se quiere ajustar el RTP/dificultad del casino para este servidor, los 3 lugares a tocar juntos son: `CHOICECOUNT` + rangos de `GetItemNumberForChance`, `WinMultiplier`, y `amounts` (apuestas) — y volver a correr `simulateSpinning()` después.
