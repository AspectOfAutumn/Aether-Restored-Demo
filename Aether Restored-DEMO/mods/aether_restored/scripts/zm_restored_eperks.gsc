#using script_4c770a9a4ad7659c;
#using script_3b64eb40368c1450;
#using script_25a8fa2ac8997425;
#using script_3a9d7a7cfee99885;
#using script_52a6d55588cb0819;
#using scripts\mp\interaction;

autoexec zm_ae_eternal_init()
{
    level thread zm_ae_eternal_watch();
}

zm_ae_eternal_watch()
{
    level endon(#"game_ended");
    while (!isdefined(level.a_s_perk_machines))
    {
        waitframe();
    }

    while (true)
    {
        foreach (s_machine in level.a_s_perk_machines)
        {
            if (!isdefined(s_machine) || !isdefined(s_machine.mdl_perk_machine))
            {
                continue;
            }

            interact = s_machine.mdl_perk_machine.interact;
            if (!isdefined(interact) || istrue(interact.zm_ae_eternal_bound))
            {
                continue;
            }

            if (!isdefined(interact.zm_ae_eternal_seen))
            {
                interact.zm_ae_eternal_seen = gettime();
            }
            if (!istrue(interact.zm_classic_perks_bound) && gettime() - interact.zm_ae_eternal_seen < 5000)
            {
                continue;
            }

            hint = interact.interact_hint_callback;
            use = undefined;
            if (isarray(interact.var_d8e3b07237845727) && interact.var_d8e3b07237845727.size > 0)
            {
                use = interact.var_d8e3b07237845727[0];
            }
            if (!isfunction(hint) || !isfunction(use))
            {
                continue;
            }

            interact.zm_ae_eternal_orig_hint = hint;
            interact.zm_ae_eternal_orig_use = use;
            interact.zm_ae_eternal_is_wunderfizz = istrue(s_machine.is_wunderfizz);
            interact interaction::set_interact_hint_callback(&zm_ae_eternal_hint_wrapper);
            interact interaction::set_interact_use_callback(&zm_ae_eternal_use_wrapper);
            interact.zm_ae_eternal_bound = 1;
        }

        wait 0.1;
    }
}

zm_ae_eternal_hint_wrapper(usable, player)
{
    if (isdefined(player) && zm_ae_eternal_has_all(player))
    {
        if (istrue(usable.zm_ae_eternal_is_wunderfizz))
        {
            return zm_ae_eternal_wunderfizz_hint(usable, player);
        }
        return zm_ae_eternal_machine_hint(usable, player);
    }

    orig = usable.zm_ae_eternal_orig_hint;
    if (isfunction(orig))
    {
        return [[ orig ]](usable, player);
    }
    return {#string:&"", #type:"HINT_NOBUTTON"};
}

zm_ae_eternal_use_wrapper(player)
{
    if (isdefined(player) && zm_ae_eternal_has_all(player))
    {
        if (istrue(self.zm_ae_eternal_is_wunderfizz))
        {
            self thread zm_ae_eternal_wunderfizz_use(self, player);
        }
        else
        {
            self thread zm_ae_eternal_machine_use(self, player);
        }
        return;
    }

    orig = self.zm_ae_eternal_orig_use;
    if (isfunction(orig))
    {
        self [[ orig ]](player);
    }
}

zm_ae_eternal_price()
{
    return 8000;
}

zm_ae_eternal_machine_price()
{
    return 10000;
}

zm_ae_eternal_discount(price, player)
{
    return price;
}

zm_ae_eternal_has_all(player)
{
    if (!isdefined(player))
    {
        return false;
    }
    return istrue(player zombie_perks::function_cda78d45986a51a0());
}

zm_ae_eternal_machine_off(usable)
{
    if (!isdefined(usable))
    {
        return true;
    }

    if (usable isscriptableinstance())
    {
        return usable getscriptablepartstate("base") == "power_off";
    }

    if (isdefined(usable.s_perk_machine) && isdefined(usable.s_perk_machine.mdl_perk_machine))
    {
        mdl = usable.s_perk_machine.mdl_perk_machine;
        if (mdl isscriptableinstance())
        {
            return mdl getscriptablepartstate("base") == "power_off";
        }
    }

    return false;
}

zm_ae_eternal_is_perk_in_list(list, perk)
{
    if (!isarray(list) || !isdefined(perk))
    {
        return false;
    }

    perk_hash = isstring(perk) ? getxhash(perk) : perk;

    foreach (item in list)
    {
        if (!isdefined(item))
        {
            continue;
        }
        if (item == perk)
        {
            return true;
        }
        item_hash = isstring(item) ? getxhash(item) : item;
        if (item_hash == perk_hash)
        {
            return true;
        }
    }
    return false;
}

zm_ae_eternal_ids()
{
    if (!isdefined(level.zm_ae_eternal_perk_ids))
    {
        ids = [];
        ids[ids.size] = "specialty_juggernog";
        ids[ids.size] = "specialty_quickrevive";
        ids[ids.size] = "specialty_speedcola";
        ids[ids.size] = "specialty_staminup";
        ids[ids.size] = "specialty_deadshot";
        ids[ids.size] = "specialty_death_perception";
        ids[ids.size] = "specialty_phd_flopper";
        ids[ids.size] = "specialty_vulture_aid";
        ids[ids.size] = "specialty_elemental_pop";
        ids[ids.size] = "specialty_d_mod";
        ids[ids.size] = "specialty_m_mod";
        ids[ids.size] = "specialty_w_mod";
        ids[ids.size] = "specialty_y_mod";
        ids[ids.size] = "specialty_z_mod";
        level.zm_ae_eternal_perk_ids = ids;
    }
    return level.zm_ae_eternal_perk_ids;
}

zm_ae_eternal_normalize_perk(perk)
{
    if (!isdefined(perk))
    {
        return undefined;
    }
    if (!isstring(perk))
    {
        return perk;
    }

    if (perk == "talent_juggernog" || perk == "specialty_juggernog" || perk == "juggernog" || perk == "perk_juggernog")
    {
        return "specialty_juggernog";
    }

    if (perk == "talent_quickrevive" || perk == "talent_quick_revive" || perk == "specialty_quickrevive" || perk == "quickrevive" || perk == "quick_revive" || perk == "perk_quickrevive")
    {
        return "specialty_quickrevive";
    }

    if (perk == "talent_speedcola" || perk == "talent_speed_cola" || perk == "specialty_speedcola" || perk == "speedcola" || perk == "speed_cola" || perk == "perk_speedcola")
    {
        return "specialty_speedcola";
    }

    if (perk == "talent_staminup" || perk == "talent_stamin_up" || perk == "specialty_staminup" || perk == "staminup" || perk == "stamin_up" || perk == "perk_staminup")
    {
        return "specialty_staminup";
    }

    if (perk == "talent_deadshot" || perk == "talent_dead_shot" || perk == "specialty_deadshot" || perk == "deadshot" || perk == "dead_shot" || perk == "perk_deadshot")
    {
        return "specialty_deadshot";
    }

    if (perk == "talent_death_perception" || perk == "specialty_death_perception" || perk == "death_perception" || perk == "perk_death_perception")
    {
        return "specialty_death_perception";
    }

    if (perk == "talent_phd_flopper" || perk == "talent_phdflopper" || perk == "specialty_phd_flopper" || perk == "phd_flopper" || perk == "phdflopper" || perk == "perk_phd_flopper")
    {
        return "specialty_phd_flopper";
    }

    if (perk == "talent_vulture_aid" || perk == "talent_vultureaid" || perk == "specialty_vulture_aid" || perk == "vulture_aid" || perk == "vultureaid" || perk == "perk_vulture_aid")
    {
        return "specialty_vulture_aid";
    }

    if (perk == "talent_elemental_pop" || perk == "talent_elementalpop" || perk == "specialty_elemental_pop" || perk == "elemental_pop" || perk == "elementalpop" || perk == "perk_elemental_pop")
    {
        return "specialty_elemental_pop";
    }

    if (perk == "talent_d_mod" || perk == "specialty_d_mod" || perk == "d_mod" || perk == "perk_d_mod")
    {
        return "specialty_d_mod";
    }
    if (perk == "talent_m_mod" || perk == "specialty_m_mod" || perk == "m_mod" || perk == "perk_m_mod")
    {
        return "specialty_m_mod";
    }
    if (perk == "talent_w_mod" || perk == "specialty_w_mod" || perk == "w_mod" || perk == "perk_w_mod")
    {
        return "specialty_w_mod";
    }
    if (perk == "talent_y_mod" || perk == "specialty_y_mod" || perk == "y_mod" || perk == "perk_y_mod")
    {
        return "specialty_y_mod";
    }
    if (perk == "talent_z_mod" || perk == "specialty_z_mod" || perk == "z_mod" || perk == "perk_z_mod")
    {
        return "specialty_z_mod";
    }

    return perk;
}

zm_ae_eternal_is_known_perk(perk)
{
    if (!isdefined(perk) || !isstring(perk))
    {
        return false;
    }

    ids = zm_ae_eternal_ids();
    foreach (id in ids)
    {
        if (id == perk)
        {
            return true;
        }
    }
    return false;
}

zm_ae_eternal_get_candidates(player)
{
    candidates = [];
    if (!isdefined(player))
    {
        return candidates;
    }

    active = player zombie_perks::get_active_perks_str_array();
    if (!isarray(active))
    {
        return candidates;
    }

    foreach (perk in active)
    {
        if (!isdefined(perk))
        {
            continue;
        }
        if (!isarray(player.perma_perks) || !zm_ae_eternal_is_perk_in_list(player.perma_perks, perk))
        {
            candidates[candidates.size] = perk;
        }
    }
    return candidates;
}

zm_ae_eternal_can_go_eternal(player)
{
    if (!zm_ae_eternal_has_all(player))
    {
        return false;
    }
    candidates = zm_ae_eternal_get_candidates(player);
    return candidates.size > 0;
}

zm_ae_eternal_can_make_eternal(player, perk)
{
    if (!isdefined(player) || !isdefined(perk))
    {
        return false;
    }
    if (!zm_ae_eternal_has_all(player))
    {
        return false;
    }

    active = player zombie_perks::get_active_perks_str_array();
    if (!zm_ae_eternal_is_perk_in_list(active, perk))
    {
        return false;
    }
    if (isarray(player.perma_perks) && zm_ae_eternal_is_perk_in_list(player.perma_perks, perk))
    {
        return false;
    }
    return true;
}

zm_ae_eternal_text(value)
{
    if (!isdefined(value))
    {
        return "undefined";
    }
    if (isstring(value))
    {
        return value;
    }
    ids = zm_ae_eternal_ids();
    foreach (id in ids)
    {
        if (getxhash(id) == value)
        {
            return id;
        }
    }
    return "hash_value";
}

zm_ae_eternal_perk_from_registry(key)
{
    if (!isdefined(key) || !isarray(level._custom_perks))
    {
        return undefined;
    }

    candidate = zm_ae_eternal_normalize_perk(key);
    if (zm_ae_eternal_is_known_perk(candidate))
    {
        return candidate;
    }

    info = level._custom_perks[key];
    if (!isdefined(info) || !isdefined(info.hint_name))
    {
        return undefined;
    }

    ids = zm_ae_eternal_ids();
    foreach (perk_id in ids)
    {
        other = level._custom_perks[perk_id];
        if (isdefined(other) && isdefined(other.hint_name) && other.hint_name == info.hint_name)
        {
            return perk_id;
        }
    }
    return undefined;
}

zm_ae_eternal_perk_from_scriptable(text)
{
    if (!isdefined(text) || !isstring(text))
    {
        return undefined;
    }

    text = tolower(text);
    if (issubstr(text, "juggernog"))
    {
        return "specialty_juggernog";
    }
    if (issubstr(text, "quick_revive") || issubstr(text, "quickrevive"))
    {
        return "specialty_quickrevive";
    }
    if (issubstr(text, "speed_cola") || issubstr(text, "speedcola"))
    {
        return "specialty_speedcola";
    }
    if (issubstr(text, "staminup") || issubstr(text, "stamin_up"))
    {
        return "specialty_staminup";
    }
    if (issubstr(text, "death_perception"))
    {
        return "specialty_death_perception";
    }
    if (issubstr(text, "deadshot"))
    {
        return "specialty_deadshot";
    }
    if (issubstr(text, "phd_flopper") || issubstr(text, "phdflopper"))
    {
        return "specialty_phd_flopper";
    }
    if (issubstr(text, "vulture_aid") || issubstr(text, "vultureaid"))
    {
        return "specialty_vulture_aid";
    }
    if (issubstr(text, "elemental_pop") || issubstr(text, "elementalpop"))
    {
        return "specialty_elemental_pop";
    }
    if (issubstr(text, "_d_mod"))
    {
        return "specialty_d_mod";
    }
    if (issubstr(text, "_m_mod"))
    {
        return "specialty_m_mod";
    }
    if (issubstr(text, "_w_mod"))
    {
        return "specialty_w_mod";
    }
    if (issubstr(text, "_y_mod"))
    {
        return "specialty_y_mod";
    }
    if (issubstr(text, "_z_mod"))
    {
        return "specialty_z_mod";
    }
    return undefined;
}

zm_ae_eternal_machine_perk(usable)
{
    if (!isdefined(usable))
    {
        return undefined;
    }

    perk = usable.zm_ae_eternal_perk;
    if (zm_ae_eternal_is_known_perk(perk))
    {
        return perk;
    }

    perk = usable.zm_cp_perk;
    if (zm_ae_eternal_is_known_perk(perk))
    {
        return perk;
    }

    perk = zm_ae_eternal_perk_from_registry(usable.script_notify);

    if (!isdefined(perk) && isdefined(usable.s_perk_machine))
    {
        perk = zm_ae_eternal_perk_from_registry(usable.s_perk_machine.script_noteworthy);
        if (!isdefined(perk))
        {
            perk = zm_ae_eternal_perk_from_scriptable(usable.s_perk_machine.str_scriptable);
        }
    }

    if (!isdefined(perk))
    {
        perk = zm_ae_eternal_perk_from_scriptable(usable.str_scriptable);
    }

    if (isdefined(perk) && !isstring(perk))
    {
        perk = zm_ae_eternal_text(perk);
    }

    if (isdefined(perk) && perk != "hash_value" && perk != "undefined")
    {
        usable.zm_ae_eternal_perk = perk;
        return perk;
    }
    return undefined;
}

zm_ae_eternal_wunderfizz_hint(usable, player)
{
    if (zm_ae_eternal_machine_off(usable))
    {
        return {#string:&"", #type:"HINT_NOBUTTON"};
    }
    if (player.interactions_disabled || !zm_ae_eternal_can_go_eternal(player))
    {
        return {#string:&"", #type:"HINT_NOBUTTON"};
    }

    perk = "specialty_choice";

    cost = zm_ae_eternal_discount(zm_ae_eternal_price(), player);
    hint = {#icon_text_value:cost, #var_776a268784e089af:&"shared_hintstrings/cost_essence", #buttoncallout:&"shared_hintstrings/perk_machine_buy", #title:&"ZM_RB_ECHO/PORTAL_TITLE_PERMANENT_PERK", #type:"HINT_BUTTON"};

    info = undefined;
    if (isarray(level._custom_perks))
    {
        info = level._custom_perks[perk];
    }
    if (isdefined(info))
    {
        hint.icon = info.icon;
        hint.description = info.buy_description;
    }

    currency = currency::get_perk_machine_currency(perk);
    if (!player currency::can_afford(currency, cost))
    {
        hint.aux_text = &"shared_hintstrings/not_enough_essence";
        hint.var_776a268784e089af = &"shared_hintstrings/cost_essence_not_enough";
        hint.interactable = 0;
    }

    return hint;
}

zm_ae_eternal_wunderfizz_use(usable, player)
{
    if (!isdefined(usable) || !isdefined(player))
    {
        return;
    }

    player endon(#"disconnect");
    player endon(#"death");
    level endon(#"game_ended");

    if (player.interactions_disabled || istrue(player.insertingarmorplate))
    {
        return;
    }
    if (zm_ae_eternal_machine_off(usable))
    {
        return;
    }
    if (istrue(level.var_c139731c583cae6b) || !player val::get("allow_zm_perks"))
    {
        return;
    }

    candidates = zm_ae_eternal_get_candidates(player);
    if (candidates.size == 0)
    {
        return;
    }

    target_perk = candidates[randomint(candidates.size)];

    cost = zm_ae_eternal_discount(zm_ae_eternal_price(), player);
    currency = #"essence";
    if (isdefined(usable.s_perk_machine) && isdefined(usable.s_perk_machine.script_currency))
    {
        currency = usable.s_perk_machine.script_currency;
    }
    if (!player currency::attempt_purchase(currency, cost, 1, undefined, #"perk"))
    {
        return;
    }

    mdl = usable;
    if (isdefined(usable.s_perk_machine) && isdefined(usable.s_perk_machine.mdl_perk_machine))
    {
        mdl = usable.s_perk_machine.mdl_perk_machine;
    }
    if (mdl isscriptableinstance() && mdl getscriptablehaspart("use") && mdl getscriptablepartstate("use") == "default")
    {
        mdl setscriptablepartstate("use", "purchase");
    }

    params = spawnstruct();
    params.perk_machine = usable;
    player callback::callback("zm_perk_machine_used", params);

    zm_ae_eternal_grant(player, target_perk);
}

zm_ae_eternal_machine_hint(usable, player)
{
    if (zm_ae_eternal_machine_off(usable))
    {
        return {#string:&"", #type:"HINT_NOBUTTON"};
    }
    if (player.interactions_disabled)
    {
        return {#string:&"", #type:"HINT_NOBUTTON"};
    }

    perk = zm_ae_eternal_machine_perk(usable);
    if (!isdefined(perk) || !zm_ae_eternal_can_make_eternal(player, perk))
    {
        return {#string:&"", #type:"HINT_NOBUTTON"};
    }

    cost = zm_ae_eternal_discount(zm_ae_eternal_machine_price(), player);
    hint = {#icon_text_value:cost, #var_776a268784e089af:&"shared_hintstrings/cost_essence", #buttoncallout:&"shared_hintstrings/perk_machine_buy", #description:&"ZM_RB_ECHO/PORTAL_TITLE_PERMANENT_PERK", #type:"HINT_BUTTON"};

    info = level._custom_perks[perk];
    if (isdefined(info))
    {
        hint.icon = info.icon;
        hint.title = info.hint_name;
    }

    currency = currency::get_perk_machine_currency(perk);
    if (!player currency::can_afford(currency, cost))
    {
        hint.aux_text = &"shared_hintstrings/not_enough_essence";
        hint.var_776a268784e089af = &"shared_hintstrings/cost_essence_not_enough";
        hint.interactable = 0;
    }

    return hint;
}

zm_ae_eternal_machine_use(usable, player)
{
    if (!isdefined(usable) || !isdefined(player))
    {
        return;
    }

    player endon(#"disconnect");
    player endon(#"death");
    level endon(#"game_ended");

    if (player.interactions_disabled || istrue(player.insertingarmorplate))
    {
        return;
    }
    if (zm_ae_eternal_machine_off(usable))
    {
        return;
    }
    if (istrue(level.var_c139731c583cae6b) || !player val::get("allow_zm_perks"))
    {
        return;
    }

    perk = zm_ae_eternal_machine_perk(usable);
    if (!isdefined(perk))
    {
        return;
    }
    if (!zm_ae_eternal_can_make_eternal(player, perk))
    {
        return;
    }

    cost = zm_ae_eternal_discount(zm_ae_eternal_machine_price(), player);
    currency = #"essence";
    if (isdefined(usable.s_perk_machine) && isdefined(usable.s_perk_machine.script_currency))
    {
        currency = usable.s_perk_machine.script_currency;
    }
    if (!player currency::attempt_purchase(currency, cost, 1, undefined, #"perk", perk))
    {
        return;
    }

    mdl = usable;
    if (isdefined(usable.s_perk_machine) && isdefined(usable.s_perk_machine.mdl_perk_machine))
    {
        mdl = usable.s_perk_machine.mdl_perk_machine;
    }
    if (mdl isscriptableinstance() && mdl getscriptablehaspart("use") && mdl getscriptablepartstate("use") == "default")
    {
        mdl setscriptablepartstate("use", "purchase");
    }

    params = spawnstruct();
    params.perk_machine = usable;
    player callback::callback("zm_perk_machine_used", params);

    zm_ae_eternal_grant(player, perk);
}

zm_ae_eternal_grant(player, perk)
{
    if (!isdefined(player) || !isdefined(perk))
    {
        return false;
    }

    active = player zombie_perks::get_active_perks_str_array();
    if (!zm_ae_eternal_is_perk_in_list(active, perk))
    {
        return false;
    }
    if (isarray(player.perma_perks) && zm_ae_eternal_is_perk_in_list(player.perma_perks, perk))
    {
        return false;
    }

    entry = perk;
    foreach (item in active)
    {
        if (zm_ae_eternal_is_perk_in_list([item], perk))
        {
            entry = item;
            break;
        }
    }

    if (!isarray(player.perma_perks))
    {
        player.perma_perks = [];
    }
    player.perma_perks[player.perma_perks.size] = entry;

    order = [];
    foreach (item in player.perks_active)
    {
        if (zm_ae_eternal_is_perk_in_list(player.perma_perks, item) && !zm_ae_eternal_is_perk_in_list([item], entry))
        {
            order[order.size] = item;
        }
    }
    order[order.size] = entry;
    foreach (item in player.perks_active)
    {
        if (zm_ae_eternal_is_perk_in_list(order, item))
        {
            continue;
        }
        order[order.size] = item;
    }
    player.perks_active = order;
    player.zm_cp_perk_order = order;

    player zombie_perks::function_c11ba4bb3d0a676b();

    gesture = "cer_zm_vm_ges_001";
    info = level._custom_perks[entry];
    if (isdefined(info) && isdefined(info.perk_bottle_weapon))
    {
        gesture = info.perk_bottle_weapon;
    }

    player thread hud_message::showsplash("sat_zm_permanent_perk", 0);
    player thread zombie_perks::function_13cc8b1c31dda8c4(gesture);

    eternal_params = spawnstruct();
    eternal_params.perk = entry;
    player callback::callback(#"hash_7432621eb6a7f04", eternal_params);

    return true;
}
