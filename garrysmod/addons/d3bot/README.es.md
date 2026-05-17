# D3bot — Guía completa en español

IA de bots para Garry's Mod, diseñada principalmente para el gamemode **Zombie Survival** de Jetboom. Es un fork de [AzBot](https://github.com/Azurblau/AzBot) con nuevas funciones y correcciones.

![Bots en acción](./media/screenshot1.jpg)

---

## ¿Qué es D3bot?

D3bot agrega bots controlados por IA a tu servidor de Zombie Survival. Los bots zombis persiguen y atacan a los jugadores humanos siguiendo un **navmesh** (malla de navegación) que tú defines para cada mapa. Sin navmesh, los bots no saben moverse.

**Mejoras sobre el AzBot original:**
- Enlaces unidireccionales y exclusivos para zombis rápidos.
- Instrucciones de movimiento más precisas (agacharse, apuntar recto, saltar, trepar).
- Condiciones en nodos (puertas, breakables, props físicos, etc.).
- Comportamiento de salto/abalanzamiento para zombis rápidos y headcrabs.
- Bots supervivientes (humanos IA, en beta).
- Soporte para sub-gamemodes de ZS: Pants Mode, Baby Mode, Classic Mode.
- Soporte para navmeshes automáticos de Source (`nav_generate`).
- Nombres de bots personalizados.
- Formato de navmesh compatible con Git.

---

## Requisitos previos

- Gamemode **Zombie Survival**
- Servidor **multijugador** (los bots ocupan slots de jugador; un servidor local de 32 slots funciona)
- **ULX** y **ULib** (para los comandos del editor de navmesh y administración de bots)
- Un **navmesh** para cada mapa que quieras usar con bots

---

## Instalación

