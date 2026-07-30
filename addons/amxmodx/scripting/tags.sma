#include <amxmodx>

public plugin_init()
{
    register_clcmd("say", "SayHook");
}

public SayHook(id)
{
    new szName[32]; get_user_name(id, szName, 31);

    new szText[128];
    read_args(szText, 127);
    remove_quotes(szText)
    trim(szText)

    if(!szText[0])
        return PLUGIN_CONTINUE

  //  if(containi(szName, "[PGL-Zombie]"))

    new szStringName[32]
    formatex(szStringName, charsmax(szStringName), "%s", szName);
    if(containi(szStringName, "[PGL-Zombie]") != -1)
    {
        replace(szStringName, charsmax(szStringName), "[PGL-Zombie]", "[^4PGL-Zombie^1]")
        client_print_color(0, print_team_red, "%s ^3%s^1 : %s", is_user_alive(id) ? "^1" : "^1*DEAD*^1", szStringName, szText);
        return PLUGIN_HANDLED
    }
    return PLUGIN_CONTINUE
}
