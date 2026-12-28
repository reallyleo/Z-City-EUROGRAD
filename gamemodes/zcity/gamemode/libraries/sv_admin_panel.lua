util.AddNetworkString("zb_admin_action")
util.AddNetworkString("zb_admin_state")
util.AddNetworkString("zb_admin_maps")

local Actions = {}

-- where you were before somebody brought you or you went to somebody
local old_pos = {}

local function MoveTo(ply, pos)
	if(IsValid(ply.FakeRagdoll))then
		hg.FakeUp(ply, true, true)
	end

	if(ply:InVehicle())then
		ply:ExitVehicle()
	end

	old_pos[ply] = ply:GetPos()
	ply:SetPos(pos)
	ply:SetVelocity(-ply:GetVelocity())
end

local function IsSpotTaken(pos)
	for _, ply in player.Iterator() do
		if(ply:Alive() and ply:GetPos():DistToSqr(pos) < 40 ^ 2)then return true end
	end

	return false
end

-- finds a free spot around someone so you dont get stuck in each other
local function FindSpot(center, start)
	local mins, maxs = Vector(-16, -16, 0), Vector(16, 16, 72)
	local origin = center:GetPos()

	for i = 0, 47 do
		local angle = Angle(0, center:EyeAngles().y + (start or 0) + i * 45, 0)
		local pos = origin + angle:Forward() * (60 + math.floor(i / 8) * 45) + vector_up * 4
		local wall = util.TraceLine({start = origin + vector_up * 40, endpos = pos + vector_up * 40, filter = player.GetAll()})
		local tr = util.TraceHull({start = pos, endpos = pos, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID})

		if(!wall.Hit and !tr.Hit and util.IsInWorld(pos) and !IsSpotTaken(pos))then return pos end
	end

	return origin
end

--\\Round
function Actions.endround()
	zb:EndRound()
end

function Actions.roundstop()
	zb.RoundEndStopped = !zb.RoundEndStopped
end

function Actions.addtime()
	hg.UpdateRoundTime(zb.ROUND_TIME + 60)
end
--//

--\\Me
function Actions.god(ply)
	COMMANDS.zc_god[1](ply)
end

function Actions.cloak(ply)
	COMMANDS.zc_cloak[1](ply)
end

function Actions.noclip(ply)
	if(!ply:Alive() or IsValid(ply.FakeRagdoll))then return "Stand up first." end

	ply:SetMoveType(ply:GetMoveType() == MOVETYPE_NOCLIP and MOVETYPE_WALK or MOVETYPE_NOCLIP)
end

function Actions.ammo(ply)
	ply.AdminEndlessAmmo = !ply.AdminEndlessAmmo
end

timer.Create("zb_admin_ammo", 0.5, 0, function()
	for _, ply in player.Iterator() do
		if(!ply.AdminEndlessAmmo or !ply:Alive())then continue end

		local wep = ply:GetActiveWeapon()
		if(!IsValid(wep) or wep:GetMaxClip1() <= 0)then continue end

		local ammo = wep:GetPrimaryAmmoType()

		if(ammo >= 0 and ply:GetAmmoCount(ammo) < wep:GetMaxClip1() * 2)then
			ply:SetAmmo(wep:GetMaxClip1() * 2, ammo)
		end
	end
end)

function Actions.healme(ply)
	hg.organism.Clear(ply.organism)
end

function Actions.respawnme(ply)
	return Actions.respawn(ply, ply)
end
--//

--\\Players
function Actions.respawn(ply, target)
	if(target:Team() == TEAM_SPECTATOR)then return target:Nick() .. " is a spectator." end

	target:Spawn()
	ApplyAppearance(target, nil, nil, nil, true)
	target:Give("weapon_hands_sh")
	target:SelectWeapon("weapon_hands_sh")
end

function Actions.heal(ply, target)
	hg.organism.Clear(target.organism)
end

function Actions.godplayer(ply, target)
	target.organism.godmode = !target.organism.godmode

	return target:Nick() .. (target.organism.godmode and " has god mode now." or " doesn't have god mode anymore.")
end

function Actions.bring(ply, target, arg, index)
	if(target == ply or !target:Alive())then return end

	MoveTo(target, FindSpot(ply, index * 45))
end

Actions["goto"] = function(ply, target)
	if(target == ply)then return end

	MoveTo(ply, FindSpot(target, 180))
end

