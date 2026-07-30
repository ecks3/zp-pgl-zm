#include <amxmodx>
#include <csx>
#include <amxmisc>
#include <zombieplague>

#define PLUGIN "Infection CD"
#define VERSION "1.3"
#define AUTHOR "PGL-Zombie"
#pragma compress 1

new countdown_timer, cvar_countdown_sound;
new g_msgsync;
const TASK_ID = 1607683;
public plugin_init()
{
	register_plugin(PLUGIN, VERSION, AUTHOR);	
	register_event("HLTV", "event_round_start", "a", "1=0", "2=0");
	register_dictionary("zp_countdown_remix.txt");
	
	//needed for smooth countdown display
	g_msgsync = CreateHudSyncObj();
	
	//cvars
	cvar_countdown_sound = register_cvar("countdown_sound", "1"); //1 to enable, 0 to disable

}

public zp_round_started(gamemode, id)
{
	if (task_exists(TASK_ID))
		remove_task(TASK_ID)
}

public event_round_start()
{
	//bugfix
	
	if (task_exists(TASK_ID))
		remove_task(TASK_ID);
	
	countdown_timer = get_cvar_num("zp_delay") - 1;
	set_task(4.0, "countdown", TASK_ID);
}

public countdown()
{	
	new speak[16][] = { 
	"",
	"fvox/one.wav", 
	"fvox/two.wav", 
	"fvox/three.wav", 
	"fvox/four.wav", 
	"fvox/five.wav", 
	"fvox/six.wav", 
	"fvox/seven.wav", 
	"fvox/eight.wav", 
	"fvox/nine.wav",
	"fvox/ten.wav",
	"fvox/eleven.wav",
	"fvox/twelve.wav",
	"fvox/thirteen.wav",
	"fvox/fourteen.wav",
	"fvox/fifteen.wav"
	}

	if (countdown_timer > 1)
	{ 
		//emit_sound(0, CHAN_VOICE, speak[countdown_timer-1], 1.0, ATTN_NORM, 0, PITCH_NORM);
		if (cvar_countdown_sound != 0)
			client_cmd(0, "spk %s", speak[countdown_timer-1]);
			
		set_hudmessage(179, 0, 0, -1.0, 0.28, 2, 0.02, 1.0, 0.01, 0.1, 10);	
		if (countdown_timer != 1)
			ShowSyncHudMsg(0, g_msgsync, "%L", LANG_PLAYER, "COUNTDOWN_MSG", countdown_timer-1); //the new way
	}
	--countdown_timer;
		
	if(countdown_timer >= 1)
        set_task(1.0, "countdown", TASK_ID);
	else if (task_exists(TASK_ID))
		remove_task(TASK_ID);
}

/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang1049\\ f0\\ fs16 \n\\ par }
*/