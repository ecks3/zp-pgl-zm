#include <amxmodx>
#include <amxmisc>
new const PREFIX[] = "[PGL-Zombie]";

native zp_set_user_ammo_packs(x, y);
native zp_get_user_ammo_packs(x);

enum CC_Colors
{
	YELLOW = 1,	// 1; Yellow;		^x01;	default
	GREEN,		// 2; Green;		^x04
	TEAM_COLOR,	// 3; Red, Blue, Grey;	^x03;	teamcolor(t;ct;spec)
	GREY,		// 4; Grey;		Spectator Color
	RED,		// 5; Red;		Terrorist Color
	BLUE,		// 6; Blue;	Counter-Terrorist Color
}

new CC_TeamName[][] =
{
	"",
	"TERRORIST",
	"CT",
	"SPECTATOR"
};



public ColorChat(id, CC_Colors:type, const msg[], {Float,Sql,Result,_}:...)
{
	if (get_playersnum() < 1)
	{
		return;
	}
	static CC_message[256];
	switch(type)
	{
		case YELLOW:
		{
			CC_message[0] = 0x01;
		}
		case GREEN:
		{
			CC_message[0] = 0x04;
		}
		default:
		{
			CC_message[0] = 0x03;
		}
	}
	vformat(CC_message[1], 251, msg, 4);
	CC_message[192] = '^0';
	new CC_team, CC_ColorChange, index, MSG_Type;
	if (!id)
	{
		index = CC_FindPlayer();
		MSG_Type = MSG_ALL;
	}
	else
	{
		MSG_Type = MSG_ONE;
		index = id;
	}
	CC_team = get_user_team(index);
	CC_ColorChange = CC_ColorSelection(index, MSG_Type, type);
	CC_ShowColorMessage(index, MSG_Type, CC_message);
	if (CC_ColorChange)
	{
		CC_TeamInfo(index, MSG_Type, CC_TeamName[CC_team]);
	}
}

CC_ShowColorMessage(index, type, message[])
{
	static CC_SayText;
	if (!CC_SayText)
	{
		CC_SayText = get_user_msgid("SayText");
	}
	message_begin(type, CC_SayText, _, index);
	write_byte(index);
	write_string(message);
	message_end();
}

CC_TeamInfo(index, type, team[])
{
	static CC_TeamInfo;
	if (!CC_TeamInfo)
	{
		CC_TeamInfo = get_user_msgid("TeamInfo");
	}
	message_begin(type, CC_TeamInfo, _, index);
	write_byte(index);
	write_string(team);
	message_end();
	return 1;
}

CC_ColorSelection(index, type, CC_Colors:Type)
{
	switch(Type)
	{
		case RED:
		{
			return CC_TeamInfo(index, type, CC_TeamName[1]);
		}
		case BLUE:
		{
			return CC_TeamInfo(index, type, CC_TeamName[2]);
		}
		case GREY:
		{
			return CC_TeamInfo(index, type, CC_TeamName[0]);
		}
	}
	return 0;
}

CC_FindPlayer()
{
	new index = -1;
	while(index <= get_maxplayers())
	{
		if (is_user_connected(++index))
		{
			return index;
		}
	}
	return -1;
}
public plugin_init()
{
	register_plugin("Public Give Ammo Command", "1.0", "X3");
	register_concmd("say", "CatchSay", 0, "say /donate <name> <ammo>");
	register_concmd("say_team", "CatchSay", 0, "say /donate <name> <ammo>");
}

public CatchSay(id, level, cid)
{
	if (!cmd_access(id, level, cid, 2))
	{
		return PLUGIN_HANDLED;
	}
	static text[81], argument1[6], argument2[32], argument3[4], argument4[5];
	read_args(text, 80);
	remove_quotes(text);
	argument1[0] = '^0';
	argument2[0] = '^0';
	argument3[0] = '^0';
	argument4[0] = '^0';
	parse(text, argument1, 5, argument2, 31, argument3, 3, argument4, 4);
	if (argument4[0] == 0)
	{
		if (equali(argument1, "/donate", 5))
		{
			new player = cmd_target(id, argument2, CMDTARGET_NO_BOTS);
			if (!player)
			{
				ColorChat(id, RED, "%s^x01 Player not found!", PREFIX);
				return PLUGIN_HANDLED;
			}
			if (player == id)
			{
				ColorChat(id, RED, "%s^x01 You can't give ammo packs to yourself!", PREFIX);
				return PLUGIN_HANDLED;
			}
			if (equal(argument3, "")
			|| equal(argument3, "0"))
			{
				ColorChat(id, RED, "%s^x01 You can't give^x04 0^x01 ammo packs!", PREFIX);
				return PLUGIN_HANDLED;
			}
			if (isdigit(argument3[0])
			|| isdigit(argument3[0]) && isdigit(argument3[1])
			|| isdigit(argument3[0]) && isdigit(argument3[1]) && isdigit(argument3[2]))
			{
				new value = str_to_num(argument3);
				if (zp_get_user_ammo_packs(id) < value)
				{
					ColorChat(id, RED, "%s^x01 You have^x04 %d^x01 ammo packs and you want to give^x04 %d^x01 ammo packs",\
					PREFIX, zp_get_user_ammo_packs(id), value);
					return PLUGIN_HANDLED;
				}
				new name[32], name2[32];
				get_user_name(id, name, 31);
				get_user_name(player, name2, 31);
				ColorChat(0, RED, "%s^x04 %s^x01 gave^x03 %d^x01 ammo packs to^x04 %s", PREFIX, name, value, name2);
				zp_set_user_ammo_packs(id, zp_get_user_ammo_packs(id) - value);
				zp_set_user_ammo_packs(player, zp_get_user_ammo_packs(player) + value);
				return PLUGIN_CONTINUE;
			}
		}
	}
	return PLUGIN_CONTINUE;
}