function Actions.sendback(ply, target)
	if(!old_pos[target] or !target:Alive())then return end

	MoveTo(target, old_pos[target])
	old_pos[target] = nil
end

function Actions.freeze(ply, target, arg, index, everyone)
	if(everyone and target == ply)then return end

	target:Freeze(true)
end

function Actions.unfreeze(ply, target)
	target:Freeze(false)
end

function Actions.knock(ply, target, arg, index, everyone)
	if((everyone and target == ply) or !target:Alive())then return end

	hg.LightStunPlayer(target, 5)
end

function Actions.give(ply, target, class)
	if(!target:Alive() or !zb.CanAdminGive(class))then return end

	local ent = target:Give(class)
	if(!IsValid(ent))then return target:Nick() .. " can't get this." end

	ent:Use(target)
end

function Actions.strip(ply, target)
	target:StripWeapons()
	target:Give("weapon_hands_sh")
end

Actions["class"] = function(ply, target, class)
	if(!target:Alive() or !player.classList[class])then return end

	target:SetPlayerClass(class)
end

function Actions.message(ply, target, text)
	target:Notify(text, 0)
end

-- a number or reset, reset gives everyone their own max
function Actions.karma(ply, target, value, index, everyone)
	local reset = value == "reset"
	value = reset and karmaGetMaxForPlayer(target) or tonumber(value)
	if(!value or value != value)then return "That's not a number." end

	value = math.Clamp(math.Round(value), -60, karmaGetMaxForPlayer(target))

	target.Karma = value
	target:SetNetVar("Karma", value)
	target:guilt_SetValue(value)

	-- only say it once for everyone
	if(everyone and ply.LastKarmaTold == CurTime())then return end
	ply.LastKarmaTold = CurTime()

	zb.KarmaBroadcast(ply:Nick() .. (reset and " reset the karma of " or " set the karma of ") .. (everyone and "everyone" or target:Nick()) .. (reset and everyone and "" or " to " .. value))
end

function Actions.lightning(ply, target)
	if(!target:Alive())then return end

	-- same as the punish command, but that one searches by name so it could hit somebody else
	local ent = hg.GetCurrentCharacter(target)

	for _, name in ipairs({"AnotherLightningEffect", "PunishLightningEffect"}) do
		net.Start(name)
			net.WriteEntity(ent)
		net.Broadcast()
	end

	ent:EmitSound("snd_jack_hmcd_lightning.wav")

	local dmg = DamageInfo()
	dmg:SetDamage(1000)
	dmg:SetAttacker(game.GetWorld()) -- so you dont lose karma for it
	dmg:SetInflictor(game.GetWorld())
	dmg:SetDamageType(DMG_SHOCK)
	ent:TakeDamageInfo(dmg)
end

function Actions.kill(ply, target)
	if(target:Alive())then target:Kill() end
end

function Actions.kick(ply, target, reason)
	if(target == ply)then return "You can't kick yourself." end

	target:Kick(reason != "" and reason or "Kicked by an admin")
end
--//

--\\Server
function Actions.timer(ply, target, text)
	local seconds, title = string.match(text, "^%s*(%d+)%s*(.*)$")
	seconds = tonumber(seconds)

	if(!seconds or seconds < 1)then return "Write the seconds first, like: 60 Survive" end

	hg.AdminTools:Timer(title, math.min(seconds, 3600))
end

function Actions.laststand(ply, target, text)
	local chance = tonumber(text)

	if(!chance or chance < 0 or chance > 100)then return "Write a number from 0 to 100." end

	RunConsoleCommand("hg_laststand_chance", tostring(math.Round(chance)))

	return "Last stand chance is " .. math.Round(chance) .. "% now."
end

function Actions.mapvote()
	zb.StartRTV(20)
end

function Actions.cleanbodies()
	local keep = {}

	-- the ones that are just knocked out are ragdolls too
	for _, ply in player.Iterator() do
		if(ply:Alive() and IsValid(ply.FakeRagdoll))then keep[ply.FakeRagdoll] = true end
	end

	local count = 0

	for _, ent in ipairs(ents.FindByClass("prop_ragdoll")) do
		if(keep[ent] or ent:CreatedByMap() or !ent.organism)then continue end

		ent:Remove()
		count = count + 1
	end

	return "Removed " .. count .. " bodies."
end

