#include <amxmisc>
#include <fakemeta_util>
#include <fun>
#include <engine>
#include <hamsandwich>
#pragma compress 1

#pragma tabsize 0
#define CHAT_PREFIX "^4[PGL-Zombie]^1"
#define FADE_IN      0x0000
#define write_coord_f(%0) write_coord(floatround(%0))
#define MINE_MODEL_EXPLODE	"sprites/zerogxplode.spr"
#define ZP_TEAM_HUMAN (1<<1)
#define MAX_ENTITIES		(global_get(glb_maxEntities))
#define entity_get_classname(%0,%1)	entity_get_string( %0, EV_SZ_classname, %1, charsmax( %1 ) )

// Natives And Forward
native zp_get_user_zombie(index);
native zp_get_user_sniper(id)
native zp_get_user_survivor(id);
native zp_is_sniper_round();
native zp_is_survivor_round();
native zp_register_extra_item(const name[], cost, teams)
new iJetPackDamage

new g_item_jetpack
new g_hExplode;
new HudBought;
new g_jet[33]
new Float:g_fuel[33], Float:g_rocket[33]
new g_shockwave
new g_trail
new g_flame
new g_survround // survivor round
new g_sniround // sniper round
new g_sni
new g_surv
new g_iPosition[33]
new g_iSize
new g_endround
new const Float: iCoords [ ] [ ] = 
{
{ 0.50, 0.40 },
{ 0.56, 0.44 },
{ 0.60, 0.50 },
{ 0.56, 0.56 },
{ 0.50, 0.60 },
{ 0.44, 0.56 },
{ 0.40, 0.50 },
{ 0.44, 0.44 }
};

setJetpack( Player)
{
	set_pev(Player, pev_viewmodel2, "models/v_egon.mdl")
	set_pev(Player, pev_weaponmodel2, "models/p_egon.mdl")
}

setKnife( Player)
{
	set_pev(Player, pev_viewmodel2, "models/v_knife.mdl")
	set_pev(Player, pev_weaponmodel2, "models/p_knife.mdl")
}
 
dropJetpack( Player,  Forced = false)
{
	new Float:origin[3];
	pev(Player, pev_origin, origin);

	new Float:vangle[3];
	pev(Player, pev_v_angle, vangle);
	engfunc(EngFunc_MakeVectors, vangle);
	
	new Float:fwd[3];
	global_get(glb_v_forward, fwd);
	fwd[0] *= 75.0;
	fwd[1] *= 75.0;
	fwd[2] *= 75.0;
	
	origin[0] += fwd[0]
	origin[1]+=fwd[1]

	new Trace=0;
	engfunc(EngFunc_TraceHull, origin, origin, IGNORE_MONSTERS | IGNORE_GLASS, HULL_HUMAN, 0, Trace);
	if (get_tr2(Trace, TR_StartSolid) || get_tr2(Trace, TR_AllSolid) || !get_tr2(Trace, TR_InOpen))
	{
		if (Forced)
		{
			g_jet[Player]=false

			if (is_user_alive(Player))
			{
				client_cmd(Player, "weapon_knife");
				setKnife(Player);
			}
		}
	}

	else
	{
		new pJetpack = create_entity("info_target");
		if (pev_valid(pJetpack))
		{
			engfunc(EngFunc_SetModel, pJetpack, "models/p_egon.mdl");
			engfunc(EngFunc_SetSize,pJetpack, Float:{-16.0, -16.0, -16.0},Float:{16.0, 16.0, 16.0});

			set_pev(pJetpack, pev_classname, "Jetpack")
			set_pev(pJetpack, pev_movetype, MOVETYPE_TOSS);
			set_pev(pJetpack, pev_solid, SOLID_TRIGGER);
			set_pev(pJetpack, pev_origin, origin);

			g_jet[Player] = false;

			if (is_user_alive(Player))
			{
				client_cmd(Player, "weapon_knife");
				setKnife(Player);
			}
		}
	}
}

public Drop(id)
{
	if (!is_user_connected(id))
		return 0;

	if (get_user_weapon(id)==CSW_KNIFE)
	{
		if (g_jet[id])
			dropJetpack(id, false)

		return 1;
	}
	
	return 0;
}

