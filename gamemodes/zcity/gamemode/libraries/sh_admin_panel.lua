-- everything thats in the F6 admin panel, the server part is in sv_admin_panel.lua
-- Tab is where it shows, State makes it a switch, Percent makes it a slider, Red is for the bad ones, Super is only for superadmins
-- Ask opens a text box first, Confirm asks if youre sure, Everyone means you can use it on all players at once
zb.AdminActions = {
	{ID = "endround", Name = "End round", Tab = "Round"},
	{ID = "roundstop", Name = "Never end round", Tab = "Round", State = true},
	{ID = "addtime", Name = "Add 1 minute", Tab = "Round"},

	{ID = "god", Name = "God mode", Tab = "Me", State = true},
	{ID = "cloak", Name = "Invisible", Tab = "Me", State = true},
	{ID = "noclip", Name = "Noclip", Tab = "Me", State = true},
	{ID = "ammo", Name = "Endless ammo", Tab = "Me", State = true},
	{ID = "healme", Name = "Heal me", Tab = "Me"},
	{ID = "respawnme", Name = "Respawn me", Tab = "Me"},

	{ID = "karma", Name = "Karma", Tab = "Players", Everyone = true, Karma = true},
	{ID = "respawn", Name = "Respawn", Tab = "Players", Everyone = true},
	{ID = "heal", Name = "Heal", Tab = "Players", Everyone = true},
	{ID = "godplayer", Name = "God mode", Tab = "Players"},
	{ID = "bring", Name = "Bring", Tab = "Players", Everyone = true},
	{ID = "goto", Name = "Go to", Tab = "Players"},
	{ID = "sendback", Name = "Send back", Tab = "Players", Everyone = true},
	{ID = "freeze", Name = "Freeze", Tab = "Players", Everyone = true},
	{ID = "unfreeze", Name = "Unfreeze", Tab = "Players", Everyone = true},
	{ID = "knock", Name = "Knock down", Tab = "Players", Everyone = true},
	{ID = "give", Name = "Give item", Tab = "Players", Everyone = true},
	{ID = "strip", Name = "Take weapons", Tab = "Players", Confirm = true},
	{ID = "class", Name = "Set class", Tab = "Players"},
	{ID = "message", Name = "Message", Tab = "Players", Everyone = true, Ask = "What should it say?"},
	{ID = "lightning", Name = "Lightning", Tab = "Players", Red = true, Super = true, Confirm = true},
	{ID = "kill", Name = "Kill", Tab = "Players", Red = true, Confirm = true},
	{ID = "kick", Name = "Kick", Tab = "Players", Red = true, Ask = "Reason for the kick?"},

	{ID = "laststand", Name = "Last stand chance", Tab = "Server", Percent = true},
	{ID = "timer", Name = "Show a timer", Tab = "Server", Ask = "Seconds and text, like: 60 Survive"},
	{ID = "mapvote", Name = "Start map vote", Tab = "Server", Confirm = true},
	{ID = "cleanbodies", Name = "Remove bodies", Tab = "Server"},
	{ID = "cleanguns", Name = "Remove dropped guns", Tab = "Server"},
	{ID = "cleanblood", Name = "Clean blood", Tab = "Server"},
	{ID = "addbot", Name = "Add a bot", Tab = "Server", Super = true},
	{ID = "kickbots", Name = "Kick all bots", Tab = "Server", Super = true},
	{ID = "changemap", Name = "Change map", Tab = "Server", Super = true},

	-- these are in the modes window
	{ID = "setmode", Tab = "Modes"},
	{ID = "alwaysmode", Tab = "Modes"},
	{ID = "modechance", Tab = "Modes"},
	{ID = "queueadd", Tab = "Modes"},
	{ID = "queueremove", Tab = "Modes"},
	{ID = "queuemove", Tab = "Modes"},
	{ID = "queuenew", Tab = "Modes"},

	-- and these in the karma settings
	{ID = "karmaon", Tab = "Karma"},
	{ID = "karmatell", Tab = "Karma"},
	{ID = "karmamax", Tab = "Karma"},
}

zb.AdminActionsByID = {}

for _, action in ipairs(zb.AdminActions) do
	zb.AdminActionsByID[action.ID] = action
end

function zb.CanUseAdminAction(ply, action)
	if(action.Super)then return ply:IsSuperAdmin() end

	return ply:IsAdmin()
end

-- normal admins cant mess with superadmins
function zb.CanAdminTarget(ply, target)
	return ply == target or ply:IsSuperAdmin() or !target:IsSuperAdmin()
end

-- what you can give from the menu
function zb.CanAdminGive(class)
	if(weapons.GetStored(class))then return zb.WeaponExists(class) end

	return scripted_ents.GetStored(class) != nil and (string.StartsWith(class, "ent_armor_") or string.StartsWith(class, "ent_ammo_"))
end
