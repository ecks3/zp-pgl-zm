#include <amxmodx>
#include <engine>
#include <zombieplague>
#pragma compress 1

new Float:next_fart[33]
new farts_count[33]
new fart_spr
new bool:wait_damage[33]


new g_zpyscho
new bool:can_make_smoke[33]
new const smoke_name[] = "biohazard_smoke"

new cvar_cooldown, cvar_timetolive



new const zclass_name[] = "Pc Zombie"
new const zclass_info[] = "[| G -> Make Smoke]"
new const zclass_model[] = "zombie_source"
new const zclass_clawmodel[] = "v_knife_pc_zombi.mdl"
const zclass_health = 7500 // Mau
const zclass_speed = 250 // Toc Do
const Float:zclass_gravity = 1.0 // Trong Luc
const Float:zclass_knockback = 1.0 // Do Day Lui

public plugin_init()
{
	register_plugin("[ZP] Zombie Class: Pc Zombie","1.0","Dias")
	register_clcmd("drop", "make_smoke")
	
	register_event("ResetHUD","reset_hud","b")
	register_logevent("endround", 2, "0=World triggered", "1=Round_End")
	
	cvar_register()
}

public cvar_register()
{
	cvar_cooldown = register_cvar("zp_smoke_cooldown","30.0")
	cvar_timetolive = register_cvar("zp_smoke_timetolive","60.0")
}

public plugin_precache()
{
	g_zpyscho = zp_register_zombie_class(zclass_name, zclass_info, zclass_model, zclass_clawmodel, zclass_health, zclass_speed, zclass_gravity, zclass_knockback)
	fart_spr = precache_model("sprites/xsmoke1.spr")
}

public zp_user_infected_post(id, infector)
{		
	if (zp_get_user_zombie(id) && zp_get_user_zombie_class(id) == g_zpyscho)
	{
		//client_cmd(id, "bind G use_skill")
		client_print_color(id, print_team_red,"^4[PGL-Zombie] ^1You are Pc Zombie. Press ^4(G) ^1to Make Smoke")
		can_make_smoke[id] = true
	}	
}

public zp_user_humanized_post(id)
{
	can_make_smoke[id] = false
	remove_task(id-27015)
}

public reset_hud(id)
{
	wait_damage[id] = false
	next_fart[id] = 0.0
	farts_count[id] = 0
}
public endround()
{
	set_task(1.0, "kill_farts", 99999944)
}
public make_smoke(id) 
{
	if(is_user_alive(id) && zp_get_user_zombie(id) && zp_get_user_zombie_class(id) == g_zpyscho && !zp_get_user_nemesis(id))
	{
		if(can_make_smoke[id])
		{	
			new origin[3]
			get_user_origin(id, origin)
			for (new j = 0; j < 10; j++)
			{
				message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
				write_byte(101)
				write_coord(origin[0])
				write_coord(origin[1])
				write_coord(origin[2] - 26)
				write_coord(random_num(-100,100))
				write_coord(random_num(-100,100))
				write_coord(random_num(20,300))
				write_byte(0)
				write_byte(random_num(100,200))
				message_end()
			}
			do_make_smoke(id)
			can_make_smoke[id] = false
			set_task(get_pcvar_float(cvar_cooldown), "reset_cooldown", id+27015)
			client_print_color(id, print_team_red, "^4[PGL-Zombie] ^1You have to wait ^4%i ^1second to continue Make Smoke", get_pcvar_num(cvar_cooldown))
			} else {
			client_print_color(id, print_team_red, "^4[PGL-Zombie] ^1You can't Make Smoke at this time...")
		}
	}
}

public reset_cooldown(taskid)
{
	new id = taskid - 27015
	if(is_user_alive(id) && zp_get_user_zombie(id) && zp_get_user_zombie_class(id) == g_zpyscho && !zp_get_user_nemesis(id))
	{
		can_make_smoke[id] = true
		client_print_color(id, print_team_red, "^4[PGL-Zombie] ^1Now You can Make Smoke. Press ^4(G)")
	}
}

public do_make_smoke(id)
{
	new Float:origin[3]
	entity_get_vector(id, EV_VEC_origin, origin)
	
	new FartEnt
	FartEnt = create_entity("info_target")
	
	if(FartEnt <= 0)
	{
		return PLUGIN_HANDLED_MAIN
	}
	
	entity_set_string(FartEnt, EV_SZ_classname, smoke_name)
	
	new Float:MinBox[3]
	new Float:MaxBox[3]
	
	MinBox[0] = -80.0
	MinBox[1] = -80.0
	MinBox[2] = -80.0
	MaxBox[0] = 80.0
	MaxBox[1] = 80.0
	MaxBox[2] = 80.0
	
	entity_set_size(FartEnt, MinBox, MaxBox)
	entity_set_int(FartEnt, EV_INT_solid, 1)
	
	entity_set_edict(FartEnt, EV_ENT_owner, 33+id)
	entity_set_origin(FartEnt, origin)
	
	new param[1]
	param[0]= FartEnt
	
	set_task(1.0,"fart_fume",111111+FartEnt,param,1,"b")
	set_task(get_pcvar_float(cvar_timetolive), "remove_fart", 333333+FartEnt,param,1)
	
	return PLUGIN_CONTINUE
}

public remove_fart(param[1])
{
	new FartEnt = param[0]
	if(is_valid_ent(FartEnt)) remove_entity(FartEnt)
	
	remove_task(111111+FartEnt)
	
	return PLUGIN_CONTINUE
}

public kill_farts()
{
	new iEntity = find_ent_by_class(-1, smoke_name)
	
	while(iEntity > 0)
	{
		remove_entity(iEntity)
		remove_task(111111+iEntity)
		remove_task(333333+iEntity)
		iEntity = find_ent_by_class(-1, smoke_name)
	}
	
	return PLUGIN_CONTINUE
}
public fart_fume(param[1])
{
	new FartEnt = param[0]
	new Float:forigin[3], origin[3]
	
	entity_get_vector(FartEnt, EV_VEC_origin, forigin)
	FVecIVec(forigin, origin)
	
	new players[32], inum
	get_players(players,inum)
	
	for(new i = 0 ;i < inum; ++i)
	{
		message_begin(MSG_ONE,SVC_TEMPENTITY,{0,0,0},players[i])
		write_byte(17)
		write_coord(origin[0])
		write_coord(origin[1])
		write_coord(origin[2]+30)
		write_short(fart_spr)
		write_byte(180)
		write_byte(100)
		message_end()
	}
	
	return PLUGIN_CONTINUE
}
