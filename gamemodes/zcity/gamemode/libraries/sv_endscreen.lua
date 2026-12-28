util.AddNetworkString("ZB_EndScreen")

-- armor goes to the ragdoll right after this so save it before that
hook.Add("DoPlayerDeath", "ZB_EndScreen", function(ply)
	ply.EndScreenLook = zb.GetPlayerLook(ply)
end)

-- dont show these roles, the screen already shows it aswell
local plain_roles = {
	["Innocent"] = true, ["Bystander"] = true, ["Traitor"] = true, ["Murderer"] = true, ["Traitor Mario"] = true,
	["Hero Mario"] = true, ["Innocent Mario"] = true, ["Active Threat"] = true, ["Civilian"] = true, ["Terrorist"] = true,
	["Counter Terrorist"] = true, ["Bloodz"] = true, ["Groove"] = true, ["Rioter"] = true, ["Law Enforcement"] = true,
	["Fighter"] = true, ["Superfighter"] = true, ["Player"] = true, ["WHO ARE YOU?"] = true,
}

hook.Add("ZB_GettingRole", "ZB_EndScreen", function(ply, name)
	ply.EndScreenRole = !plain_roles[name] and name or nil
end)

hook.Add("ZB_PreRoundStart", "ZB_EndScreen", function()
	for _, ply in player.Iterator() do
		ply.EndScreenRole = nil
	end
end)

hook.Add("ZB_StartRound", "ZB_EndScreen", function()
	for _, ply in player.Iterator() do
		ply.RoundKills = 0
	end
end)

hook.Add("OnNPCKilled", "ZB_EndScreen", function(npc, attacker)
	if(IsValid(attacker) and attacker:IsPlayer())then
		attacker.RoundKills = (attacker.RoundKills or 0) + 1
	end
end)

-- layout is the name from zb.EndScreens in cl_endscreen.lua, info is whatever that layout needs
-- player_info(ply) is optional, its for extra stuff about that player
-- call it before the mode clears the roles, it shows up after 2 seconds
function zb.SendEndScreen(layout, info, player_info)
	local harm = {}

	for _, attackers in pairs(zb.HarmDone or {}) do
		for attacker, amount in pairs(attackers) do
			harm[attacker] = (harm[attacker] or 0) + amount
		end
	end

	local players = {}

	for _, ply in player.Iterator() do
		if(ply:Team() == TEAM_SPECTATOR or ply:Team() == TEAM_UNASSIGNED)then continue end

		local alive = ply:Alive()
		local color = ply:GetPlayerColor()
		local data = player_info and player_info(ply) or {}

		data.name = ply:GetNWString("PlayerName", "")
		data.nick = ply:Nick()
		data.sid = !ply:IsBot() and ply:SteamID64() or nil
		data.team = ply:Team()

		-- npc defense and hl2dm keep commander, medic and such in here
		local role = ply:GetNWString("PlayerRole", "")
		data.role = data.role or role != "" and role or ply.EndScreenRole
		data.alive = alive
		data.ent = ply:EntIndex()
		data.out = alive and ply.organism and ply.organism.incapacitated or nil
		data.cuffed = alive and ply:GetNetVar("handcuffed", false) or nil
		data.harm = harm[ply] or 0
		data.color = {color.x, color.y, color.z}
		data.look = !alive and ply.EndScreenLook or zb.GetPlayerLook(ply)

		players[#players + 1] = {ply, data}
	end

	info.layout = layout
	info.players = {}

	timer.Simple(2, function()
		-- the last kill counts a bit after the round ends so wait for it
		for i, entry in ipairs(players) do
			entry[2].kills = IsValid(entry[1]) and entry[1].RoundKills or 0
			info.players[i] = entry[2]
		end

		local data = util.Compress(util.TableToJSON(info))

		net.Start("ZB_EndScreen")
			net.WriteUInt(#data, 16)
			net.WriteData(data, #data)
		net.Broadcast()
	end)
end
