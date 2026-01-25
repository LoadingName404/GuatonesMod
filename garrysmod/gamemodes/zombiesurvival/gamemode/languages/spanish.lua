--[[
English is the standard language that you should base your ID's off of.
If something isn't found in your language file then it will fall back to English.

Valid languages (from gmod's menu): bg cs da de el en en-PT es-ES et fi fr ga-IE he hr hu it ja ko lt nl no pl pt-BR pt-PT ru sk sv-SE th tr uk vi zh-CN zh-TW
You MUST use one of the above when using translate.AddLanguage
]]

--[[
RULES FOR TRANSLATORS!!
* Only translate formally. Do not translate with slang, improper grammar, spelling, etc.
* Do not translate proper things. For example, do not translate Zombie Survival (the name of the game). Do translate "survive the zombies".
  For names of weapons, you would translate only the "Handgun" part of 'Peashooter' Handgun (and the quotes if your language doesn't use ' as quotes)
  For names of classes, you would translate Bloated Zombie to whatever the word for Bloated and Zombie are. But you wouldn't translate Pukepus or Bonemesh.
* Comment out things that you have not yet translated in your language file.
  It will then fall back to this file instead of potentially using out of date wording in yours.
]]

translate.AddLanguage("es-ES", "Spanish")

-- Various gamemode stuff
LANGUAGE.minute_points_added	           = "No has recibido daño en un minuto! Se han añadido %d puntos."
LANGUAGE.infliction_reached_class_unlocked = "¡Se ha alcanzado un %d%% de infección! %s desbloqueado!"
LANGUAGE.infliction_reached                = "%d%% de los humanos han muerto!"
LANGUAGE.x_unlocked = "%s desbloqueado!"
LANGUAGE.disconnect_killed = "%s se desconectó asesinado por %s."
LANGUAGE.nail_removed_by = "%s sacó un clavo perteneciente a %s."
LANGUAGE.banned_for_life_warning = "Está suspendido de por vida por lo que no se puede comprar nada!"
LANGUAGE.need_to_be_near_arsenal_crate = "Debes estar cerca de una Caja de Arsenal para poder comprar!"
LANGUAGE.need_to_be_near_remantler = "¡Debes estar cerca de un Remantler!"
LANGUAGE.cant_purchase_right_now = "No puedes comprar nada en este momento"
LANGUAGE.dont_have_enough_points = "No tienes suficientes puntos"
LANGUAGE.need_to_have_enough_scrap = "No tienes suficiente chatarra."
LANGUAGE.cannot_dismantle = "No puedes desmontar este objeto."
LANGUAGE.prepare_yourself = "Prepárate..."
LANGUAGE.purchased_x_for_y_points = "Compraste %s por %d puntos!"
LANGUAGE.give_time_before_suicide = "Dale tiempo a los demás para aparecer antes de suicidarte."
LANGUAGE.no_spare_ammo_to_give = "No hay munición de reserva para dar!"
LANGUAGE.no_person_in_range = "No hay persona en rango!"
LANGUAGE.that_life = "Esa vida..."
LANGUAGE.x_damage_to_barricades = "%d daño a barricadas"
LANGUAGE.x_damage_to_humans = "%d daño a los humanos"
LANGUAGE.x_brains_eaten = "%d cerebros devorados"

LANGUAGE.press_jump_to_free_roam					= "Presiona SALTAR para explorar libremente."
LANGUAGE.press_rmb_to_cycle_targets					= "Presiona RMB para cambiar de objetivo."
LANGUAGE.press_lmb_to_spawn_on_them					= "Presiona LMB para aparecer sobre ellos."
LANGUAGE.press_lmb_to_spawn							= "Presiona LMB para aparecer aleatoriamente."
LANGUAGE.press_reload_to_spawn_far					= "Presiona RECARGAR para aparecer lejos de los supervivientes."
LANGUAGE.press_alt_nest_menu						= "Presiona ALT para abrir el menú de nidos/aparecer sobre los esbirros."
LANGUAGE.press_reload_to_spawn_at_normal_point		= "Presiona RECARGAR para aparecer en un punto de aparición normal."
LANGUAGE.press_walk_to_spawn_as_x					= "Presiona %s para aparecer como %s"
LANGUAGE.press_rmb_to_spawn_close					= "Presiona RMB para aparecer cerca de los supervivientes."
LANGUAGE.press_left_and_right_to_cycle_targets		= "Presiona IZQUIERDA y DERECHA para cambiar de objetivo."

LANGUAGE.observing_x  = "Observando %s (%d)"
LANGUAGE.waiting_for_next_wave = "Esperando a que comience la siguiente oleada..."
LANGUAGE.impossible = "Imposible"
LANGUAGE.trying_to_put_nails_in_glass = "Tratar de poner clavos en vidrio es una tontería"
LANGUAGE.boss_class_select  = "Serás %s la próxima vez que seas un Zombie Jefe"
LANGUAGE.person_has_weapon = "Ya tienen esa arma."
LANGUAGE.cant_do_that_in_classic_mode = "No puedes hacer eso en Classic Mode."
LANGUAGE.cant_use_x_in_classic_mode   = "No se puede usar %s en Classic Mode."
LANGUAGE.cant_use_x_in_zombie_escape   = "No se puede usar %s en Zombie Escape."
LANGUAGE.no_class_switch_in_this_mode = "El modo actual no permite cambiar de clase."
LANGUAGE.zombie_escape	= "Zombie Escape!"
LANGUAGE.nothing_for_this_ammo = "No tienes nada que use este tipo de munición."
LANGUAGE.you_decide_to_leave_some = "Decides dejar algo para tu equipo."
LANGUAGE.you_cant_purchase_now = "No puedes comprar artículos en este momento."
LANGUAGE.no_ammo_here	= "No hay munición aquí en este momento."
LANGUAGE.you_redeemed	= "Resucitaste!"
LANGUAGE.kill_the_last_human = "¡Mata al último humano!"
LANGUAGE.kick_the_last_human = "¡Patea al último humano!"
LANGUAGE.you_are_the_last_human = "¡Eres el último humano!"
LANGUAGE.x_zombies_out_to_get_you = "¡%d ZOMBIES VIENEN POR TI!"
LANGUAGE.x_pants_out_to_get_you	= "¡%d PANTALONES VIENEN POR TI!"
LANGUAGE.you_have_died	 = "Estás muerto."
LANGUAGE.you_were_killed_by_x	= "Fuiste asesinado por %s"
LANGUAGE.you_were_kicked_by_x	= "Recibiste una patada en las canillas por %s"
LANGUAGE.arsenal_upgraded = "Arsenal Mejorado"
LANGUAGE.final_wave = "LA ULTIMA OLEADA HA COMENZADO!"
LANGUAGE.final_wave_sub = "¡Todas las clases se han desbloqueado y la oportunidad de resurrección ha llegado a su fin!"
LANGUAGE.wave_x_has_begun   = "Oleada %d ha comenzado!"
LANGUAGE.x_unlocked = " %s desbloqueado!"
LANGUAGE.wave_x_is_over	= "Oleada %d ha terminado!"
LANGUAGE.wave_x_is_over_sub = "Los no muertos han dejado de levantarse."
LANGUAGE.you_are_x	= "Eres %s!"
LANGUAGE.x_has_risen_as_y   = "%s ha vuelto como %s!"
LANGUAGE.x_has_risen		= "¡Apareció un zombie jefe!"
LANGUAGE.cant_use_worth_anymore = "No se puede utilizar el Worth Menu nunca más!"
LANGUAGE.class_not_unlocked_will_be_unlocked_x = "Esa clase aún no está desbloqueada. Se desbloqueará al inicio de la oleada %d."
LANGUAGE.you_are_already_a_x = "Ya eres un %s."
LANGUAGE.you_will_spawn_as_a_x	= "Apareceras como %s."
LANGUAGE.crafting_successful = "Creado exitosamente!"
LANGUAGE.x_crafted_y     = "%s creado %s."
LANGUAGE.escape_from_the_zombies = "Escapa de los zombies!"
LANGUAGE.too_close_to_another_nail = "Demasiado cerca de otro clavo."
LANGUAGE.object_too_damaged_to_be_used = "Ese objeto está demasiado dañado para seguir usándose."
LANGUAGE.thanks_for_being_a_fan_of_zs = "Gracias por ser fan de Zombie Survival!"
LANGUAGE.cant_remove_nails_of_superior_player = "No puedes quitar los clavos de un jugador con la habilidad de experto en barricadas porque tú no tienes la habilidad."
LANGUAGE.x_turned_on_noclip	= "%s activó noclip."
LANGUAGE.x_turned_off_noclip	= "%s desactivó noclip."
LANGUAGE.unlocked_on_wave_x = "Se debloquea en la oleada %d"
LANGUAGE.brains_eaten_x = "Cerebros devorados: %s"
LANGUAGE.points_x	= "Puntos: %s"
LANGUAGE.next_wave_in_x = "Siguiente oleada en %s"
LANGUAGE.wave_ends_in_x = "La oleada acaba en %s"
LANGUAGE.wave_x_of_y	= "Oleada %d de %d"
LANGUAGE.round_x_of_y	= "Ronda %d de %d"
LANGUAGE.zombie_invasion_in_x = "Invasión zombie en %s"
LANGUAGE.intermission	= "Pausa"
LANGUAGE.press_f2_for_the_points_shop = "Pulsa F2 para abrir la Tienda de Puntos!"
LANGUAGE.breath	= "Oxígeno"
LANGUAGE.zombie_volunteers  = "Zombies Voluntarios"
LANGUAGE.x_will_be_y_soon							= "%s pronto se convertirá en %s!"
LANGUAGE.you_will_be_x_soon							= "¡Pronto te convertirás en %s!"
LANGUAGE.x_discount_for_buying_between_waves		= "%d%% de descuento por comprar entre oleadas!"
LANGUAGE.number_of_initial_zombies_this_game = "Zombies iniciales en esta partida (%d%%): %d"
LANGUAGE.humans_closest_to_spawns_are_zombies		= "Los humanos más cercanos al punto de aparición de los zombies se convertirán en uno de ellos."
LANGUAGE.waiting_for_players = "Esperando jugadores..."
LANGUAGE.requires_x_people = "Requiere %d personas"
LANGUAGE.packing_others_object = "Empaquetando el objeto de otra persona"
LANGUAGE.packing = "Empaquetando"
LANGUAGE.ze_humans_are_frozen_until_x = "Los humanos serán descongelados %d segundos antes de que comience la ronda."
LANGUAGE.loading = "Cargando..."
LANGUAGE.next_round_in_x = "Proxima ronda en: %s"
LANGUAGE.warning	= "Aviso!"
LANGUAGE.ok_and_no_reminder	= "OK y no volver a mostrar este mensaje."
LANGUAGE.classic_mode_warning = "Este servidor está funcionando en el modo clásico de Zombie Survival.\nClassic Mode es un modo que altera considerablemente la jugabilidad. Cosas que han cambiado:\n* No hay opción para seleccionar clases de zombies. Todos utilizan la clase de Zombie Clásico.\n* No hay herramientas de barricada, como clavos o torretas.\n* Oleadas más rápidas, pero en mayor cantidad.\n\nEsto NO es el Zombie Survival original!\n\n-- Los servidores que ejecuten el modo clásico mostrarán CLASSIC MODE en la esquina inferior izquierda de la pantalla. --"
LANGUAGE.classic_mode	= "CLASSIC MODE"
LANGUAGE.resist_x = "Resistir: %d%%"
LANGUAGE.right_click_to_hammer_nail	= "Haz clic derecho para clavar un clavo."
LANGUAGE.nails_x	= "Clavos: %d"
LANGUAGE.resupply_box	= "Caja de Reabastecimiento"
LANGUAGE.purchase_now = "Comprar ahora!"
LANGUAGE.integrity_x = "Integridad: %d%%"
LANGUAGE.empty = "VACÍO"
LANGUAGE.manual_control	= "CONTROL MANUAL"
LANGUAGE.arsenal_crate = "Caja de Arsenal"
LANGUAGE.not_enough_room_for_a_nest = "¡No hay suficiente espacio aquí para un nido!"
LANGUAGE.too_close_to_another_nest	= "¡Estás demasiado cerca de otro nido!"
LANGUAGE.nest_created	= "¡Nido creado! Termina de construirlo para habilitar la aparición aquí."
LANGUAGE.nest_built_by_x	= "Un nido de Flesh Creeper ha sido construido por %s y ahora es un punto de aparición."
LANGUAGE.nest_destroyed	= "Un nido de Flesh Creeper ha sido destruido."
LANGUAGE.wait_x_seconds_before_making_a_new_nest	= "Debes esperar %d segundos más antes de crear un nuevo nido."
LANGUAGE.too_close_to_a_human	= "¡Demasiado cerca de un humano!"
LANGUAGE.too_close_to_a_spawn	= "¡Demasiado cerca de un punto de aparición zombie"
LANGUAGE.too_close_to_uncorrupt	= "¡Demasiado cerca de un Sigil no corrupto!"
LANGUAGE.x_has_built_this_nest_and_is_still_around	= "%s construyó este nido y aún se encuentra cerca, por lo que no puedes demolerlo."
LANGUAGE.no_other_nests	= "No puedes destruir un nido si solo queda uno."
LANGUAGE.there_are_too_many_nests	= "¡Hay demasiados nidos, así que no puedes construir más!"
LANGUAGE.you_have_made_too_many_nests	= "Ya has creado suficientes nidos. Demuele uno y vuelve a intentarlo."
LANGUAGE.no_free_channel	= "¡Interferencia de radio debido a que ya hay demasiadas colocadas!"
LANGUAGE.tier_x_items_unlock_at_wave_y	= "Los objetos de Nivel %d se desbloquean en la oleada %d."
LANGUAGE.tier_x_items	= "Objetos de Nivel %d"
LANGUAGE.humans_furthest_from_sigils_are_zombies	= "Los humanos más alejados de un Sigil comenzarán como zombis."
LANGUAGE.out_of_stock	= "¡Ese objeto está agotado!"
LANGUAGE.obtained_x_y_ammo							= "Has obtenido %d de munición de %s."
LANGUAGE.gave_x_y_ammo_to_z							= "Has entregado %d de munición de %s a %s."
LANGUAGE.obtained_x_y_ammo_from_z					= "Has obtenido %d de munición de %s de %s."
LANGUAGE.healed_x_by_y								= "%s te curó %d de vida."
LANGUAGE.healed_x_for_y								= "Curaste a %s por %d de vida."
LANGUAGE.buffed_x_with_y							= "%s te otorgó una mejora con %s."
LANGUAGE.buffed_x_with_a_y							= "Has mejorado a %s con %s."
LANGUAGE.removed_your_nail							= "%s quitó uno de tus clavos."
LANGUAGE.giving_items_to							= "Entregando objetos a %s"
LANGUAGE.weapon_remantler							= "Desmantelador de armas"
LANGUAGE.remantle_success							= "Arma Desmantelada:"
LANGUAGE.remantle_used								= "%d de chatarra ha sido creada en tu desmantelador."
LANGUAGE.remantle_cannot							= "Ya tienes un arma mejorada de este tipo."
LANGUAGE.teleporting_to_sigil						= "Teletransportándote al Sigil %s"
LANGUAGE.press_shift_to_cancel						= "Pulsa SHIFT para cancelar"
LANGUAGE.point_at_a_sigil_to_choose_destination		= "Apunta a otro Sigil para elegir el destino."
LANGUAGE.frail_healdart_warning						= "Curación bloqueada porque %s tiene el DEBUFF: FRAIL."
LANGUAGE.obtained_a_inv								= "%s añadido al inventario"
LANGUAGE.you_already_have_this_trinket				= "Ya tienes este amuleto en tu inventario."
LANGUAGE.they_already_have_this_trinket				= "Ya tienen este amuleto en su inventario."
LANGUAGE.you_cannot_carry_more_comps				= "No puedes llevar más componentes de fabricación."
LANGUAGE.they_cannot_carry_more_comps				= "No pueden llevar más componentes de fabricación."
LANGUAGE.obtained_inv_item_from_z					= "Has obtenido %s de %s y se ha añadido al inventario."
LANGUAGE.deployable_lost							= "Tu %s se ha perdido."
LANGUAGE.deployable_claimed							= "Has reclamado un %s."
LANGUAGE.trinket_consumed							= "Tu %s ha sido consumido y activado."
LANGUAGE.ran_out_of_ammo						 	= "Tu %s se ha quedado sin munición."
LANGUAGE.trinket_recharged							= "Tu %s se ha recargado y está listo para usarse nuevamente."
LANGUAGE.evolves_in_to_x_on_wave_y					= "Evoluciona a %s en la oleada %d."

-- Exit point objectives
LANGUAGE.exit_destroyed = "¡Los No-Muertos han destruido una salida!"
LANGUAGE.exit_destroyed_only_one_remain_h = "¡Queda el último! Si cae, no habrá ninguna esperanza de sobrevivir"
LANGUAGE.exit_destroyed_only_one_remain_z = "¡Solo queda uno!"
LANGUAGE.exit_destroyed_x_remain            = "%d salidas restantes."
LANGUAGE.last_exit_destroyed_all_is_lost = "Los zombies destruyeron la última salida."
LANGUAGE.last_exit_destroyed_all_is_lost2 = "No hay forma de sobrevivir."

-- Sigils point objectives
LANGUAGE.sigil										= "Sigil de la Cordura"
LANGUAGE.sigil_destroyed							= "Un Sigil de la Cordura ha sido destruido. ¡Los no-muertos se fortalecen!"
LANGUAGE.sigil_corrupted							= "Un Sigil de Cordura ha sido corrompido. Los No-muertos se hacen más resistentes."
LANGUAGE.sigil_corrupted_last						= "¡El último Sigil de la Cordura ha sido alterado! ¡Los No-muertos se vuelven extremadamente resistentes!"
LANGUAGE.sigil_uncorrupted							= "Un Sigil de Cordura ha permanecido incorrupto, los No-muertos se han debilitado!"
LANGUAGE.sigil_destroyed_only_one_remain_h		= "¡El último Sigil de Cordura permanece en pie!"
LANGUAGE.sigil_destroyed_only_one_remain_z			= "¡Solo queda un Sigil de Cordura!"
LANGUAGE.sigil_destroyed_x_remain					= "%d restantes."
LANGUAGE.sigil_corrupted_x_remain					= "%d permanece inalterado."
LANGUAGE.last_sigil_destroyed_all_is_lost		= "Los no-muertos han destruido el último Sigil de la Cordura…"
LANGUAGE.last_sigil_destroyed_all_is_lost2			= "¡Hora de morir!"
LANGUAGE.prop_obj_exit_h							= "Escapa!"
LANGUAGE.prop_obj_exit_z							= "Detenlos!"
LANGUAGE.x_sigils_appeared							= "%d Sigils de Cordura han aparecido. Los humanos pueden teletransportarse a través de ellos."
LANGUAGE.has_survived								= "sobrevivió!"

-- Skill system messages
LANGUAGE.unspent_skill_points_press_x				= "Tienes puntos de habilidad sin gastar. Presiona %q para desbloquear nuevas habilidades."
LANGUAGE.x_requires_a_skill_you_dont_have			= "%s requiere una habilidad que no tienes!"
LANGUAGE.you_ascended_to_level_x					= "¡Has ascendido al nivel %d!"
LANGUAGE.you_have_remorted_now_rl_x					= "¡Has renacido y ascendido al nivel de renacimiento %d!"
LANGUAGE.you_now_have_x_extra_sp					= "¡Ahora tienes %d puntos de habilidad extra!"
LANGUAGE.x_has_remorted_to_rl_y						= "%s ha renacido y alcanzado el nivel de renacimiento %d!"
LANGUAGE.you_have_reset_all							= "Todas tus habilidades, XP y puntos de habilidad han sido restablecidos."

-- Message beacon messages
LANGUAGE.message_beacon_1 = "Reúnanse aquí"
LANGUAGE.message_beacon_2 = "Necesitamos defensa aquí"
LANGUAGE.message_beacon_3 = "Necesitamos torretas aquí"
LANGUAGE.message_beacon_4 = "Necesitamos Cajas de Arsenal aquí"
LANGUAGE.message_beacon_5 = "Necesitamos médicos aquí"
LANGUAGE.message_beacon_6 = "Caja de municiones aquí"
LANGUAGE.message_beacon_7 = "Caja de Arsenal aquí"
LANGUAGE.message_beacon_8 = "Necesitamos campos de fuerza aquí"
LANGUAGE.message_beacon_9 = "Necesitamos explosivos aquí"
LANGUAGE.message_beacon_10 = "¡Los zombies vienen de aquí!"
LANGUAGE.message_beacon_11 = "¡No entres!"
LANGUAGE.message_beacon_12 = "¡No salgas!"
LANGUAGE.message_beacon_13 = "Defiendan esta zona"
LANGUAGE.message_beacon_14 = "¡Defiendan este lugar!"
LANGUAGE.message_beacon_15 = "¡Médicos aquí!"
LANGUAGE.message_beacon_16 = "Compra en mi caja"
LANGUAGE.message_beacon_17 = "¡Barricada aquí!"
LANGUAGE.message_beacon_18 = "¡No pongas barricadas aquí!"
LANGUAGE.message_beacon_19 = "¡No dejes que los zombies entren aquí!"
LANGUAGE.message_beacon_20 = "¡Esto va a colapsar!"
LANGUAGE.message_beacon_21 = "¡Este lugar es muy peligroso!"
LANGUAGE.message_beacon_22 = "¡Cuidado con el veneno!"
LANGUAGE.message_beacon_23 = "¡Los zombies están abriéndose paso aquí!"
LANGUAGE.message_beacon_24 = "¡Los zombies están llegando! ¡Construye una barricada!"
LANGUAGE.message_beacon_25 = "Plan B aquí"

-- Class names
LANGUAGE.class_zombie								= "Zombie"
LANGUAGE.class_zombie_gore_blaster					= "Zombie Eviscerador"
LANGUAGE.class_poison_zombie						= "Zombie Venenoso"
LANGUAGE.class_wild_poison_zombie					= "Zombie Salvaje Envenenado"
LANGUAGE.class_fast_zombie							= "Zombie Veloz"
LANGUAGE.class_fast_zombie_slingshot				= "Zombie Proyectil"
LANGUAGE.class_bloated_zombie						= "Zombie Hinchado"
LANGUAGE.class_vile_bloated_zombie					= "Zombie de Bilis"
LANGUAGE.class_classic_zombie						= "Zombie Clásico"
LANGUAGE.class_super_zombie							= "Super Zombie"
LANGUAGE.class_fresh_dead							= "Muerto Fresco"
LANGUAGE.class_recent_dead							= "Recién Muerto"
LANGUAGE.class_agile_dead							= "Muerto Ágil"
LANGUAGE.class_ghoul								= "Ghoul"
LANGUAGE.class_chilled_ghoul						= "Ghoul Gélido"
LANGUAGE.class_elderghoul							= "Ghoul Venerable"
LANGUAGE.class_noxiousghoul							= "Ghoul Nocivo"
LANGUAGE.class_headcrab								= "Headcrab"
LANGUAGE.class_fast_headcrab						= "Headcrab Veloz"
LANGUAGE.class_bloodsucker_headcrab					= "Headcrab Sanguijuela"
LANGUAGE.class_poison_headcrab						= "Headcrab Venenoso"
LANGUAGE.class_barbed_headcrab						= "Headcrab Espinoso"
LANGUAGE.class_the_tickle_monster					= "El Monstruo de las Cosquillas"
LANGUAGE.class_nightmare							= "Pesadilla"
LANGUAGE.class_ancient_nightmare					= "Pesadilla Ancestral"
LANGUAGE.class_devourer								= "Devorador"
LANGUAGE.class_pukepus								= "Pukepus"
LANGUAGE.class_bonemesh								= "Bonemesh"
LANGUAGE.class_crow									= "Cuervo"
LANGUAGE.class_wilowisp								= "Fuego Fatuo"
LANGUAGE.class_coolwisp								= "Llama Fría"
LANGUAGE.class_zombie_torso							= "Torso de Zombie"
LANGUAGE.class_zombie_legs							= "Piernas de Zombie"
LANGUAGE.class_wraith								= "Errante"
LANGUAGE.class_tormented_wraith						= "Errante Tormentado"
LANGUAGE.class_fast_zombie_legs						= "Piernas de Zombie Veloz"
LANGUAGE.class_fast_zombie_torso					= "Torso de Zombie Veloz"
LANGUAGE.class_fast_zombie_torso_slingshot			= "Torso de Zombie Proyectil"
LANGUAGE.class_chem_burster							= "Químico Explosivo"
LANGUAGE.class_shade								= "Fantasma"
LANGUAGE.class_frostshade							= "Fantasma Gélido"
LANGUAGE.class_butcher								= "Carnicero"
LANGUAGE.class_gravedigger							= "Sepulturero"
LANGUAGE.class_flesh_creeper						= "Flesh Creeper"
LANGUAGE.class_gore_child							= "Bebe Macabro"
LANGUAGE.class_giga_gore_child						= "Bebe Macabro Gigante"
LANGUAGE.class_shadow_gore_child					= "Infante Sombrío"
LANGUAGE.class_giga_shadow_child					= "Infante Sombrío Gigante"
LANGUAGE.class_asskicker							= "Ass Kicker"
LANGUAGE.class_shitslapper							= "Shit Slapper"
LANGUAGE.class_doomcrab								= "Doomcrab"
LANGUAGE.class_red_marrow							= "Red Marrow"
LANGUAGE.class_skeletal_walker						= "Caminante Esquelético"
LANGUAGE.class_skeletal_shambler					= "Deambulador Esquelético"
LANGUAGE.class_skeletal_lurker						= "Acechador Esquelético"
LANGUAGE.class_shadow_lurker						= "Acechador Sombrío"
LANGUAGE.class_shadow_walker						= "Caminante Sombrío"
LANGUAGE.class_frigid_revenant						= "Revenant Helado"
LANGUAGE.class_initial_dead							= "Primer Muerto"
LANGUAGE.class_lacerator							= "Lacerator"
LANGUAGE.class_lacerator_charging					= "Charger"
LANGUAGE.class_eradicator							= "Erradicator"
LANGUAGE.class_howler								= "Aullador"
LANGUAGE.class_extinctioncrab						= "Extinctioncrab"

-- Class descriptions
LANGUAGE.description_zombie							= "El zombie básico es muy resistente y tiene garras poderosas.\nEs difícil de abatir, especialmente si no le disparas en la cabeza."
LANGUAGE.description_zombie_gore_blaster			= "Los zombies evisceradores esparcen vísceras en todas direcciones al morir, lo que puede causar daño leve.\nSus garras también pueden provocar sangrado."
LANGUAGE.description_poison_zombie					= "Este zombie mutado no solo es extremadamente resistente, sino que también tiene una fuerza anormal.\nSu cuerpo es altamente tóxico e incluso puede arrancarse y lanzar su propia carne contra enemigos lejanos."
LANGUAGE.description_wild_poison_zombie				= "Una mutación errática del zombie venenoso, lo que lo hace más fuerte y resistente.\nSu lanzamiento de carne es mucho más caótico y letal."
LANGUAGE.description_fast_zombie					= "Este cadáver huesudo es mucho más rápido que otros zombies.\nNo representan una gran amenaza por sí solos, pero pueden escalar casi cualquier área con sus afiladas garras.\nAdemás, no tienen problemas para cazar humanos débiles o heridos."
LANGUAGE.description_fast_zombie_slingshot			= "Un Zombie Veloz anormal con un poderoso salto.\nLa fuerza es tan grande que destruye su parte inferior, lanzando el resto de su cuerpo a una velocidad increíble.\nEl impacto deja a los humanos incapacitados por un tiempo."
LANGUAGE.description_bloated_zombie					= "Su cuerpo está compuesto de químicos tóxicos volátiles.\nAunque se mueven más lento, pueden soportar más daño."
LANGUAGE.description_vile_bloated_zombie			= "Su cuerpo contiene químicos tóxicos volátiles que pueden vomitar a distancia.\nSon un poco más rápidos que los zombies hinchados normales, pero menos resistentes."
LANGUAGE.description_fresh_dead						= "Estos son zombies que han resucitado recientemente.\nSon menos duraderos y fuertes que los zombies podridos, pero compensan con velocidad."
LANGUAGE.description_agile_dead						= "Estos son zombies que han vuelto a la vida recientemente.\nEsta mutación les permite trepar a cambio de ser extremadamente frágiles."
LANGUAGE.description_ghoul							= "Este zombie tiene carne altamente tóxica.\nEs un poco más débil que otros zombies, pero compensa con ataques debilitantes.\nSus garras pueden debilitar a un humano por un corto tiempo, haciéndolo más vulnerable a otros ataques, y puede lanzar baba que los ralentiza."
LANGUAGE.description_chilled_ghoul					= "Este zombie tiene carne extremadamente fría.\nEs un poco más débil que otros zombies, pero compensa con ataques debilitantes."
LANGUAGE.description_frigid_revenant				= "Un esqueleto oscuro con un corazón helado.\nDerivado del Ghoul Gélido y con la misma resistencia a ataques cuerpo a cuerpo del Caminante Sombrío.\nPuede congelar y cegar con sus ataques."
LANGUAGE.description_elderghoul						= "Un Ghoul envejecido con un cuerpo altamente venenoso, capaz de lanzar partes de sí mismo a víctimas lejanas.\nSu cuerpo frágil libera veneno contra atacantes cuando es dañado."
LANGUAGE.description_noxiousghoul					= "Un Ghoul muy envejecido con baba virulenta fusionada a su cuerpo.\nSus proyectiles ralentizan y debilitan a sus víctimas, y su cuerpo expulsa veneno al ser golpeado."
LANGUAGE.description_headcrab						= "Los Headcrabs fueron los causantes de la infección inicial.\nNadie sabe realmente de dónde vinieron.\nSu método de ataque es lanzarse con sus afiladas mandíbulas de su abdomen."
LANGUAGE.description_fast_headcrab					= "El headcrab macho es considerablemente más rápido pero menos resistente que la hembra.\nDe cualquier manera, es igual de molesto y letal en grupos."
LANGUAGE.description_bloodsucker_headcrab			= "Los Sanguijuela son headcrabs rápidos y más robustos con mordidas que causan sangrado.\nCada mordida exitosa les cura una pequeña cantidad de vida."
LANGUAGE.description_poison_headcrab				= "Este headcrab está lleno de neurotoxinas mortales.\nUna sola mordida suele ser suficiente para matar a un humano adulto.\nTambién puede escupir una versión menos potente de su veneno.\nEl escupitajo es letal si golpea directamente en la cara."
LANGUAGE.description_barbed_headcrab				= "Este headcrab está cubierto de púas afiladas.\nPuede lanzar una de ellas a gran velocidad, causando sangrado a los humanos desafortunados."
LANGUAGE.description_the_tickle_monster				= "Dicen que es el monstruo que se esconde en tu armario por la noche para arrastrarte fuera de la cama.\nSus brazos elásticos lo hacen difícil de escapar y lo convierten en un excelente destructor de barricadas."
LANGUAGE.description_nightmare						= "Una mutación extremadamente rara otorga a la Pesadilla sus habilidades anormales.\nMás fuerte que el zombie común en casi todos los aspectos, la Pesadilla es una fuerza a tener en cuenta.\nUn solo golpe de sus garras puede acabar con casi cualquier persona."
LANGUAGE.description_ancient_nightmare				= "Una Pesadilla ancestral que ha vagado por la tierra durante siglos.\nSu cuerpo ha sido templado por los años, lo que la hace más resistente y menos móvil, pero sigue siendo formidable en combate cuerpo a cuerpo."
LANGUAGE.description_devourer						= "Una espantosa malformación de hueso y carne, con una costilla arrojadiza que perfora a sus víctimas para atraerlas.\nNo es muy rápida por sí sola, pero es increíblemente peligrosa cuando se enfrenta en solitario."
LANGUAGE.description_pukepus						= "El cuerpo en descomposición del Pukepus está compuesto enteramente de órganos diseñados para generar veneno.\nEs capaz de vomitar galones de vómito tóxico a la vez, lo que lo hace extremadamente peligroso."
LANGUAGE.description_bonemesh						= "Deformado y mutilado, el Bonemesh es capaz de lanzar bombas de sangre.\nCada bomba está compuesta de huesos y carne que dañan a los humanos mientras proporciona alimento a otros zombies."
LANGUAGE.description_crow							= "Los cuervos carroñeros son una plaga aún peor que antes de la infección.\nSe alimentan de carne infectada y se convierten en 'portadores' de los no-muertos.\n¿Por qué querrías hacer que esta clase no sea oculta?\n¿Qué te pasa?"
LANGUAGE.description_wilowisp						= "A veces referidos como espíritus de los muertos.\nCausan poco daño pero pueden cegar a los humanos y explotan al morir.\nCasi no inducen miedo."
LANGUAGE.description_coolwisp						= "Un espíritu ártico con la habilidad de entorpecer a los humanos con escarcha.\nEl frío reduce la cadencia de fuego y la velocidad de recarga de las armas."
LANGUAGE.description_zombie_torso					= "No deberías estar viendo esto."
LANGUAGE.description_zombie_legs					= "No deberías estar viendo esto."
LANGUAGE.description_wraith							= "¿Un zombie o una aparición?\nNo se sabe mucho de él, aparte de que usa su\nhabilidad de sigilo única y sus garras afiladas para despedazar a sus enemigos."
LANGUAGE.description_tormented_wraith				= "Un pariente más retorcido del Errante.\nEsta variante puede enloquecer después de recibir daño, acelerando sus ataques y movimientos.\nAtacan mucho más rápido a costa de hacer menos daño por golpe"
LANGUAGE.description_fast_zombie_torso				= "No deberías estar viendo esto."
LANGUAGE.description_fast_zombie_torso_slingshot	= "No deberías estar viendo esto."
LANGUAGE.description_fast_zombie_legs				= "No deberías estar viendo esto."
LANGUAGE.description_chem_burster					= "El cuerpo del Químico Explosivo está compuesto de químicos tóxicos y volátiles.\nNo tiene otro medio de ataque más que morir con la esperanza de explotar cerca de algún humano."
LANGUAGE.description_shade							= "Creando un fuerte campo magnético a su alrededor con un escudo canalizado, todas las balas y proyectiles se vuelven inútiles contra él hasta que el escudo se destruye.\nPuede lanzar cualquier objeto no clavado a gran velocidad hacia los humanos con efectos devastadores."
LANGUAGE.description_frostshade						= "Los fantasmas gélidos crean escudos y proyectiles más débiles que su contraparte normal, pero pueden afectar a los humanos con escarcha cuando se rompen.\nEl frío ralentiza sus acciones y atasca sus armas, reduciendo su cadencia de fuego."
LANGUAGE.description_butcher						= "Un carnicero muerto viviente enloquecido. No es muy resistente, pero cualquiera que tenga la mala suerte de estar cerca probablemente será despedazado."
LANGUAGE.description_gravedigger					= "Un sepulturero muerto viviente y trastornado. Porta una pala hecha de huesos encontrados en un cementerio."
LANGUAGE.description_flesh_creeper					= "Los Flesh Creeper tienen la capacidad de crear nidos.\nDe estos nidos emergen otras criaturas zombificadas.\nNo se sabe cómo funciona esto, pero es imperativo destruir cualquier nido o Flesh Creeper."
LANGUAGE.description_gore_child						= "Cuando un niño no nacido es zombificado, también se infecta.\nSin habilidades especiales, su fuerza radica en su número."
LANGUAGE.description_giga_gore_child				= "El resultado de un Bebe Macabro que ha sido ignorado por demasiado tiempo.\nUna abominación aterradora, su enorme cuerpo es el resultado de células madre zombificadas.\nTambién se convierte en un huésped para otros bebés macabros, que siempre lo acompañan."
LANGUAGE.description_giga_shadow_child				= "Un Bebe Macabro corrompido con la habilidad de oscurecer la visión de los humanos.\nMenos resistente que el Bebe Macabro Gigante pero con una alta resistencia a las armas cuerpo a cuerpo.\nLas criaturas que genera son igualmente resistentes y capaces de nublar la visión."
LANGUAGE.description_shadow_gore_child				= "Un Bebe Macabro que ha sido corrompido por la oscuridad."
LANGUAGE.description_asskicker						= "It's time to kick humans and chew ass, and I'm all out of ass."
LANGUAGE.description_shitslapper					= "How about I slap your shit?"
LANGUAGE.description_doomcrab						= "Un headcrab gigante que salta sobre sus víctimas para aplastarlas.\nTambién tiene la capacidad de lanzar bolas de perdición que debilitan a los humanos."
LANGUAGE.description_red_marrow						= "Una mutación de policitemia da al Red Marrow su color y su capacidad de expulsar sangre profusamente.\nDespués de recibir cierto daño, genera un escudo de sangre que lo hace invulnerable a los ataques."
LANGUAGE.description_skeletal_walker				= "Los esqueletos animados no tienen mucha salud, pero reciben un daño mínimo de las balas."
LANGUAGE.description_skeletal_shambler				= "Un coloso esquelético moderadamente resistente que también recibe un daño mínimo de las balas.\nAdemás, tiene la capacidad de hacer un segundo aliento."
LANGUAGE.description_skeletal_lurker				= "Un Caminante Esquelético que ha perdido el uso de sus piernas.\nLos esqueletos animados no tienen mucha salud, pero reciben un daño mínimo de las balas."
LANGUAGE.description_shadow_lurker					= "Extremadamente difícil de ver en la oscuridad y resistente a los ataques cuerpo a cuerpo. Sus golpes infligen un efecto de oscurecimiento de visión."
LANGUAGE.description_shadow_walker					= "Una forma evolucionada del Acechador Sombrío con menos movilidad.\nExtremadamente difícil de ver en la oscuridad y resistente a los ataques cuerpo a cuerpo. Sus golpes infligen un efecto de oscurecimiento de visión."
LANGUAGE.description_lacerator						= "Los Lacerators son idénticos al Zombie Veloz en casi todos los aspectos.\nA pesar de sus similitudes, son aún más letales y no comparten la fragilidad de su contraparte."
LANGUAGE.description_lacerator_charging				= "Estos brutos pueden correr sorprendentemente rápido mientras cargan, a pesar de su apariencia corpulenta.\nLa fuerza de su embestida puede derribar a cualquiera."
LANGUAGE.description_eradicator						= "Portadores de muerte y destrucción. Los Eradicators tienen un cuerpo resistente que requiere mucho poder de fuego para ser derribado.\nA menos que sean disparados en la cabeza, es casi seguro que volverán a levantarse."
LANGUAGE.description_howler							= "Un aterrador titán de carne con un chillido penetrante.\nSu aullido inspira a los no-muertos e infunde miedo en los vivos."
LANGUAGE.description_extinctioncrab					= "Dentro de este headcrab gigante se gestan enfermedades viles.\nLas esporas que escupe afectan a quienes están cerca, reduciendo la efectividad de la curación."

-- Class control schemes
LANGUAGE.controls_zombie = "> PRIMARIO: Garras\n> SECUNDARIO: Gritar\n> RECARGA: Gemido\n> SPRINT: Fingir muerte\n> MUERTE A TIROS EN LAS PIERNAS: Resucitar / Transformar"
LANGUAGE.controls_poison_zombie = "> PRIMARIO: Garras\n> SECUNDARIO: Tirar Carne\n> RECARGAR: Gritar"
LANGUAGE.controls_fast_zombie = "> PRIMARIO: Garras\n> SECUNDARIO: Saltar / Trepar (Al lado de una pared)\n> RECARGAR: Gritar"
LANGUAGE.controls_bloated_zombie = "> PRIMARIO: Garras\n> SECUNDARIO: Gemido\n> SPRINT: Fingir muerte\n> EN MUERTE: Sangre Veneno"
LANGUAGE.controls_ghoul	= "> PRIMARIO: Garras\n> SECUNDARIO: Tirar carne\n> SPRINT: Fingir muerte\n> RECARGAR: Gritar\n> CUANDO ALCANZA HUMANO: Lento\n> ALCANZADO POR HUMANOS: Liberación veneno"
LANGUAGE.controls_headcrab ="> PRIMARIO: Saltar ataque\n> RECARGAR: Cavar"
LANGUAGE.controls_fast_headcrab	="> PRIMARIO: Saltar ataque"
LANGUAGE.controls_poison_headcrab = ">PRIMARIO: Saltar ataque\n> SECUNDARIO: Escupir veneno\n> CUANDO ALCANZA HUMANO: Veneno mortífero\n> CUANDO ALCANZA LOS OJOS: Ceguera\n> RECARGAR: Gritar"
LANGUAGE.controls_the_tickle_monster = ">PRIMARIO: Garras elástica\n SECUNDARIO: Gemido"
LANGUAGE.controls_nightmare = ">PRIMARIO: Toque mortal\n> SECUNDARIO: Gemido"
LANGUAGE.controls_pukepus = ">PRIMARIO: Vómito"
LANGUAGE.controls_bonemesh = "> PRIMARIO: Garras\n> SECUNDARIO: Tirar bomba de sangre"
LANGUAGE.controls_wraith = "> PRIMARIO: Garras\n> SECUNDARIO: Gritar"
LANGUAGE.controls_flesh_beast = "> PRIMARIO: Garras\n> SECUNDARIO: Batir con la cabeza"
LANGUAGE.controls_chem_zombie	= "> EN MUERTE: Bomba veneno"
LANGUAGE.controls_shade	 = "> PRIMARIO: Subir\n SEGUNDARIO: Tirar"

-- The help file... Quite big! I wouldn't blame you if you didn't translate this part.
LANGUAGE.help_cat_introduction						= "Introducción"
LANGUAGE.help_cat_survival							= "Supervivencia"
LANGUAGE.help_cat_barricading						= "Barricadas"
LANGUAGE.help_cat_upgrades							= "Mejoras"
LANGUAGE.help_cat_being_a_zombie					= "Zombie"
LANGUAGE.help_cont_introduction						= [[<p>    Bienvenido a Zombie Survival, el simulador de supervivencia zombie. ZS te permite luchar contra ataques de zombies, crear barricadas e incluso ser parte de la horda de muertos vivientes.</p>

<p>Hay dos equipos: los sobrevivientes y los zombies. Los humanos ganan si sobreviven a cada oleada. Algunos niveles tienen objetivos especiales que deben completarse, los cuales pueden ser opcionales o requeridos para ganar.
Si un humano es asesinado, regresará como zombie, lo que hace aún más difícil para los humanos restantes.</p>

<p>El objetivo de los zombies es matar a todos los humanos, convirtiéndolos en zombies y haciendo que todos pierdan la ronda.
Alternativamente, un zombie puede matar a cuatro humanos para ser redimido. Esto les da una segunda oportunidad de supervivencia y victoria.
Recuerda, la única manera de ganar una ronda es ser humano cuando termine. Los zombies técnicamente no pueden ganar el juego; los zombies solo pueden hacer que todos los demás pierdan.</p>

<p>Una cierta cantidad de personas son elegidas (o se ofrecen como voluntarias) para ser los zombies iniciales. Esta cantidad se muestra en la parte inferior de tu pantalla antes de que comience la ronda.</p>

<p><b>Usa los botones arriba para obtener ayuda sobre cosas más específicas.</b></p>

<p>Consejos para esta sección:
<ul><li>Si dejas el juego como humano, volverás a unirte como zombie.</li>
<li>Después de un cierto tiempo, incluso los nuevos jugadores aparecerán como zombies.</li>
<li>Usa el CHAT DE EQUIPO cuando sea necesario. La tecla predeterminada es U y te permite hablar solo con tu equipo.</li>
</ul></p>
]]
LANGUAGE.help_cont_survival							= [[<p>Consejos para esta sección:
<ul><li>Sostener la tecla de ZOOM (por defecto: Z) te permite moverte libremente a través de las barricadas mientras caminas extremadamente lento.</li>
<li>olo puedes comprar más artículos como armas y munición durante las pausas entre oleadas, pero también puedes saquear munición, armas y herramientas de los compañeros caídos.</li>
<li>Si un humano es directamente asesinado por un zombie, se levantará de nuevo donde caiga. Asegúrate de acabar con su miseria antes de que te cause más problemas.</li>
<li>Solo se te da una cierta cantidad de Worth para jugar, ¡así que piensa cuidadosamente qué deberías obtener!</li>
<li>Puedes crear, guardar, cargar, eliminar y marcar los carritos como predeterminados presionando F2. Esto ahorra mucho tiempo que podría usarse mejor para configurar barricadas o crear planes de juego.</li>
<li>Un lugar que parece seguro en un momento puede convertirse en una trampa mortal si aparecen más o diferentes tipos de zombies. Siempre deja espacio extra y un "Plan B" si las cosas se complican.</li>
<li>Eres inútil para tu equipo si no estás haciendo nada para ayudar. ¡Y eres aún más inútil para ti mismo ya que no conseguirás puntos ni mejores armas!</li>
<li>Si mantienes presionada la tecla de CORRER durante unos diez segundos mientras miras los objetos desplegados que posees, puedes empaquetarlos para usarlos más tarde.</li>
<li>Las torretas sin dueño (luz azul) pueden ser reclamadas presionando USAR sobre ellas. ¡Las torretas sin dueño no escanean en busca de objetivos!</li>
<li>Los objetos que no están clavados a algo no son muy buenos como barricadas, a menos que sean realmente pesados.</li>
<li>Con suficiente castigo, las puertas pueden ser arrancadas de sus bisagras.</li>
<li>La mayoría de los objetos se pondrán rojos con más daño.</li>
<li>Los zombies pueden aparecer uno encima del otro si no hay humanos cerca para presenciarlo.</li>
<li>La mayoría de las armas cuerpo a cuerpo tienen un alcance mayor que las garras de los zombies. Usa esto a tu favor si insistes en defenderte con un arma cuerpo a cuerpo.</li>
<li>Los jugadores del mismo equipo no se dañan ni colisionan entre sí y pueden disparar y golpear libremente a través de ellos.</li>
<li>Asegúrate de usar una barricada a tu favor y quédate detrás de ella a una buena distancia de los zombies. Las armas de fuego tienen un alcance infinito, las garras de los zombies no.</li>
<li>El daño por veneno sanará con el tiempo, pero suficiente de él todavía puede matarte.</li>
<li>Los miembros de tu equipo no siempre tienen la razón, ¡no seas una oveja! A los zombies les gusta matar ovejas.</li>
<li>Los zombies pueden ver tu salud, incluso a través de las paredes. Asegúrate de retirarte cuando estés herido, ya que los zombies probablemente intentarán eliminarte.</li>
<li>No te escondas, los zombies pueden percibirte a través de las paredes y en completa oscuridad.</li>
<li>El medidor de Horda en la parte inferior de la pantalla indica cuánta resistencia al daño y retroceso tienes. ¡Agrúpate con otros zombies para obtener una gran resistencia al atacar fortalezas!</li>
<li>Si no tienes suficientes zombies para derribar una barricada, intenta buscar nuevos "compañeros de equipo" en otro lugar.</li>
<li>¡No dispares a los zombies en el gas verde! Esto los sana rápidamente y solo estarás desperdiciando munición.</li>
<li>Los zombies son resistentes al daño en el pecho y aún más en los brazos y piernas. Asegúrate de apuntar a la cabeza, ya que algunos zombies tienen la habilidad de levantarse nuevamente si no lo haces.</li>
<li>Aunque los zombies reciben menos daño en las piernas, dispararles allí los ralentizará por un corto tiempo, lo suficiente para permitir que tú o un compañero de equipo escapen.</li>
</ul></p>
]]
LANGUAGE.help_cont_barricading						= [[<p>Las barricadas son una parte extremadamente importante de la supervivencia. Puede parecer que los muertos vivientes no son una amenaza al principio, pero eventualmente serán lo suficientemente poderosos como para acabar con todo tu equipo en cuestión de segundos.</p>

<p>Lo único que mantiene a los zombies afuera es una barricada bien construida y bien mantenida.</p>

<p>Existen varias herramientas que te permiten montar barricadas. La más útil de ellas es el martillo y los clavos. Esto te permite clavar objetos, los cuales deben ser destruidos para que los zombies puedan acceder a ti.
Para clavar un objeto, primero colócalo en la posición deseada presionando USAR para recogerlo. Puedes mantener presionada la tecla CORRER mientras lo sostienes para fijarlo en su lugar. Luego, usa el martillo y haz clic derecho en el lugar donde quieras clavar el clavo. Es recomendable clavar los objetos a algo sólido, como una pared, en lugar de a otros objetos.
Recuerda, cuando un objeto está clavado, todo el daño que recibe se transfiere a los clavos. Puedes reparar los clavos golpeándolos con el martillo, pero eventualmente se dañarán tanto que no podrás repararlos más. Puedes mantener presionada la tecla SHIFT con el martillo en la mano para ver todos los clavos desplegados en la pantalla y el propietario de cada uno.
Si crees que un clavo está mal colocado o deseas reposicionar un objeto, puedes quitar los clavos apuntando a ellos y presionando RELOAD. Ten cuidado, si quitas un clavo que no es tuyo, recibirás una penalización en puntos.
Un detalle adicional: los clavos reciben menos daño cuando están clavados en objetos más grandes. Cuanto mayor sea el tamaño del objeto, menos daño recibirán los clavos, y lo contrario también es cierto.</p>

<p>Otra herramienta es el kit de barricada 'Aegis'. Esta herramienta de despliegue rápido te permite colocar tablas en cualquier superficie o desplegarlas entre dos paredes, sin necesidad de props. Para usarla, debes posicionar una tabla en un lugar legal. El contorno de la tabla cambiará de rojo a verde para indicarte que el lugar es válido.
Despliega la tabla presionando el botón de ATAQUE PRINCIPAL. Gira la tabla usando el botón de ATAQUE SECUNDARIO y RECARGAR. Usa tablas como munición, por lo que las tablas que tengas del Paquete de Tablas servirán como munición extra. Puedes recoger las tablas que hayas desplegado presionando el botón de CORRER rápidamente mientras apuntas a la tabla.</p>

<p>Otra herramienta a tener en cuenta es la Torreta. Esta lanza balas a cualquier zombie que se cruce en el camino de su láser. Su único inconveniente es que requiere munición. Puedes recargar la munición presionando el botón de USAR sobre ella. Esto te otorgará puntos adicionales por ayudar al equipo.
Para desplegar la torreta, colócala en un lugar donde el contorno sea verde. Debe estar sobre una superficie sólida (¡nada de props!). Gira la torreta con el botón de ATAQUE SECUNDARIO y RECARGAR. Si te equivocas, siempre puedes recoger la torreta presionando CORRER rápidamente mientras apuntas a ella. Recuerda, la torreta solo disparará a los zombies que crucen su rayo de seguimiento.</p>

<p>Consejos para esta sección:
<ul>
<li>¡Recibes un bono del 25% en puntos por matar zombies que estén atacando una barricada!</li>
<li>Usa objetos más grandes para las barricadas. Los clavos reciben menos daño y el objeto que uses tiene espacio para más clavos. Además, también actúa como cobertura contra proyectiles.</li>
</ul></p>]]
LANGUAGE.help_cont_upgrades							= [[<p>Los puntos se obtienen al matar zombies, curar a los compañeros de equipo y construir defensas.
Luego, puedes canjear los puntos en la Tienda de Puntos dentro de las Cajas de Arsenal.</p>

<p>Consejos para esta sección:
<ul>
<li>Intenta planificar con anticipación. Compra munición extra para pistola en el Worth Menu para tener suficiente cuando consigas tu primera mejora.</li>
<li>Aún recibes puntos por asistencias. La mayor parte de los puntos va al que mata, y la menor parte va a quien ayudó en la eliminación.</li>
<li>¡Worth y Puntos son separados! Asegúrate de gastar todo tu Worth.</li>
<li>Las Cajas de Arsenal son extremadamente valiosas y se convierten en objetivos prioritarios para los ataques de los zombies.</li>
</ul></p>]]
LANGUAGE.help_cont_being_a_zombie					= [[<p>Consejos para esta sección:
<ul>
<li>Tienes un número ilimitado de vidas, los humanos solo tienen una. ¡No dudes en atacar, atacar y atacar!</li>
<li>La clase de Zombie regular tiene la habilidad de durabilidad. La única manera de matarte con certeza es disparándote en la cabeza o matándote con un arma cuerpo a cuerpo. No necesitas tus piernas.</li>
<li>Los zombies pueden aparecer uno encima del otro si no hay humanos cerca para verlo. Revisa los ojos del cráneo en la parte inferior de tu pantalla. ¡Si están verdes, significa que eres un punto de aparición válido!</li>
<li>Con suficiente práctica, puedes usar los objetos para lanzarlos a los humanos desde la distancia.</li>
<li>Destruye los objetos desplegables como las torretas y, especialmente, las Cajas de Arsenal para debilitar a los humanos.</li>
<li>Con suficiente daño, las puertas pueden ser arrancadas de sus bisagras.</li>
<li>La mayoría de los objetos se volverán rojos con más y más daño.</li>
<li>El Errante es completamente invisible mientras permanece quieto o a distancia.</li>
<li>El ataque de embestida del Zombie Veloz aumenta su daño dependiendo del tiempo que pases en el aire. Cuanto más tiempo permanezcas en el aire, mayor será el daño. ¡Usa tu ataque de garra cuando estés a corta distancia!</li>
<li>Además de ser extremadamente resistente, el Zombie Venenoso puede arrancarse trozos de su propia carne venenosa y lanzarlos a los humanos al presionar ATAQUE SECUNDARIO.</li>
<li>La mayoría de las garras de los zombies tienen dos oportunidades de golpear a su objetivo. Si "golpeas" a tu objetivo al hacer clic en el botón del mouse, tienes garantizado el golpe siempre que el objetivo permanezca dentro del alcance.</li>
<li>El escupitajo del Headcrab Venenoso puede confundir a los humanos si les da en la cabeza.</li>
<li>¡Ve por los humanos con poca salud! Otros zombies también se sienten atraídos por ellos, por lo que deberían ser los objetivos más fáciles.</li>
<li>El Medidor de Horda en la parte inferior de la pantalla indica cuánta resistencia tienes al daño y al retroceso. ¡Agrúpate con otros zombies para obtener una gran resistencia al tomar fortalezas!</li>
<li>Si no tienes suficientes zombies para derribar una barricada, intenta buscar nuevos "compañeros de equipo" en otro lugar.</li>
<li>Si un área está demasiado oscura, intenta presionar el botón de LINTERNA para activar la visión nocturna.</li>
</ul></p>
]]

-- Translated by Remenix

-- Place any custom stuff below here...

