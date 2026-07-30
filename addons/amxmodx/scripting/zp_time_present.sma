/*================================================================================
=
=					Plugin: Time Present's
=					Version: 0.1
=					Version mod: Zombie Plague
=
=
=		Description:
=			- This is plugin add in game presents.
=			Presents are given every 3 min, 5 min, 10 min.
=
=		Defaults:
=			3 min - 3 Ammo Packs
=			5 min - 5 Ammo Packs
=			10 min - 10 Ammo Packs
=
=
=================================================================================*/

#include <amxmodx>
#include <zombieplague>

/*================================================================================
 [Macros]
=================================================================================*/

#define SMALL				10
#define AVERAGE			20
#define LARGE				30

/*================================================================================
 [Plugin Init]
=================================================================================*/

public plugin_init()
{
	register_plugin("Time Presents", "1.0", "MasteX")
}

/*================================================================================
 [Set Tasks]
=================================================================================*/

public client_putinserver(id)
{
	set_task(600.0, "small_present", id)
	set_task(1200.0, "average_present", id)
	set_task(1800.0, "large_present", id)
}

/*================================================================================
 [Remove Task]
=================================================================================*/

public client_disconnect(id)
{
	if(task_exists(id))
		remove_task(id)
}

/*================================================================================
 [Give Presents]
=================================================================================*/

public small_present(id)
{
	zp_set_user_ammo_packs(id, zp_get_user_ammo_packs(id) + SMALL)
	client_printcolor(id, "^4[PGL-Zombie] ^1You got ^4%d ammo packs^1, for that play on this server for^4 10 minutes.", SMALL)
}

public average_present(id)
{
	zp_set_user_ammo_packs(id, zp_get_user_ammo_packs(id) + AVERAGE)
	client_printcolor(id, "^4[PGL-Zombie] ^1You got ^4%d ammo packs^1, for that play on this server for^4 20 minutes.", AVERAGE)
}

public large_present(id)
{
	zp_set_user_ammo_packs(id, zp_get_user_ammo_packs(id) + LARGE)
	client_printcolor(id, "^4[PGL-Zombie] ^1You got ^4%d ammo packs^1, for that play on this server for^4 30 minutes.", LARGE)
}

/*================================================================================
 [Stock]
=================================================================================*/

stock client_printcolor(const id, const input[], any:...)
{
	new iCount = 1, iPlayers[32]
	static szMsg[191]

	vformat(szMsg, charsmax(szMsg), input, 3)
	replace_all(szMsg, 190, "/g", "^4")
	replace_all(szMsg, 190, "/y", "^1")
	replace_all(szMsg, 190, "/ctr", "^1")
	replace_all(szMsg, 190, "/w", "^0")

	if(id) iPlayers[0] = id
	else get_players(iPlayers, iCount, "ch")
	for (new i = 0; i < iCount; i++)
	{
		if(is_user_connected(iPlayers[i]))
		{
			message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText"), _, iPlayers[i])
			write_byte(iPlayers[i])
			write_string(szMsg)
			message_end()
		}
	}
}
