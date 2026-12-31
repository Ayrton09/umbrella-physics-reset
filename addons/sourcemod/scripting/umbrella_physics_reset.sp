/*
 * Umbrella Physics Reset
 *
 * Some maps change the server's physics settings and the game never puts them
 * back, so the next maps play with broken physics until a restart. This plugin
 * restores those settings on every map change, or right away with a command.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

#include <sourcemod>

#pragma semicolon 1
#pragma newdecls required

#define PLUGIN_VERSION "1.0.0"

#define PREFIX "[Physics] "

#define VALUE_LENGTH 32

public Plugin myinfo =
{
	name        = "Umbrella Physics Reset",
	author      = "Ayrton09",
	description = "Restores the physics settings that maps leave changed",
	version     = PLUGIN_VERSION,
	url         = "https://github.com/Ayrton09/umbrella-physics-reset"
};

static const char g_Names[][] =
{
	"phys_timescale",
	"phys_pushscale",
	"sv_turbophysics",
	"sv_gravity"
};

ConVar g_Settings[sizeof(g_Names)];

// What each setting is once the server configs have run, before the map changes it.
char g_ServerValues[sizeof(g_Names)][VALUE_LENGTH];

// Loaded mid-map: the current values may already be the map's, so they are not trusted.
bool g_LateLoad;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	g_LateLoad = late;
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("umbrella_physics_reset.phrases");
	RegAdminCmd("sm_resetphysics", Command_ResetPhysics, ADMFLAG_GENERIC, "Restores the physics settings that the map changed");

	for (int i = 0; i < sizeof(g_Names); i++)
	{
		g_Settings[i] = FindConVar(g_Names[i]);

		if (g_Settings[i] == null)
		{
			LogMessage("This game has no %s, it will be skipped.", g_Names[i]);
			continue;
		}

		g_Settings[i].GetDefault(g_ServerValues[i], sizeof(g_ServerValues[]));
	}
}

// Runs after server.cfg and before the map's own logic.
public void OnConfigsExecuted()
{
	if (g_LateLoad)
	{
		return;
	}

	for (int i = 0; i < sizeof(g_Names); i++)
	{
		if (g_Settings[i] != null)
		{
			g_Settings[i].GetString(g_ServerValues[i], sizeof(g_ServerValues[]));
		}
	}
}

// Back to the game defaults: the next map's server.cfg then sets the server's own values.
public void OnMapEnd()
{
	char left[256];

	for (int i = 0; i < sizeof(g_Names); i++)
	{
		if (g_Settings[i] == null)
		{
			continue;
		}

		if (IsChanged(i))
		{
			char value[VALUE_LENGTH];
			g_Settings[i].GetString(value, sizeof(value));
			Format(left, sizeof(left), "%s%s%s %s (server: %s)", left, left[0] ? ", " : "", g_Names[i], value, g_ServerValues[i]);
		}

		g_Settings[i].RestoreDefault();
		g_Settings[i].GetDefault(g_ServerValues[i], sizeof(g_ServerValues[]));
	}

	if (left[0])
	{
		char map[PLATFORM_MAX_PATH];
		GetCurrentMap(map, sizeof(map));
		LogMessage("Map %s ended with changed physics settings: %s", map, left);
	}

	g_LateLoad = false;
}

Action Command_ResetPhysics(int client, int args)
{
	char restored[256];

	for (int i = 0; i < sizeof(g_Names); i++)
	{
		if (g_Settings[i] == null || !IsChanged(i))
		{
			continue;
		}

		char value[VALUE_LENGTH];
		g_Settings[i].GetString(value, sizeof(value));
		Format(restored, sizeof(restored), "%s%s%s %s -> %s", restored, restored[0] ? ", " : "", g_Names[i], value, g_ServerValues[i]);
		g_Settings[i].SetString(g_ServerValues[i]);
	}

	if (!restored[0])
	{
		// The server console always gets English.
		if (client == 0)
		{
			PrintToServer(PREFIX ... "The physics settings are already normal.");
		}
		else
		{
			ReplyToCommand(client, PREFIX ... "%t", "UPR Nothing");
		}

		return Plugin_Handled;
	}

	if (client == 0)
	{
		PrintToServer(PREFIX ... "Restored: %s", restored);
		ShowConsoleActivity();
	}
	else
	{
		ReplyToCommand(client, PREFIX ... "%t", "UPR Restored", restored);
		ShowActivity2(client, PREFIX, "%t", "UPR Activity");
	}

	LogAction(client, -1, "\"%L\" restored the physics settings: %s", client, restored);
	return Plugin_Handled;
}

// ShowActivity2 would also print the notice on the server console, in the server's language.
void ShowConsoleActivity()
{
	char name[MAX_NAME_LENGTH];

	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && FormatActivitySource(0, i, name, sizeof(name)))
		{
			PrintToChat(i, PREFIX ... "%s: %T", name, "UPR Activity", i);
		}
	}
}

bool IsChanged(int index)
{
	return g_Settings[index].FloatValue != StringToFloat(g_ServerValues[index]);
}
