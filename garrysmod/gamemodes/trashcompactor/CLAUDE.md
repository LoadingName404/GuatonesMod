# Trash Compactor — guía para Claude

Gamemode de Workshop (id `495998201`) tipo "monstruo vs. humanos": un jugador es el "Trashman" (cola de turnos en `TRASHMAN_QUEUE_LIST`) y caza al resto. Solo 22 archivos, cambios locales mínimos.

## Cambios locales reales

- **`tc_roundlimit`** (convar nueva, default `0` = desactivado): si es mayor a 0, limita la cantidad de rondas antes de iniciar una votación de mapa — agregado en el commit `03c0841f` ("Intento de arreglar StopItSlender", que de paso tocó varios gamemodes). El resto del diff de ese commit en `init.lua`/`sh_rounds.lua` es solo normalización de fin de línea, no cambios de lógica — no usar ese diff como referencia de qué cambió funcionalmente, solo el `tc_roundlimit`.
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