1. Instala [ULX](http://steamcommunity.com/sharedfiles/filedetails/?id=557962280) y [ULib](http://steamcommunity.com/sharedfiles/filedetails/?id=557962238) si aún no los tienes.

2. Descarga `d3bot-addon.zip` desde la [página de releases](https://github.com/Dadido3/D3bot/releases/latest) y descomprímelo en `garrysmod/addons/`. La estructura debe quedar así:
   ```
   garrysmod/addons/d3bot/lua/...
   garrysmod/addons/d3bot/data/...
   ```
   > **Importante:** la carpeta dentro de `addons` debe llamarse exactamente `d3bot` (sin mayúsculas ni otro nombre), de lo contrario no funcionará.

3. Copia los navmeshes incluidos del addon desde:
   ```
   garrysmod/addons/d3bot/data/d3bot/navmesh/map/...
   ```
   hacia:
   ```
   garrysmod/data/d3bot/navmesh/map/...
   ```

4. Ajusta la configuración en `lua/d3bot/sv_config.lua` según tus preferencias (ver sección de configuración más abajo).

5. Reinicia el servidor. ¡Listo!

### Instalación desde Git

Desde la carpeta `garrysmod/addons/` ejecuta:
```bash
git clone https://github.com/Dadido3/D3bot.git d3bot
```
Luego sigue los pasos 3 al 5 de arriba.

---

## Prueba rápida (primer uso)

1. Descarga e instala el mapa [zs_villagehouse.bsp](https://garrysmods.org/download/16130/zs-villagehousezip).
2. Lanza tu servidor con el gamemode Zombie Survival en ese mapa.
3. Si los bots aparecen y te persiguen, todo funciona correctamente.
4. Escribe `!bot viewmesh ^` en el chat para ver el navmesh del mapa.
5. Escribe `!botmod -999` para expulsar todos los bots.

---

## Configuración (`lua/d3bot/sv_config.lua`)

Este archivo controla el comportamiento general de los bots. Los cambios requieren reiniciar el mapa.

| Variable | Valor por defecto | Descripción |
|---|---|---|
| `D3bot.ValveNav` | `true` | Permite usar navmeshes automáticos generados con `nav_generate` |
| `D3bot.ValveNavOverride` | `false` | Si es `true`, prefiere navmeshes automáticos sobre los manuales de D3bot |
| `D3bot.ZombiesPerPlayer` | `0.3` | Cantidad de bots zombi por jugador humano |
| `D3bot.ZombiesPerPlayerMax` | `2.0` | Límite máximo de zombis por jugador |
| `D3bot.ZombiesPerPlayerWave` | `0.20` | Zombis adicionales por jugador por cada wave |
| `D3bot.ZombiesPerMinute` | `0` | Zombis adicionales por minuto |
| `D3bot.ZombiesPerWave` | `0.4` | Zombis adicionales por wave |
| `D3bot.ZombiesCountAddition` | `0` | Offset fijo de cantidad de zombis |
| `D3bot.SurvivorsPerPlayer` | `0` | Bots supervivientes por jugador (solo pre-ronda) |
| `D3bot.SurvivorsEnabled` | `false` | Habilita los bots supervivientes (beta) |
| `D3bot.IsSelfRedeemEnabled` | `false` | Habilita el comando `!human` para redimirse |
| `D3bot.SelfRedeemWaveMax` | `1` | Wave máxima en que se puede usar `!human` |
| `D3bot.StartBonus` | `nil` | Puntos extra para jugadores al inicio de la ronda |
| `D3bot.DisableBotCrows` | `false` | Desactiva que los bots controlen cuervos |
| `D3bot.BotNameFile` | `"fng_usernames"` | Archivo de nombres de bots (ver `lua/d3bot/names/`) |
| `D3bot.UseConsoleBots` | `false` | Usa el método antiguo de spawn de bots (desactiva nombres personalizados) |
| `D3bot.DisableNodeDamage` | `false` | Desactiva el daño por parámetro `DMGPerSecond` en nodos |
| `D3bot.NodeDamageInterval` | `1` | Segundos entre cada tick de daño de nodo |
| `D3bot.BotUpdateDelay` | `1` | Segundos de espera al actualizar bots (join/leave/suicide) |
| `D3bot.FaceTargetOffshootFactor` | `0.2` | Controla la precisión de puntería de los bots; aumenta si "bloquean" al objetivo |
| `D3bot.BotJumpAntichance` | `25` | Reduce la frecuencia de saltos aleatorios de los bots |
| `D3bot.BotDuckAntichance` | `25` | Reduce la frecuencia de agachadas aleatorias |

---

## Comandos de administración

Todos los comandos pueden usarse desde el **chat** con `!bot <comando>` o desde la **consola** con `d3bot <comando>`.

| Comando | Descripción |
|---|---|
| `!botmod <número>` | Ajusta la cantidad de zombis bots. `!botmod 0` = fórmula por defecto, `!botmod -100` = sin bots, `!botmod 100` = llena el servidor (dejando 2 slots libres) |
| `!botmod -999` | Expulsa a todos los bots |
| `!human` | Permite a un jugador zombi redimirse como humano (si está habilitado en config) |
| `!bot viewmesh ^` | Muestra el navmesh del mapa actual |
| `!bot editmesh ^` | Entra al editor de navmesh como jugador |
| `!bot editmeshspec ^` | Entra al editor de navmesh como espectador |
| `!bot savemesh` | Guarda los cambios del navmesh en `garrysmod/data/d3bot/navmesh/map/<mapa>.txt` |
| `!bot reloadmesh` | Descarta los cambios no guardados y recarga el navmesh del disco |
| `!bot setparam <id> <nombre> <valor>` | Establece un parámetro en un nodo o enlace |
| `!bot setmapparam <nombre> <valor>` | Establece un parámetro global para el mapa actual |

> El símbolo `^` representa al propio jugador que ejecuta el comando.

---

## Cómo crear un navmesh

El navmesh es el "mapa de rutas" que los bots siguen. Sin él, los bots no se mueven. Debes crear uno para cada mapa que uses.

### Concepto básico

- **Nodo**: una posición en el mapa. Puede ser un punto (esfera pequeña) o tener un área (caja). Los bots se mueven de nodo en nodo.
- **Enlace**: conexión entre dos nodos. Por defecto es bidireccional.
- Los bots toman la ruta más corta hacia el jugador siguiendo los enlaces.

### Entrar al editor

```
!bot editmesh ^         (como jugador)
!bot editmeshspec ^     (como espectador, recomendado para editar)
```

### Modos de edición

Usa **R** (IN_RELOAD) para cambiar de modo, o las teclas numéricas. Usa **clic izquierdo** (IN_ATTACK) y **clic derecho** (IN_ATTACK2) para las acciones.

| Modo | Clic izq. (IN_ATTACK) | Clic der. (IN_ATTACK2) |
|---|---|---|
| **Crear nodo** | Coloca un nodo donde apuntas | — |
| **Enlazar nodos** | Selecciona primer nodo, luego segundo para enlazarlos | — |
| **Fusionar/Dividir/Extender** | Selecciona nodo a operar | Divide, crea nodo intermedio o extiende |
| **Reposicionar nodos** | Selecciona nodo, luego muévelo | Reposiciona solo en un eje (X, Y o Z) |
| **Redimensionar nodos** | Selecciona nodo | Redimensiona en el eje apuntado |
| **Copiar nodos** | Selecciona nodos | Copia los seleccionados en la dirección que miras |
| **Aplicar/Quitar parámetro** | Aplica el último parámetro usado | Elimina el último parámetro usado |
| **Eliminar** | Elimina el nodo o enlace apuntado | Limpia el área del nodo |

> **Truco:** En el modo Fusionar, seleccionar el mismo nodo dos veces lo elimina.

### Guardar y recargar

```
!bot savemesh       → Guarda el navmesh en disco
!bot reloadmesh     → Descarta cambios (recarga desde disco)
```

> Reinicia el mapa después de guardar el navmesh por primera vez. Los mapas con navmesh al cargar el servidor activan el sistema de bots automáticamente.

### Consejos para crear buenos navmeshes

- Usa **nodos con área** (cajas) para habitaciones y espacios abiertos. Usa **nodos punto** para puertas, intersecciones y pasillos estrechos.
- Cada pasillo, intersección y desnivel debe tener su propio nodo.
- Para escaleras: un nodo en la base y otro en la cima son suficientes.
- Evita nodos detrás de paredes que estén más cerca del centro de un pasillo que los nodos reales; los bots podrían confundirse. Agrega un tercer nodo intermedio si es necesario.
- Los bots van directo al objetivo cuando lo ven; usa el parámetro `See = Disabled` en nodos elevados accesibles solo por rutas específicas.

---

## Parámetros de nodos y enlaces

### Establecer un parámetro

```
!bot setparam <id_nodo> <nombre> <valor>
!bot setparam <id_nodo1>-<id_nodo2> <nombre> <valor>   ← para enlaces
```
Para **eliminar** un parámetro, omite el valor:
```
!bot setparam 1 Jump
```

### Parámetros de nodos

| Parámetro | Valor | Efecto |
|---|---|---|
| `Jump` | `Disabled` | Los bots NO saltan estando en este nodo |
| `Jump` | `Always` | Los bots SIEMPRE saltan estando en este nodo |
| `JumpTo` | `Disabled` | Los bots NO saltan al dirigirse hacia este nodo |
| `JumpTo` | `Always` | Los bots SIEMPRE saltan al dirigirse hacia este nodo |
| `JumpTo` | `Close` | Los bots saltan hacia este nodo solo si están cerca |
| `Duck` | `Disabled` | Los bots NO se agachan estando en este nodo |
| `Duck` | `Always` | Los bots SIEMPRE se agachan estando en este nodo |
| `DuckTo` | `Disabled` | Los bots NO se agachan al dirigirse hacia este nodo |
| `DuckTo` | `Always` | Los bots SIEMPRE se agachan al dirigirse hacia este nodo |
| `DuckTo` | `Close` | Los bots se agachan hacia este nodo solo si están cerca |
| `Climbing` | `Needed` | Solo bots con habilidad de trepar pueden usar este nodo |
| `Wall` | `Suicide` | Los bots se suicidan si no pueden alcanzar este nodo. Úsalo cuando respawnear es la única forma de llegar |
| `Wall` | `Retarget` | Igual que Suicide pero cambia de objetivo en vez de suicidarse |
| `See` | `Disabled` | El bot no va directo al objetivo aunque lo vea (a menos que esté en el mismo nodo). Útil para nodos elevados |
| `Aim` | `Straight` | El bot va en línea recta al siguiente nodo. Útil para agujeros en el suelo o caminos estrechos |
| `AimTo` | `Straight` | El bot va en línea recta hacia este nodo |
| `Cost` | `<número>` | Penalización de pathfinding. Más alto = menos probable que los bots usen este nodo |
| `Condition` | `Unblocked` | El nodo solo se usa si no hay entidades bloqueantes cerca |
| `Condition` | `Blocked` | Lo opuesto: solo se usa si hay entidades bloqueantes cerca (útil en pasarelas rompibles) |
| `Condition` | `MapUnblocked` | Como Unblocked pero excluye objetos usables en barricadas |
| `BlockBeforeWave` | `<número>` | El nodo no se usa hasta que la wave sea mayor o igual al valor |
| `BlockAfterWave` | `<número>` | El nodo no se usa si la wave supera el valor |
| `DMGPerSecond` | `<número>` | Daña a los jugadores humanos en este nodo cada segundo |
| `BotMod` | `<número>` | Ajusta el conteo de zombis cuando un jugador (no bot) pasa por este nodo |
| `MaxHeight` | `<número>` | Impide el paso a bots más altos (en modo agachado) que el valor dado |
| `Ladder` | `NoDismount` | Combinado con `Path = Ladder` en enlace: evita que el bot presione E al salir de la escalera |

### Parámetros de enlaces

| Parámetro | Valor | Efecto |
|---|---|---|
| `Cost` | `<número>` | Penalización de pathfinding para este enlace |
| `Direction` | `Forward` | Solo permite movimiento del nodo 1 al nodo 2 (unidireccional) |
| `Direction` | `Backward` | Solo permite movimiento del nodo 2 al nodo 1 |
| `Pouncing` | `Needed` | Solo zombis con habilidad de saltar/abalanzarse pueden usar este enlace. El bot se abalanza al llegar al primer nodo |
| `CrabPouncing` | `Needed` | Igual que Pouncing, pero solo para headcrabs |
| `Jumping` | `Needed` | Solo bots con salto suficiente pueden usar este enlace. El bot salta justo antes de llegar al nodo destino |
| `Path` | `Ladder` | Marca este enlace como parte de una escalera. El bot presionará E (y saltará) al salir |

---

## Parámetros de mapa

Ajustan la fórmula de bots para el mapa actual:

```
!bot setmapparam <nombre> <valor>
!bot setmapparam <nombre>           ← omitir valor para eliminar
```

| Parámetro | Descripción |
|---|---|
| `BotMod` | Offset fijo al contador de zombis para este mapa |
| `ZPH` | Override del ratio zombis por jugador |
| `ZPHM` | Override del máximo de zombis por jugador |
| `ZPHW` | Override de zombis por (jugador × wave) |
| `ZPM` | Override de zombis por minuto |
| `ZPW` | Override de zombis por wave |
| `SPP` | Bots supervivientes por jugador total (no bot) |
| `SCA` | Offset del contador de bots supervivientes |

---

## Actualizar D3bot

1. Guarda tu `lua/d3bot/sv_config.lua` si lo modificaste.
2. Elimina la carpeta `d3bot` de `addons/`.
3. Instala la nueva versión.
4. Restaura tu `sv_config.lua` guardado (o compara manualmente los cambios, ya que la estructura puede haber cambiado).

---

## Notas adicionales

- Los navmeshes pueden editarse en caliente durante el juego; no necesitas reiniciar para probar cambios.
- Reinicia el mapa después de guardar el navmesh **por primera vez**, ya que los mapas con navmesh al inicio activan el director de bots automáticamente.
- El diagrama [navmesh2.png](./media/navmesh2.png) puede ser útil para entender la estructura de nodos.
- Los bots toman cualquier ruta con tendencia a la más corta.
- Una vez que el bot ve al objetivo, va directo hacia él (a menos que el nodo tenga `See = Disabled`).
- Los enlaces son bidireccionales por defecto.
- Los bots actualizan su ruta aproximadamente cada segundo.

---

## Licencia

El autor aún no ha decidido una licencia formal.

**Permitido:**
- Usar D3bot en tu servidor, aunque acepte donaciones.
- Hacer derivados, siempre que quede claro en el juego que son basados en AzBot/D3bot (por ejemplo en el MotD: "Este bot está basado en AzBot").

**No permitido:**
- Vender D3bot o sus derivados.

---

*Fork de [AzBot](https://github.com/Azurblau/AzBot) por Dadido3. Traducción y guía en español por el servidor.*
