# Trash Compactor — guía para Claude

Gamemode de Workshop (id `495998201`) tipo "monstruo vs. humanos": un jugador es el "Trashman" (cola de turnos en `TRASHMAN_QUEUE_LIST`) y caza al resto. Solo 22 archivos, cambios locales mínimos.

## Cambios locales reales

- **`tc_roundlimit` / `tc_timelimit`** (convars, default `0` = desactivado): límite de rondas y de tiempo (minutos) antes de iniciar una votación de mapa vía `CheckLimitsAndMapvote()` en `sh_rounds.lua` — la versión con `tc_roundlimit` sola viene del commit `03c0841f` ("Intento de arreglar StopItSlender", que de paso tocó varios gamemodes); `tc_timelimit` y la reescritura de `CheckLimitsAndMapvote` son del mismo commit `b7f9b503` que agregó límites a [[../melonbomber/CLAUDE.md|MelonBomber]] (y renombró equipos de EFT). **Bug encontrado y arreglado**: ese commit copió el patrón `local ct = ChatText(); ct:Add(...); ct:SendAll()` desde MelonBomber/Murder (que sí definen `ChatText()` en su propio `sv_chattext.lua`) sin traer ese archivo — acá `ChatText` no existe. Al llegar al límite de rondas/tiempo, la llamada tronaba **antes** de llegar al `timer.Simple(5, PMapVote.Start)` y al `return true`, así que `RoundEnd()` nunca salía de `ROUND_ENDED` y el hook `Think` reintentaba cada tick → bucle infinito de error en consola (`attempt to call global 'ChatText'`) con el gamemode congelado y el mapvote sin dispararse nunca. Arreglado reemplazando esas dos llamadas por `PrintMessage(HUD_PRINTTALK, ...)` (mismo patrón que usa el resto del gamemode vía `ChatPrint`/mensajes simples, sin necesitar la infraestructura de `chattext_msg`). No reintroducir `ChatText()` acá sin portar `sv_chattext.lua` completo.
  **Segundo bug relacionado, también arreglado**: incluso con `ChatText()` arreglado, `CheckLimitsAndMapvote()` devolver `true` no hace que `CURRENTROUNDSTATE` avance a `ROUND_STARTING` — `RoundEnd()` retorna antes por el `if CheckLimitsAndMapvote() then return end`, así que el estado se queda en `ROUND_ENDED` para siempre. Como `Update()` (hook `Think`) llama a `RoundEnd()` en cada tick mientras el estado sea `ROUND_ENDED`, y `RoundRestartTimer` nunca se vuelve a mover, el bloque `if (CurTime() >= RoundRestartTimer)` se re-ejecutaba en cada tick: incrementaba `currentRound` de nuevo, volvía a entrar a la rama de límite alcanzado, repetía el `PrintMessage` y agendaba un `timer.Simple(5, PMapVote.Start)` **nuevo** cada vez — de ahí el spam de chat colapsado ("(x1060)") y probablemente cientos de `PMapVote.Start()` encolados hasta que el mapa realmente cambiaba. Arreglado con un flag `mapVoteTriggered` (local a `sh_rounds.lua`, reseteado en `Init()`) que hace que `CheckLimitsAndMapvote()` retorne `true` inmediatamente sin repetir el aviso/timer una vez que ya se disparó. Si se toca este archivo de nuevo, tener en cuenta que `RoundEnd()` sigue re-ejecutándose en bucle mientras se espera el cambio de mapa — cualquier lógica nueva ahí debe ser idempotente o estar detrás de un guard similar.
- **Sin skins por defecto / compatibilidad con PointShop2**: según el commit `d41877fc`, Trash Compactor no trae skins de jugador propias — sin PointShop2 instalado solo se ven "Sempers" (modelo por defecto), y la integración está pensada para no pisar lo que [[../../addons/pointshop2/CLAUDE.md|PointShop2]] le ponga al jugador. Si un jugador se ve con el modelo equivocado, primero revisar PointShop2, no este gamemode.

## Estructura

```
gamemode/
  init.lua       # Bootstrap, PROP_LIST (props a respawnear a fin de ronda), cola del Trashman
  sh_rounds.lua   # Control de rondas + tc_roundlimit
  config.lua      # GM.Config
```

## Convención al modificar

Es contenido de Workshop con muy poco tocado — antes de asumir que algo es "como viene", confirmar contra los 2 cambios reales de arriba (`tc_roundlimit` y la compatibilidad de skins con PointShop2); todo lo demás es el gamemode original.
