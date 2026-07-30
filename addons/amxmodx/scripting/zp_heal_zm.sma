#include <amxmodx>
#include <fakemeta>
#include <engine>
#include <zombieplague>
#include <fun>
#pragma compress 1

#define PLUGIN "[PGL-Zombie] Zombie Class: Heal"
#define VERSION "1.1"
#define AUTHOR "Dias"

#define RADIUS 300
#define TASK_COOLDOWN 11111

new g_zclass_doctor
new bool:can_heal[33]
new Spr

new cvar_heal_cooldown
new cvar_heal_mode
new cvar_heal_amount


new const zclass_name[] = "Heal  Zombie" // Ten
new const zclass_info[] = "[| G -> Heal for Team]"
new const zclass_model[] = "heal_zombi_origin"
new const zclass_clawmodel[] = "v_knife_heal_zombi.mdl"
const zclass_health = 9000 // Mau
const zclass_speed = 250 // Toc Do
const Float:zclass_gravity = 1.0 // Trong Luc
const Float:zclass_knockback = 1.0 // Do Day Lui

public plugin_init() 
{
	register_plugin(PLUGIN, VERSION, AUTHOR)
	
	register_clcmd("drop", "use_skill")
	
	cvar_heal_cooldown = register_cvar("zp_healing_cooldown", "40")
	cvar_heal_mode = register_cvar("zp_healing_mode", "0") // 0 = zp_healing_amount | 1 = Max Zombie Health
	cvar_heal_amount = register_cvar("zp_healing_amount", "4500")	
}

public plugin_precache()
{
	Spr = precache_model("sprites/zb3/zp_restore_health.spr")
	g_zclass_doctor = zp_register_zombie_class(zclass_name, zclass_info, zclass_model, zclass_clawmodel, zclass_health, zclass_speed, zclass_gravity, zclass_knockback)
}

public zp_user_infected_post(id, infector)
{
	if (zp_get_user_zombie(id) && zp_get_user_zombie_class(id) == g_zclass_doctor)
	{
		can_heal[id] = true	
		client_print_color(id, print_team_red, "^4[PGL-Zombie] ^1You are Heal Zombie, Press ^4(G) ^1to Heal for You and for Your Team")
	}
}

public use_skill(id)
{
	if (is_user_alive(id) && zp_get_user_zombie(id) && zp_get_user_zombie_class(id) == g_zclass_doctor && !zp_get_user_nemesis(id))
	{
		if(can_heal[id])
		{
			new Distance
			for (new i = 1; i <= get_maxplayers(); i++)
			{
				if (is_user_alive(i) && zp_get_user_zombie(i))
				{
					Distance = get_entity_distance(i, id)
					if (Distance <= RADIUS) 
					{
						new Float:Origin[3]
						pev(i, pev_origin, Origin)
						
						Origin[2] = Origin[2] + 20.0
						
						message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
						write_byte(TE_SPRITE)
						engfunc(EngFunc_WriteCoord, Origin[0])
						engfunc(EngFunc_WriteCoord, Origin[1])
						engfunc(EngFunc_WriteCoord, Origin[2])
						write_short(Spr) 
						write_byte(0) 
						write_byte(200)
						message_end()
						
						if(get_pcvar_num(cvar_heal_mode) == 0)
						{
							if(get_user_health(i) < zp_get_zombie_maxhealth(i))
							{
								set_user_health(i, get_user_health(i) + get_pcvar_num(cvar_heal_amount))
							}
						} else if(get_pcvar_num(cvar_heal_mode) == 1) {
							set_user_health(id, zp_get_zombie_maxhealth(id))
						}
						
						client_print_color(id, print_team_red, "^4[PGL-Zombie] ^1You have been Healed !!!")
					}
				}
			}
			
			can_heal[id] = false
			set_task(get_pcvar_float(cvar_heal_cooldown), "reset_cooldown", id+TASK_COOLDOWN)
		} else {
			client_print_color(id, print_team_red, "^4[PGL-Zombie] ^1You can't Heal at this time...")
		}
	}
}

public reset_cooldown(taskid)
{
	new id = taskid - TASK_COOLDOWN
	if (is_user_alive(id) && zp_get_user_zombie(id) && zp_get_user_zombie_class(id) == g_zclass_doctor && !zp_get_user_nemesis(id))
	{
		can_heal[id] = true
		client_print_color(id, print_team_red, "^4[PGL-Zombie] ^1Now You can't use your skill. Press ^4(G) ^1to Heal for You and for Your Team")
	}
}
