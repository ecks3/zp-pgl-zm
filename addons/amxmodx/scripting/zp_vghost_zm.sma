#include < amxmodx > 
#include < fakemeta > 
#include < zombieplague > 
#pragma compress 1


/*****************For Zombieplague*************/ 
new const zclass_name[ ] = "Ghost"  
new const zclass_info[ ] = "[ G -> Invisible \r*VIP* ]" 
new const zclass_model[ ] = "cso_ghost" 
new const zclass_clawmodel[ ] = "v_cso_ghostik.mdl"

const zclass_health = 6500
const zclass_speed = 260
const Float:zclass_gravity = 0.75
const Float:zclass_knockback = 0.50
new SayText
/**********************End********************/

new const SOUND_INVIS[ ] = "zombie_plague/ghost/invisup.wav" ; //?????? ?????? 
new const SOUND_INVIS_END[ ] = "zombie_plague/ghost/invisdown.wav"; //????? ??????
const TIME_INVIS 	=	7;//????? ???????????
const TIME_COOLD	=	20;//??????????? ?????? ;

new g_iGhostClass ;
new g_iCooldownSkill[ 33 ];
new g_iCooldownTimer[ 33 ];


public plugin_init( ) 
{
	SayText = get_user_msgid("SayText")

	register_plugin("[ CSO ] Class Ghost" ,"1.0","Shurik07");
	register_clcmd( "drop" , "Skill" );
	register_dictionary( "zp_ghost_class.txt" );
}

public plugin_precache( ) 
{
	g_iGhostClass = zp_register_zombie_class(zclass_name, zclass_info, zclass_model, zclass_clawmodel, zclass_health, zclass_speed, zclass_gravity, zclass_knockback);
	
	engfunc( EngFunc_PrecacheSound , SOUND_INVIS );
	engfunc( EngFunc_PrecacheSound , SOUND_INVIS_END );
}
public zp_user_infected_pre(id)
{
	if(!(get_user_flags(id) & ADMIN_LEVEL_H))
	{
		if(zp_get_user_next_class(id) == g_iGhostClass)
		{
			zp_set_user_zombie_class(id,3)
			UTIL_ColorChat(id,"!g[PGL-Zombie] !yGhost Zombie Class is only for !gVIP!y/!gSVIP !yMembers!")
		}
	}
}

public zp_round_ended ( ) 
{
	static iPlayer ; 
	for ( iPlayer = 1; iPlayer <= get_maxplayers( ); iPlayer++ )
	{
		g_iCooldownSkill[ iPlayer ] = 0 ;
		g_iCooldownTimer[ iPlayer ] = 0 ;
		
		remove_task( iPlayer );
	}
}	

public zp_user_humanized_post( iPlayer )
{
	UTIL_set_rendering( iPlayer );
	
	g_iCooldownSkill[ iPlayer ] = 0 ;
	g_iCooldownTimer[ iPlayer ] = 0 ;
	
	remove_task( iPlayer );
}

public zp_user_infected_post( iPlayer , iInfector , iNemesis )
{
	if( zp_get_user_zombie( iPlayer ) && zp_get_user_zombie_class( iPlayer ) == g_iGhostClass &&
	!zp_get_user_nemesis( iPlayer ) )
	{
		g_iCooldownSkill[ iPlayer ] = 0 ;
		g_iCooldownTimer[ iPlayer ] = 0 ;
		
		UTIL_ColorChat( iPlayer , "%L" , iPlayer , "CLASS_INFORMATION" );
		remove_task( iPlayer ) ;
	}
}

public Skill( iPlayer ) 
{
	if( zp_get_user_zombie( iPlayer ) && zp_get_user_zombie_class( iPlayer ) == g_iGhostClass &&
	!zp_get_user_nemesis( iPlayer ) && g_iCooldownSkill[ iPlayer ] <= 0 && g_iCooldownTimer[ iPlayer ] <= 0 )
	{
		UTIL_set_rendering( iPlayer, kRenderFxGlowShell, 255, 255, 255, kRenderTransAlpha, 0 );
		
		set_task( 1.0 , "Check_Timer" , iPlayer , _, _, "b" );
		emit_sound( iPlayer , CHAN_WEAPON , SOUND_INVIS , 1.0 , ATTN_NORM , 0 , PITCH_NORM ) ;
		UTIL_ColorChat( iPlayer , "%L" , iPlayer , "CLASS_SKILL" , TIME_INVIS );
		
		g_iCooldownSkill[ iPlayer ] = TIME_INVIS;
	}
}

