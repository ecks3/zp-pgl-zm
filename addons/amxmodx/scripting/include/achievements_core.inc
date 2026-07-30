#if defined _ach_core_included
	#endinput
#endif
#define _ach_core_included

/**
 * Maximum length (including null terminator) for the display name,
 * description and short_name buffers used by ach_get_info().
 * Keep these in sync with the values defined in ach_core.sma.
 */
#define ACH_MAX_NAME 64
#define ACH_MAX_DESC 128
#define ACH_MAX_SHORT 32

/**
 * Called whenever a player unlocks an achievement.
 *
 * @param id                Player index
 * @param achievement_id    Achievement ID that was unlocked
 *
 * @noreturn
 */
forward Ach_Unlocked(id, achievement_id);

/**
 * Registers a new achievement. Should be called from plugin_init() /
 * plugin_precache() of the plugin that owns the achievement.
 *
 * @param short_name        Unique short identifier (max 31 chars, no spaces recommended)
 * @param display_name      Name shown to players (max 63 chars)
 * @param desc              Description shown in the MOTD (max 127 chars)
 * @param max_progress      Progress required to unlock (minimum 1)
 * @param sound             Optional custom unlock sound path, no .wav extension
 *                          and no leading slash (default: plugin's built-in sound)
 * @param icon              Optional icon URL (http:// or https://) shown next
 *                          to the achievement in the MOTD (default: none)
 *
 * @return                  Achievement ID (0-based) on success,
 *                          -1 if the list is full or short_name is a duplicate
 */
native ach_register(const short_name[], const display_name[], const desc[], max_progress, const sound[] = "", const icon[] = "");

/**
 * Adds progress to an achievement for a player.
 *
 * @param id             Client index
 * @param achievement_id Achievement ID (as returned by ach_register)
 * @param amount          Amount of progress to add
 * @param percentage      1 (default) = only announce every 10% milestone
 *                        0 = announce on every progress call for this achievement
 *
 * @return New progress value, or -1 on failure
 */
native ach_add_prog(id, achievement_id, amount = 1, percentage = 0);

/**
 * Immediately unlocks an achievement for a player, regardless of current
 * progress. Sets progress to max_progress.
 *
 * @param id                Player index
 * @param achievement_id    Achievement ID
 *
 * @return                  1 on success, 0 on failure (invalid player/achievement_id,
 *                          or already unlocked)
 */
native ach_unlock(id, achievement_id);

/**
 * Checks whether a player has unlocked a given achievement.
 *
 * @param id                Player index
 * @param achievement_id    Achievement ID
 *
 * @return                  1 if unlocked, 0 if not (or invalid player/achievement_id)
 */
native ach_isunlocked(id, achievement_id);

/**
 * Gets a player's current progress toward an achievement.
 *
 * @param id                Player index
 * @param achievement_id    Achievement ID
 *
 * @return                  Current progress value, 0 if invalid player/achievement_id
 */
native ach_get_prog(id, achievement_id);

/**
 * Gets the max progress (progress required to unlock) of an achievement.
 *
 * @param achievement_id    Achievement ID
 *
 * @return                  Max progress value, 0 if achievement_id is invalid
 */
native ach_get_max_prog(achievement_id);

/**
 * Resets a player's progress/unlock state for one achievement, or all of them.
 *
 * @param id                Player index
 * @param achievement_id    Achievement ID to reset, or -1 to reset all achievements
 *
 * @return                  1 on success, 0 on failure (invalid player, or invalid
 *                          achievement_id that isn't -1)
 */
native ach_reset(id, achievement_id);

/**
 * Gets the total number of registered achievements.
 *
 * @return                  Number of registered achievements
 */
native ach_get_count();

/**
 * Sets or updates the icon URL for an already-registered achievement.
 *
 * @param achievement_id    Achievement ID returned by ach_register()
 * @param icon              Image URL (http:// or https://) shown in the MOTD panel
 *
 * @return                  1 on success, 0 if achievement_id is invalid
 */
native ach_set_icon(achievement_id, const icon[]);

/**
 * Retrieves display name, description and max progress for an achievement.
 *
 * @param achievement_id    Achievement ID
 * @param name              Buffer to store the display name
 * @param name_len          Size of the name buffer (use charsmax(name))
 * @param desc              Buffer to store the description
 * @param desc_len          Size of the desc buffer (use charsmax(desc))
 * @param max_progress      Variable (by reference) to store max progress into
 *
 * @return                  1 on success, 0 if achievement_id is invalid
 */
native ach_get_info(achievement_id, name[], name_len, desc[], desc_len, &max_progress);
