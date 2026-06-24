# Murder — guía para Claude

Gamemode clásico "Murder": un asesino secreto con cuchillo entre bystanders desarmados, hasta que alguien encuentra el revólver. Cambios locales menores (posición de brazos/holdtype del cuchillo y manos, commit `886bfdd7`; cambios de voice chat compartidos con otros gamemodes).

## Integración con PointShop2 — vive en otro addon, no acá

[[../../addons/scripts/CLAUDE.md|scripts]] (`gamemode_scripts/murder/sv_mu_ps2_identity.lua`) sobreescribe `GM.BystanderNameParts`/`SetBystanderName` (definido en `gamemode/sv_bystandername.lua`, lista militar tipo "Alfa, Bravo, Charlie...") y el modelo del asesino con el nombre/modelo de PointShop2 de un jugador al azar ("donante"), para que el asesino pueda parecer cualquier jugador conectado en vez de un bystander genérico. Si el nombre/modelo del murderer no coincide con lo esperado, **revisar ese archivo del addon `scripts`, no `sv_bystandername.lua` de acá** — este archivo sigue intacto, solo se le pisa el resultado después.

## Núcleo del gamemode

- `sv_murderer.lua` / `cl_murderer.lua`: estado de quién es el asesino (`PlayerMeta:SetMurderer`/`GetMurderer`, con revelado tras morir vía `SetMurdererRevealed`), `GM:MurdererThink`.
- `sv_loot.lua` / `entities/entities/mu_loot/`: el botín (incluye el revólver) que aparece en puntos del mapa.
- `sv_tker.lua`: penalización por matar al equipo equivocado (team-killing — bystander matando bystander).
- `weightedrandom.lua`: utilidad de selección aleatoria ponderada — mismo patrón que [[../youtoucheditlast/CLAUDE.md|You Touched it Last]] (autores distintos, implementación equivalente; no son el mismo archivo compartido).
- `entities/entities/ttt_traitor_button/`: idéntico al de [[../terrortown/CLAUDE.md|Trouble in Terrorist Town]] — viene duplicado en ambos gamemodes porque ciertos mapas (compartidos entre TTT y Murder) usan esa entidad para mecanismos de mapa (puertas/trampas), no porque Murder dependa de TTT.

## Convención al modificar

Para cambios de identidad/nombre del asesino relacionados con PointShop2, editar siempre en `addons/scripts/.../murder/sv_mu_ps2_identity.lua`, nunca en `sv_bystandername.lua` de este gamemode (se perdería al actualizar o reinstalar PointShop2/scripts).