public plugin_init( )
{
	register_plugin( "[ZP] Extra Items Jetpack+Bazooka", "6.2", "X3 + idk just gathered code from alot of ppl" );
	register_forward(FM_Touch, "DispatchTouch");
	register_forward(FM_ClientDisconnect, "ClientDisconnect");
	register_clcmd("drop", "Drop");
	register_logevent( "Event_RoundStart", 2, "1=Round_Start" );
	register_logevent ("leRoundEnd", 2, "1=Round_End");
	g_item_jetpack = zp_register_extra_item("Jetpack + Bazooka", 30, ZP_TEAM_HUMAN);
	RegisterHam(Ham_Killed, "player", "onKilled");
	HudBought = CreateHudSyncObj();
	g_iSize = sizeof (iCoords);
	register_concmd("zp_jp", "cmd_givejet", ADMIN_IMMUNITY, "<name>");

	iJetPackDamage = register_cvar("zp_jetpack_damage", "100")
}

public zp_extra_item_selected(player, itemid)
{
	new name[32]  
	get_user_name(player, name, 31)  	
	if (itemid == g_item_jetpack)
	{
		static name[64];
		get_user_name(player, name, 63);
		set_hudmessage(205, 102, 29, -1.0, 0.7, 1, 0.0, 3.0, 2.0, 1.0, -1);
		if (g_jet[player])
			dropJetpack(player, true)
		g_jet[player] = true
		g_rocket[player]= 0.0
		g_fuel[player]= 250.0
		ShowSyncHudMsg(0, HudBought, "%s bought a Jetpack!", name)
		client_cmd(player, "weapon_knife");
		setJetpack(player);
		client_cmd(player, "spk items/gunpickup2")
		client_print_color(player, print_team_red, "%s Press ^3-CTRL+SPACE-^1 to fly!", CHAT_PREFIX)
		client_print_color(player, print_team_red, "%s Press ^3-RIGHT CLICK-^1 to shoot!", CHAT_PREFIX)

		ShowFuel(player)
	}
}

public ShowFuel(id)
{
	if(!g_jet[id])
	{
		remove_task(id)

		return;
	}

	set_hudmessage(255, 145, 0, -1.0, 0.7, 0, 0.1, 3.0, 0.05, 0.05)
	show_hudmessage(id, "Jetpack Fuel : %.f.0", g_fuel[id])

	set_task(1.0, "ShowFuel", id)
}

public leRoundEnd ()
{
g_endround = true;
}