function Actions.cleanguns()
	local count = 0

	for _, ent in ipairs(ents.FindByClass("weapon_*")) do
		-- the ones with a parent are inside of a body
		if(!ent:IsWeapon() or IsValid(ent:GetOwner()) or IsValid(ent:GetParent()) or ent:CreatedByMap())then continue end

		ent:Remove()
		count = count + 1
	end

	return "Removed " .. count .. " guns."
end

function Actions.cleanblood()
	for _, ply in player.Iterator() do
		ply:SendLua("RunConsoleCommand('r_cleardecals')")
	end
end

function Actions.addbot()
	if(game.MaxPlayers() <= player.GetCount())then return "The server is full." end

	RunConsoleCommand("bot")
end

function Actions.kickbots()
	for _, bot in ipairs(player.GetBots()) do
		bot:Kick()
	end
end

function Actions.changemap(ply, target, map)
	if(!file.Exists("maps/" .. map .. ".bsp", "GAME"))then return "This map isn't on the server." end

	PrintMessage(HUD_PRINTTALK, "Changing the map to " .. map .. "...")

	timer.Simple(3, function()
		RunConsoleCommand("changelevel", map)
	end)
end
--//

--\\Modes
local function GetModeInfo(key)
	for _, info in ipairs(zb.GetModesInfo()) do
		if(info.key == key)then return info end
	end
end

local function SendModes()
	for _, admin in ipairs(zb.GetAllAdmins()) do
		zb.SendModesInfoToClient(admin)
		zb.SendRoundListToClient(admin)
	end
end

local function GetAlways()
	local mode = GetConVar("zb_forcemode"):GetString()

	return mode != "" and mode != "random" and mode or nil
end

function Actions.setmode(ply, target, key)
	if(!GetModeInfo(key))then return end

	NextRound(key)
	SendModes()
end