public Check_Timer( iPlayer )
{
	if ( !is_user_alive ( iPlayer ) ) return ;
	if( g_iCooldownSkill[ iPlayer ] <= 0 )
	{
		remove_task( iPlayer );
		UTIL_set_rendering( iPlayer );
		emit_sound( iPlayer , CHAN_WEAPON , SOUND_INVIS_END , 1.0 , ATTN_NORM , 0 , PITCH_NORM ) ;
		UTIL_ColorChat( iPlayer , "%L" , iPlayer , "CLASS_SKILL_END" , TIME_COOLD );
		
		g_iCooldownTimer[ iPlayer ] = TIME_COOLD
		
		set_task( 1.0 , "Check_Timer_Skill" , iPlayer , _, _, "b" );
		return;
	}
		
	g_iCooldownSkill[ iPlayer ]--	
	set_dhudmessage(200, 100, 0, 0.65, 0.94, 0, 1.0, 1.1, 0.0, 0.0);
	show_dhudmessage( iPlayer , "%L", iPlayer , "CLASS_SKILL_USE", g_iCooldownSkill[ iPlayer ] );
}

public Check_Timer_Skill( iPlayer )
{
	if ( !is_user_alive ( iPlayer ) ) return ;
	if( g_iCooldownTimer[ iPlayer ] <= 0 )
	{
		remove_task( iPlayer );
		UTIL_ColorChat( iPlayer , "%L" , iPlayer , "CLASS_SKILL_READY" );
		return;
	}
	
	g_iCooldownTimer[ iPlayer ]--	
	set_dhudmessage(200, 100, 0, -1.0, 0.94, 0, 1.0, 1.1, 0.0, 0.0);
	show_dhudmessage( iPlayer , "%L", iPlayer , "CLASS_SKILL_TIME", g_iCooldownTimer[ iPlayer ] );
}

stock UTIL_ColorChat(const id, const input[], any:...)
{
    new count = 1, players[32]
    static msg[191]
    vformat(msg, 190, input, 3)
    
    replace_all(msg, 190, "!g", "^4")
    replace_all(msg, 190, "!y", "^1")
    replace_all(msg, 190, "!team", "^3")
    
    if (id) players[0] = id; else get_players(players, count, "ch")
    {
        for (new i = 0; i < count; i++)
        {
            if (is_user_connected(players[i]))
            {
                message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText"), _, players[i]);
                write_byte(players[i]);
                write_string(msg);
                message_end();
            }
        }
    }
} 

stock UTIL_set_rendering(entity, fx = kRenderFxNone, r = 255, g = 255, b = 255, render = kRenderNormal, amount = 16)
{
	static Float:color[3];
	color[0] = float(r);
	color[1] = float(g);
	color[2] = float(b);
	
	set_pev(entity, pev_renderfx, fx);
	set_pev(entity, pev_rendercolor, color);
	set_pev(entity, pev_rendermode, render);
	set_pev(entity, pev_renderamt, float(amount));
}
stock client_printcolor(const id, const input[], any:...) // stock in client_printcolor
{
        new count = 1, players[32]
        static msg[191]
        vformat(msg, 190, input, 3)
        
        replace_all(msg, 190, "!g", "^4") // Green Color
        replace_all(msg, 190, "!y", "^1") // Default Color
        replace_all(msg, 190, "!t", "^3") // Team Color
        
        if (id) players[0] = id; else get_players(players, count, "ch") 
        {
                for ( new i = 0; i < count; i++ )
                {
                        if ( is_user_connected(players[i]) )
                        {
                                message_begin(MSG_ONE_UNRELIABLE, SayText, _, players[i])
                                write_byte(players[i]);
                                write_string(msg);
                                message_end();
                        }
                }
        }
}