// Extra Item - Jetpack
public Event_RoundStart( )
{
	// New round starting
	g_survround = false
	g_sniround = false
	g_sni = false
	g_surv = false
	g_endround = false
	static iEntity, szClassName[ 32 ], iPlayer;
	for( iEntity = 0; iEntity < MAX_ENTITIES + 1; iEntity++ )
	{
		if( !is_valid_ent( iEntity ) )
			continue;

		szClassName[ 0 ] = '^0';
		entity_get_classname( iEntity, szClassName );

		if(equali(szClassName, "Jetpack") || equali(szClassName, "Rocket"))
			remove_entity( iEntity );
	}
	for( iPlayer = 1; iPlayer < 33; iPlayer++ )
	{
		g_fuel[iPlayer]=250.0;
		g_rocket[iPlayer]=get_gametime()+random_float(0.2, 2.0)
	}
}
// Extra Item - Jetpack
public onKilled(victim, killer, gib)
{
	if (g_jet[victim])
	dropJetpack(victim,true)
	g_fuel[victim]=0.0
	g_rocket[victim] = 0.0
	g_jet[victim] = false
}
// Extra Item - Jetpack
public zp_user_humanized_pre(id, survivor)
{
	if(g_jet[id])
		g_rocket[id]=0.0
	g_fuel[id]=0.0
}
// Extra Item - Jetpack
public zp_user_infected_pre(id, infector, nemesis)
{
	if(g_jet[id])
		dropJetpack(id,true)
	g_rocket[id]=0.0
	g_fuel[id]=0.0
}
// Extra Item - Jetpack
public client_PreThink(id)
{
	if (is_user_alive(id))
	{
		if (g_jet[id])
		{
			if (pev(id, pev_button) & IN_ATTACK2 && g_rocket[id] < get_gametime())
			{
				new pEntity = create_entity("info_target");
				if (pev_valid(pEntity))
				{
					engfunc(EngFunc_SetModel, pEntity, "models/rpgrocket.mdl");
					set_pev(pEntity, pev_classname, "Rocket");
					set_pev(pEntity, pev_movetype, MOVETYPE_FLY);
					set_pev(pEntity, pev_solid, SOLID_BBOX);
					set_pev(pEntity, pev_effects, EF_LIGHT | EF_BRIGHTLIGHT);
					set_pev(pEntity, pev_owner, id);
					new Float:VAngle[3];
					pev(id, pev_v_angle, VAngle);
					engfunc(EngFunc_MakeVectors, VAngle);
					new Float:Forward[3], Float:Velocity[3];
					global_get(glb_v_forward, Forward);
					Forward[0]*=64.0;
					Forward[1]*=64.0;
					Forward[2]*=64.0;			
					global_get(glb_v_forward, Velocity);
					Velocity[0]*=1750.0;
					Velocity[1]*=1750.0;
					Velocity[2]*=1750.0;
					new Float:Origin[3];
					pev(id, pev_origin, Origin);
					Origin[0] += Forward[0];
					Origin[1] += Forward[1];
					set_pev(pEntity, pev_origin, Origin);
					set_pev(pEntity, pev_velocity, Velocity);
					new Float: Angles[3];
					engfunc(EngFunc_VecToAngles, Velocity, Angles);
					set_pev(pEntity, pev_angles, Angles);
					message_begin(MSG_BROADCAST, SVC_TEMPENTITY);
					write_byte(TE_BEAMFOLLOW);
					write_short(pEntity);
					write_short(g_trail);
					write_byte(25);
					write_byte(5);
					write_byte(191);
					write_byte(191);
					write_byte(191);
					write_byte(random_num(150, 240));
					message_end();
					emit_sound(id, CHAN_WEAPON, "zombie_plague/rocket_fire.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM);
					g_rocket[id] = get_gametime() + 15.0;
				}

				else
					g_rocket[id] = get_gametime() + 1.0;
			}

			if (pev(id, pev_button) & IN_DUCK && pev(id, pev_button) & IN_JUMP && !(pev(id, pev_flags) & FL_ONGROUND) && g_fuel[id] > 0.0)
			{
				if((zp_get_user_sniper(id) || zp_get_user_survivor(id)) && !g_endround)
				{
				return FMRES_SUPERCEDE	
				}
				
				new Float:Velocity[3], Float:Angles[3], Float:Forward[3], Float:dummy1[3], Float:dummy2[3];
				
				pev(id, pev_velocity, Velocity);
				pev(id, pev_angles, Angles);
				Angles[2] = 0.0;

				engfunc(EngFunc_AngleVectors, Angles, Forward,dummy1,dummy2);
				Angles[0] = Forward[0], Angles[1] = Forward[1], Angles[2] = Forward[2];
				Angles[0] *= 300.0;
				Angles[1] *= 300.0;

				Velocity[0] = Angles[0];
				Velocity[1] = Angles[1];

				if (Velocity[2] < 300.0)
					Velocity[2] += 35.0;

				set_pev(id, pev_velocity, Velocity)

				new Float:Origin[3];
				pev(id, pev_origin, Origin);

				message_begin(MSG_BROADCAST, SVC_TEMPENTITY);
				write_byte(TE_SPRITE);
				write_coord_f(Origin[0]);
				write_coord_f(Origin[1]);
				write_coord_f(Origin[2]);
				write_short(g_flame);
				write_byte(10);
				write_byte(20);
				message_end();

				if (g_fuel[id] > 80.0)
			    emit_sound(id, CHAN_ITEM, "zombie_plague/jetpack_fly.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM);
				else
				emit_sound(id, CHAN_ITEM, "zombie_plague/jetpack_blow.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM);

				g_fuel[id] -= 1.0;
			}

			else if (!(pev(id, pev_button) & IN_DUCK) && !(pev(id, pev_button) & IN_JUMP) && g_fuel[id] < 250.0)
				g_fuel[id] += 0.5;
		}
	}
	return PLUGIN_CONTINUE;
}



public cmd_givejet(id, level, cid)
{
	if((get_user_flags(id) & level) != level)
	{
		return PLUGIN_HANDLED;
	}

	static arg[32], player;
	read_argv(1, arg, charsmax(arg));
	player = cmd_target(id, arg, (CMDTARGET_ONLY_ALIVE | CMDTARGET_ALLOW_SELF));
	
	if (!player) return PLUGIN_HANDLED;

	if (zp_get_user_zombie(player))
	{
	client_print_color(player, print_team_red, "^4[ZP]^1 You can't use this command right now...")
	
	return PLUGIN_HANDLED;
	
	}

	if (zp_get_user_sniper(player))
	{
	client_print_color(player, print_team_red, "^4[ZP]^1 You can't use this command right now...")
	
	return PLUGIN_HANDLED;
	
	}

	if (zp_get_user_survivor(player))
	{
	client_print_color(player, print_team_red, "^4[ZP]^1 You can't use this command right now...")
	
	return PLUGIN_HANDLED;
	
	}

	command_givejet(player);

	return PLUGIN_HANDLED;
}

public command_givejet(id)
{	
		if (g_jet[id])
			dropJetpack(id, true)
		g_jet[id] = true
		set_hudmessage(85, 43, 0, -1.0, 0.7, 1, 0.0, 5.0, 1.0, 1.0, -1);
		show_hudmessage(id, "You bought a Jetpack!")
		g_fuel[id]=250.0;
		client_cmd(id, "weapon_knife");
		setJetpack(id);
		client_cmd(id, "spk items/gunpickup2.wav")
		client_print_color(id, print_team_red, "^4[PGL-Zombie]^1 ^1Press ^3-CTRL+SPACE-^1 to fly!")
		client_print_color(id, print_team_red, "^4[PGL-Zombie]^1 ^1Press ^3-RIGHT CLICK-^1 to shoot!")
}

// Extra Item - Jetpack
public zp_get_jp(i)
{
	return g_jet[i];
}
// Extra Item - Jetpack
public DispatchTouch( pTouched, pToucher)
{
	static pTouchedClass[32], Plr,pToucherClass[32], owner, Float:Origin[3], Float:Velocity[3], Float:flHealth, Float:Damage;

	pTouchedClass[0] = '^0';
	pToucherClass[0] = '^0';
	new name[32];
	if (pev_valid(pTouched)) 
		pev(pTouched, pev_classname, pTouchedClass, 31);
	if (pev_valid(pToucher)) 
		pev(pToucher, pev_classname, pToucherClass, 31);

	if (equali(pTouchedClass, "Rocket"))
	{
		owner = pev(pTouched, pev_owner);
		if (is_user_connected(owner))
		{
			for ( Plr = 1; Plr <= get_maxplayers(); Plr++)
			{
				if (!is_user_alive(Plr) || entity_range(Plr, pTouched) > 360.0)
					continue;
				
				flHealth = entity_get_float( Plr, EV_FL_health );
				entity_get_vector( Plr, EV_VEC_velocity, Velocity );
				Velocity[ 2 ] += random_float(120.0, 240.0);
				
				if (random_num(0, 1) == 0)
					Velocity[ 1 ] += random_float(120.0, 240.0);
				else
					Velocity[1] += random_float(-240.0, -120.0);
				
				if (random_num(0, 1) == 0)
					Velocity[ 0 ] += random_float(120.0, 240.0);
				else
					Velocity[0] += random_float(-240.0, -120.0);
				
				if(zp_get_user_zombie(Plr) && !get_user_godmode(Plr))
				{
					Damage = get_pcvar_num(iJetPackDamage) - entity_range(Plr, pTouched);
					doo_screen_fade(Plr, 0.45, 230, 0, 0, Damage > 800.0 ? 225 : 165)
					client_cmd(Plr, "spk fvox/flatline")
					get_user_name(Plr,name,31);						
					client_print_color(owner, print_team_red, "%s Damage to ^4%s^1 : ^4%i^1 damage", CHAT_PREFIX, name, floatround(Damage))
					
					if( ++g_iPosition[owner] == g_iSize )
						g_iPosition[owner] = 0;
					
					set_hudmessage( 0, 40, 80, Float: iCoords[g_iPosition[owner] ][ 0 ], Float: iCoords[ g_iPosition[owner] ][ 1 ], 0, 0.1, 2.5, 0.02, 0.02, -1 )
					show_hudmessage(owner, "%i", floatround(Damage))
					
					if (!(flHealth - Damage > 0.0))
						ExecuteHamB(Ham_Killed, Plr, owner, 2)
					else
						ExecuteHamB(Ham_TakeDamage, Plr, pTouched, owner, Damage, DMG_MORTAR);
				}
			}
		}

		if (equali("func_breakable", pToucherClass))
			dllfunc(DLLFunc_Use, pToucher, pTouched);
		
		pev(pTouched, pev_origin, Origin);
		
		for (new Iter = 0; Iter < 4; Iter++)
		{
			message_begin(MSG_BROADCAST, SVC_TEMPENTITY);
			write_byte(TE_EXPLOSION);
			write_coord_f(Origin[0] + random_float(-22.0, 22.0));
			write_coord_f(Origin[1] + random_float(-22.0, 22.0));
			write_coord_f(Origin[2] + random_float(-22.0, 22.0));
			write_short(g_hExplode);
			write_byte(random_num(15, 25));
			write_byte(15);
			write_byte(0);
			message_end();
		}
		
		for (new Iter = 0; Iter < 4; Iter++)
		{
			message_begin(MSG_BROADCAST, SVC_TEMPENTITY);
			write_byte(TE_BEAMCYLINDER);
			write_coord_f(Origin[0]);
			write_coord_f(Origin[1]);
			write_coord_f(Origin[2]);
			write_coord_f(Origin[0]);
			write_coord_f(Origin[1]);
			write_coord_f(Origin[2] + (450.0 + (Iter * 100.0)));
			write_short(g_shockwave);
			write_byte(0);
			write_byte(0);
			write_byte(4);
			write_byte(Iter * 40);
			write_byte(0);
			write_byte(121);
			write_byte(121);
			write_byte(121);
			write_byte(random_num(150, 240));
			write_byte(0);
			message_end();
		}

		remove_entity(pTouched);
	}
	
	else if (equali(pTouchedClass, "Jetpack"))
	{
		if (pToucher < 1 || pToucher > get_maxplayers() || !is_user_alive(pToucher) || g_jet[pToucher] || zp_get_user_zombie(pToucher))
		{
			return FMRES_SUPERCEDE;
		}
		
		if (g_fuel[pToucher] < 2.0)
			g_fuel[pToucher] = 250.0;
		
		g_jet[pToucher] = true;
		client_cmd(pToucher, "weapon_knife");
		setJetpack(pToucher);
		switchmodel(pToucher)
		emit_sound(pToucher, CHAN_ITEM, "items/gunpickup2.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM);
		remove_entity(pTouched);
	}
	return FMRES_IGNORED;
}

public switchmodel(id)
{
	entity_set_string(id,EV_SZ_viewmodel,"models/v_egon.mdl")
	entity_set_string(id,EV_SZ_weaponmodel,"models/p_egon.mdl")
}

// Extra Item - Jetpack
public ClientDisconnect(id)
{
	if (g_jet[id])
		dropJetpack(id, true);
}
// Extra Item - Jetpack
doo_screen_fade(id, Float:fadeTime,  red, green, blue, alpha, type = FADE_IN)
{
	new  hold = floatround(fadeTime *4096.0);
	message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("ScreenFade"), _, id);
	write_short(hold);
	write_short(hold);
	write_short(type);
	write_byte(red);
	write_byte(green);
	write_byte(blue);
	write_byte(alpha);
	message_end();
}
// Extra Item - Jetpack
public client_disconnected(iPlayer)
{

	if(task_exists(iPlayer))
	{
		remove_task(iPlayer)
	}

	// jetpack
	g_rocket[iPlayer]= 0.0
	g_fuel[iPlayer]= 0.0

}

public plugin_natives()
{
	register_library("hatt_EI");
	register_native("zp_get_jp", "zp_get_jp", 1)
	// Player specific natives
	register_native("zp_get_user_zombie", "native_get_user_zombie", 1)
	// Round natives
	register_native("zp_is_survivor_round", "native_is_survivor_round", 1)
	register_native("zp_is_sniper_round", "native_is_sniper_round", 1)
	// External additions natives
	register_native("zp_register_extra_item", "native_register_extra_item", 1)
	register_native("zp_get_user_sniper", "native_is_sniper", 1)
	register_native("zp_get_user_survivor", "native_is_survivor", 1)
}

public plugin_precache( )
{
	// Extra Item - Jetpack
	precache_sound("items/gunpickup2.wav");
	g_hExplode = engfunc( EngFunc_PrecacheModel, MINE_MODEL_EXPLODE );
	precache_model("models/p_egon.mdl");
	precache_model("models/v_egon.mdl");
	precache_model("models/rpgrocket.mdl");
	precache_sound("zombie_plague/jetpack_blow.wav");
	precache_sound("zombie_plague/jetpack_fly.wav");
	precache_sound("zombie_plague/rocket_fire.wav");
	g_shockwave = precache_model("sprites/shockwave.spr")
	g_trail = precache_model("sprites/smoke.spr");
	g_flame = precache_model("sprites/xfireball3.spr");
}

// Native: zp_is_survivor_round
public native_is_survivor_round()
{
	return g_survround;
}

// Native: zp_is_sniper_round
public native_is_sniper_round()
{
	return g_sniround;
}
public native_is_sniper()
{
	return g_sni;
}
public native_is_survivor()
{
	return g_surv;
}