function Actions.alwaysmode(ply, target, key)
	if(key == "random")then
		GetConVar("zb_forcemode"):SetString("random")

		-- back to the queue
		if(#zb.RoundList == 0)then
			zb.RerollChances()
		else
			NextRound(table.remove(zb.RoundList, 1))
		end
	elseif(GetModeInfo(key))then
		-- puts the next one back so its not lost
		if(!GetAlways() and zb.nextround)then table.insert(zb.RoundList, 1, zb.nextround) end

		GetConVar("zb_forcemode"):SetString(key)
		NextRound(key)
	end

	SendModes()
end

-- you set how many percent it should be, so this finds the chance that fits the other modes
function Actions.modechance(ply, target, text)
	local key, percent = string.match(text, "^(%S+) (%d+)$")
	local info = key and GetModeInfo(key)
	percent = math.min(tonumber(percent) or 0, 99)

	if(!info or !info.onmap)then return end

	local others = 0

	for name, chance in pairs(zb.GetModesChances()) do
		if(name != key)then others = others + chance end
	end

	zb.ModesChances[zb.GetChanceKey(key)] = percent == 0 and 0 or others <= 0 and 0.1 or math.max(math.Round(others * percent / (100 - percent), 4), 0.0001)
	file.Write("zbattle/modeschances.json", util.TableToJSON(zb.ModesChances, true))

	SendModes()
end

-- the queue is the next mode and then everything in RoundList
local function ChangeQueue(text, change)
	local index, key, dir = string.match(text, "^(%d+) (%S+) ?(%-?%d*)$")
	index = tonumber(index)

	if(!index or GetAlways())then return end

	local queue = table.Copy(zb.RoundList)
	table.insert(queue, 1, zb.nextround)

	-- somebody else changed it already
	if(queue[index] != key)then SendModes() return end

	change(queue, index, tonumber(dir) or 0)
	zb.SetRoundList(queue)
	SendModes()
end

-- goes in front of the random ones, but after what you already added
function Actions.queueadd(ply, target, key)
	if(!GetModeInfo(key))then return end

	zb.AdminQueued = math.min(zb.AdminQueued or 0, #zb.RoundList) + 1
	table.insert(zb.RoundList, zb.AdminQueued, key)
	SendModes()
end

function Actions.queueremove(ply, target, text)
	ChangeQueue(text, function(queue, index)
		table.remove(queue, index)

		if(index <= (zb.AdminQueued or 0) + 1)then zb.AdminQueued = math.max((zb.AdminQueued or 0) - 1, 0) end
	end)
end

function Actions.queuemove(ply, target, text)
	ChangeQueue(text, function(queue, index, dir)
		local other = index + math.Clamp(dir, -1, 1)

		if(queue[other])then queue[index], queue[other] = queue[other], queue[index] end
	end)
end

function Actions.queuenew()
	if(GetAlways())then return end

	zb.AdminQueued = 0
	zb.RerollChances()
	SendModes()
end

hook.Add("ZB_StartRound", "zb_admin_queue", function()
	if(!GetAlways())then zb.AdminQueued = math.max((zb.AdminQueued or 0) - 1, 0) end
end)
--//

--\\Karma settings
function Actions.karmaon(ply)
	zb.KarmaDisabled = !zb.KarmaDisabled
	zb.KarmaBroadcast(ply:Nick() .. " turned karma " .. (zb.KarmaDisabled and "off" or "on"))
end

function Actions.karmatell()
	zb.KarmaQuiet = !zb.KarmaQuiet
	saveKarmaConfig()
end

-- like "normal 150", "group 200 vip" or "player 200 76561198000000000", 0 removes it
function Actions.karmamax(ply, target, text)
	local kind, max, name = string.match(text, "^(%a+) (%d+) ?(.*)$")
	max = tonumber(max)
	if(!max)then return end

	local new = max > 0 and math.Clamp(max, 100, 9999) or nil

	if(kind == "normal" and new)then
		zb.MaxKarma = new
	elseif(kind == "group" and name != "")then
		zb.GroupMaxKarma[name] = new
	elseif(kind == "player" and (!new or string.match(name, "^7656%d+$") and #name == 17))then
		zb.PlayerMaxKarma[name] = new
	else
		return
	end

	saveKarmaConfig()
	zb.SendKarmaConfig()
end
--//

local function SendState(ply)
	net.Start("zb_admin_state")
		net.WriteBool(ply.organism and ply.organism.godmode or false)
		net.WriteBool(ply.cloak or false)
		net.WriteBool(ply:GetMoveType() == MOVETYPE_NOCLIP)
		net.WriteBool(ply.AdminEndlessAmmo or false)
		net.WriteBool(zb.RoundEndStopped or false)
		net.WriteBool(!zb.KarmaDisabled)
		net.WriteBool(!zb.KarmaQuiet)
		net.WriteUInt(math.Round(GetConVar("hg_laststand_chance"):GetFloat()), 7)
	net.Send(ply)
end

net.Receive("zb_admin_state", function(len, ply)
	if(ply:IsAdmin())then SendState(ply) end
end)

net.Receive("zb_admin_maps", function(len, ply)
	if(!ply:IsSuperAdmin() or (ply.NextAdminMaps or 0) > CurTime())then return end
	ply.NextAdminMaps = CurTime() + 1

	local maps = {}

	for i, map in ipairs((file.Find("maps/*.bsp", "GAME"))) do
		maps[i] = string.StripExtension(map)
	end

	local data = util.Compress(table.concat(maps, "\n"))

	net.Start("zb_admin_maps")
		net.WriteUInt(#data, 16)
		net.WriteData(data)
	net.Send(ply)
end)

net.Receive("zb_admin_action", function(len, ply)
	local action = zb.AdminActionsByID[net.ReadString()]
	local everyone = net.ReadBool()
	local target = net.ReadEntity()
	local arg = string.sub(net.ReadString(), 1, 200)

	if(!action or !zb.CanUseAdminAction(ply, action))then return end

	local targets = {ply}

	if(action.Tab == "Players")then
		if(everyone)then
			if(!action.Everyone)then return end

			targets = player.GetAll()
		else
			if(!IsValid(target) or !target:IsPlayer())then return end

			targets = {target}
		end
	end

	local text

	for index, target in ipairs(targets) do
		if(!zb.CanAdminTarget(ply, target))then
			text = text or "You can't do this to " .. target:Nick() .. "."

			continue
		end

		text = Actions[action.ID](ply, target, arg, index, everyone) or text
	end

	if(text)then
		ply:ChatPrint(text)
	end

	-- so you can see who did what in the server console
	local who = action.Tab != "Players" and "" or everyone and " on everyone" or IsValid(target) and " on " .. target:Nick() or ""
	print("[Admin] " .. ply:Nick() .. " (" .. ply:SteamID() .. ") used " .. action.ID .. who .. (arg != "" and ": " .. arg or ""))

	if(IsValid(ply))then SendState(ply) end
end)

hook.Add("PlayerDisconnected", "zb_admin_panel", function(ply)
	old_pos[ply] = nil
end)
