# GuatonesMod ActMod

Addon de animaciones/emotes para Garry's Mod (estilo Fortnite/PUBG/TikTok): menú de gestos y bailes, sistema de cámaras/efectos durante la animación, fotos (Actoji), VR y soporte multi-idioma. Incluye además el paquete de animaciones **AM4** y el efecto especial de la animación "Around The World" (cuadrícula bajo los pies).

> El addon tiene cientos de archivos y opciones internas; este README cubre lo que un jugador/admin necesita para usarlo y configurarlo, no cada variable interna del código.

## Cómo abrir el menú

| Acción | Tecla por defecto | ConVar que la controla |
|---|---|---|
| Abrir/cerrar menú de emotes | `H` | `actmod_key_iconmenu` |
| Mantener para menú rápido (hold) | `ALT` izquierdo | `actmod_keyo_h` |
| Slot rápido secundario | `X` | `actmod_keyo_h2` |
| Slots rápidos 1-10 | `1`-`5` (repetidos) | `actmod_keyo_1` … `actmod_keyo_10` |

Las teclas se reconfiguran desde el propio menú (pestaña de opciones); también se pueden cambiar a mano con esas convars (toman el nombre de la tecla, ej. `KEY_H`).

## Comandos de consola

| Comando | Quién | Descripción |
|---|---|---|
| `actmod_menu` | Jugador | Alterna (abre/cierra) el menú de emotes. Es el mismo comando que dispara la tecla por defecto. |
| `actmod_stop` | Jugador | Detiene la animación/emote en curso. |
| `actmod_stop_gesture` | Jugador | Detiene el gesto en curso (sistema de gestos, distinto del de emotes completos). |
| `am4_manim` | Jugador | Abre el menú del paquete de animaciones AM4. |
| `actmod_cl_listoption` | Jugador | Imprime en consola la lista de opciones/convars de configuración disponibles. |
| `actmod_cl_gesture_hud_size` | Jugador | Ajusta el tamaño del HUD de gestos. |
| `actmod_getlog` | Jugador | Abre el visor de logs del addon y solicita el log al servidor (útil para reportar errores). |
| `actmod_resetactoj` | Jugador | Limpia/restablece la caché de fotos (Actoji). |
| `actmod_reloadact` | Host (listen server) | Recarga todas las tablas de animaciones/sonidos del addon (tiene cooldown interno). |

## ConVars de servidor (admin)

Controlan qué puede hacer el addon en tu servidor. Por defecto están todas en modo "permitido".

| ConVar | Valor por defecto | Descripción |
|---|---|---|
| `actmod_sv_enabled` | `1` | Habilita/deshabilita el addon por completo. |
| `actmod_sv_enabled_addef` | `1` | Habilita los efectos visuales extra durante animaciones (ej. la cuadrícula de "Around the World"). |
| `actmod_sv_enabled_addso` | `1` | Habilita los sonidos extra de las animaciones. |
| `actmod_sv_a_move` | `0` | Permite moverse mientras se hace una animación. |
| `actmod_sv_a_crouching` | `0` | Permite agacharse mientras se hace una animación. |
| `actmod_sv_a_ground` | `1` | Exige estar en el suelo para poder animar. |
| `actmod_sv_a_vehicles` | `1` | Permite animar mientras se está en un vehículo. |
| `actmod_sv_a_weapact` | `1` | Permite animaciones que usan el arma equipada. |
| `actmod_sv_soundlevel` | `100` (rango 5-100) | Volumen de los sonidos del addon. |
| `actmod_sv_rangecam` | `100` (rango 10-2000) | Distancia/rango de la cámara durante las animaciones. |
| `actmod_sv_syflex` | `2` (rango 0-3) | Nivel de sincronización/flex del sistema de animación. |
| `actmod_sv_syrhook` | `3` (rango 0-3) | Método de hook usado al recargar (`0` ninguno, `1` `hooks.Call`, `2` `hooks.Add`, `3` ambos). |
| `actmod_sv_avs` | `1` | Habilita el subsistema de "avs" (efectos de cámara/visión durante el emote). |
| `actmod_sv_alowacop` | `0` | Permite una variante adicional de copia/sincronización de animación entre jugadores. |
| `actmod_sv_alowangcl` | `1` | Permite que el cliente controle el ángulo durante la animación. |
| `actmod_sv_alowdsyn` | `1` | Permite la sincronización "d" del sistema de animación. |
| `actmod_sv_showhisyn` | `1` | Muestra indicadores de sincronización entre jugadores. |
| `actmod_sv_ondcklpos` | `0` | Ajusta el bloqueo de posición durante la animación. |
| `actmod_sv_typmovecl` | `1` | Tipo de movimiento permitido al cliente durante la animación. |
| `actmod_sv_shofcl` | `0` | Muestra información de depuración al cliente. |
| `actmod_sv_huddebug` | `0` | Activa el HUD de depuración del addon. |

## ConVars de cliente (preferencias)

La mayoría de las opciones del cliente (idioma, sonido, calidad de efectos, formato del menú, tema, etc.) se gestionan desde la pestaña de **Opciones** del propio menú (`actmod_menu`), que internamente solo guarda/lee estas convars. Las más relevantes si se quieren tocar manualmente:

| ConVar | Descripción |
|---|---|
| `actmod_cl_lang` | Idioma del menú (`en`, `de`, `fp`, `ru`, `tr`, `ch`, etc.). |
| `actmod_cl_sound` / `actmod_cl_soundlevel` | Activa sonido y su volumen. |
| `actmod_cl_q_ef` | Calidad de los efectos visuales (cuadrícula, partículas) durante la animación. |
| `actmod_cl_loop` | Comportamiento de repetición de la animación. |
| `actmod_cl_viewdis` | Distancia de visualización de los efectos. |
| `actmod_cl_thememenu` / `actmod_cl_menuformat` | Tema y formato visual del menú. |
| `actmod_cl_sortemote` | Orden de los emotes en el menú. |
| `actmod_cl_vrjoin` | Habilita la integración con VR. |

## Notas

- El paquete AM4 (`baseanim_am4.lua`) es un menú de animaciones independiente, accesible con `am4_manim` o desde el icono en el menú de escritorio de GMod.
- Si una animación específica produce errores en consola, `actmod_getlog` es la forma más rápida de obtener el log relevante para reportarlo.
