# Achievements Core (AMX Mod X / CS 1.6)

A reusable achievements system for CS 1.6 servers. Other plugins register
achievements and award progress through natives; this core handles storage
(nVault), unlock detection, HUD/sound notification, and an in-game
achievements viewer (MOTD).

## Files

- `achievements_core.sma` — the core plugin (compile this into `achievements_core.amxx`)
- `achievements_core.inc` — include file, drop into `scripting/include/` so other plugins can `#include <achievements_core>`
- `achievements_example.sma` — a sample plugin showing how to register achievements and award progress (optional, for reference)

## Install

1. Compile `achievements_core.sma` with the AMXX compiler (needs the `nvault` module enabled — it ships with AMXX by default).
2. Put `achievements_core.amxx` in `addons/amxmodx/plugins/`.
3. Put `achievements_core.inc` in `addons/amxmodx/scripting/include/`.
4. **Add it to `plugins.ini` ABOVE any plugin that registers achievements.**
   Natives are resolved at `plugin_init` time in load order, so the core
   must load first:
   ```
   achievements_core.amxx
   achievements_example.amxx
   my_other_stats_plugin.amxx
   ```
5. Optional: drop a custom unlock sound at `sound/misc/achievement_default.wav`
   (mono, 22050Hz recommended for CS 1.6 compatibility). If you don't add
   one, replace `DEFAULT_SOUND` in the .sma with a stock sound you know
   exists, or ship your own.

## How other plugins use it

```pawn
#include <achievements_core>

new g_achFirstBlood

public plugin_init()
{
    g_achFirstBlood = Achievement_Register(
        "first_blood", "First Blood", "Get your first kill", 1)
}

public SomeGameEvent(id)
{
    Achievement_AddProgress(id, g_achFirstBlood, 1)
}

// optional - fires for ANY achievement unlocked by ANY plugin
public Achievement_OnUnlock(id, achievement_id)
{
    // e.g. give a reward, announce it, etc.
}
```

See `achievements_core.inc` for the full native list:
`Achievement_Register`, `Achievement_AddProgress`, `Achievement_Unlock`,
`Achievement_IsUnlocked`, `Achievement_GetProgress`, `Achievement_GetMaxProgress`,
`Achievement_Reset`, `Achievement_GetCount`, `Achievement_GetInfo`.

## Player-facing

- Players type `/achievements` or `/achieve` in chat to open an MOTD page
  listing every registered achievement, their unlock status, and progress.
  This is built dynamically in memory each time — no HTML file on disk.
- On unlock: HUD message ("Achievement Unlocked! <name>") + a personal sound
  (per-achievement custom sound if registered, otherwise the default).

## Storage

One nVault record per player, keyed by SteamID, holding a compact
`id:progress:unlocked;id:progress:unlocked;...` string (only achievements
with nonzero progress or an unlock are stored, keeping records small).
Data loads on `client_authorized` and saves on unlock and on disconnect.

## Notes / things to adjust for your server

- `MAX_ACHIEVEMENTS` is 128 by default — raise it if you expect more.
- The unlock HUD position/color/duration is set in `DoUnlock()` via
  `set_hudmessage(...)` — tweak to match your server's style.
- If you want achievements tied to bots/console excluded, the natives
  already check `is_user_connected(id)`, but bots do count as connected
  players by default — filter with `is_user_bot(id)` in your own plugin
  if you don't want bots earning achievements.
