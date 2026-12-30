-- СДЕЛАЙТЕ СИНХРУ С СКУЭЛЬ УЖЕ // ЛАДНО Я САМ СДЕЛАЮ
zb = zb or {}

zb.GuiltTable = zb.GuiltTable or {}
zb.HarmDone = zb.HarmDone or {}
zb.HarmDoneKarma = zb.HarmDoneKarma or {}
zb.HarmDoneDetailed = zb.HarmDoneDetailed or {}
zb.HarmAttacked = zb.HarmAttacked or {}
zb.GuiltSQL = zb.GuiltSQL or {}
zb.GuiltSQL.PlayerInstances = zb.GuiltSQL.PlayerInstances or {}

local hg_developer = ConVarExists("hg_developer") and GetConVar("hg_developer") or CreateConVar("hg_developer",0,FCVAR_SERVER_CAN_EXECUTE,"Toggle developer mode (enables damage traces)",0,1)

hook.Add("DatabaseConnected", "GuiltCreateData", function()
	local query

	query = mysql:Create("zb_guilt")
		query:Create("steamid", "VARCHAR(20) NOT NULL")
		query:Create("steam_name", "VARCHAR(32) NOT NULL")
		query:Create("value", "FLOAT NOT NULL")
		query:PrimaryKey("steamid")
	query:Execute()

    zb.GuiltSQL.Active = true
end)

hook.Add( "PlayerInitialSpawn","ZB_GuiltSQL", function( ply )
    local name = ply:Name()
	local steamID64 = ply:SteamID64()

    --if not zb.GuiltSQL.Active then
    --    zb.GuiltSQL.PlayerInstances[steamID64] = {}
    --    return
    --end 

	local query = mysql:Select("zb_guilt")
		query:Select("value")
		query:Where("steamid", steamID64)
		query:Callback(function(result)
			if (IsValid(ply) and istable(result) and #result > 0 and result[1].value) then
				local updateQuery = mysql:Update("zb_guilt")
					updateQuery:Update("steam_name", name)
					updateQuery:Where("steamid", steamID64)
				updateQuery:Execute()

				zb.GuiltSQL.PlayerInstances[steamID64] = {}

                zb.GuiltSQL.PlayerInstances[steamID64].value = tonumber(result[1].value)

                ply.Karma = ply:guilt_GetValue()
                ply:SetNetVar("Karma", ply.Karma)

                if zb.GuiltSQL.PlayerInstances[steamID64].value < 0 then
                    ply:guilt_SetValue( 10 )
                    local karma = ply.Karma

                    ply.Karma = 10
                    ply:SetNetVar("Karma", ply.Karma)

                    timer.Simple(0, function()
                        ply:Ban(5, false)
                        ply:Kick("Your karma is too low: " .. math.Round( karma, 0 ) .. ". Try again in 5 minutes." )
                    end)
                end
			else
				local insertQuery = mysql:Insert("zb_guilt")
					insertQuery:Insert("steamid", steamID64)
					insertQuery:Insert("steam_name", name)
					insertQuery:Insert("value", 100)
				insertQuery:Execute()

				zb.GuiltSQL.PlayerInstances[steamID64] = {}

				zb.GuiltSQL.PlayerInstances[steamID64].value = 100

                ply.Karma = ply:guilt_GetValue()
                ply:SetNetVar("Karma",ply.Karma)
			end
		end)
	query:Execute()

end)

local plyMeta = FindMetaTable("Player")

function plyMeta:guilt_GetValue()

    return zb.GuiltSQL.PlayerInstances[self:SteamID64()] and zb.GuiltSQL.PlayerInstances[self:SteamID64()].value or 100

end

function plyMeta:guilt_SetValue( zb_guilt )

    local steamID64 = self:SteamID64()
	
	zb.GuiltSQL.PlayerInstances[self:SteamID64()] = zb.GuiltSQL.PlayerInstances[self:SteamID64()] or {}
	zb.GuiltSQL.PlayerInstances[self:SteamID64()].value = zb.GuiltSQL.PlayerInstances[self:SteamID64()].value or 100
	
    zb.GuiltSQL.PlayerInstances[self:SteamID64()].value = zb_guilt

	local updateQuery = mysql:Update("zb_guilt")
		updateQuery:Update("value", zb_guilt)
		updateQuery:Where("steamid", steamID64)
	updateQuery:Execute()
end

local function IsLookingAt(ply, targetVec)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local diff = targetVec - ply:GetShootPos()
    return ply:GetAimVector():Dot(diff) / diff:Length() >= 0.8
end

local function karmaResetValue(targetPly)
    if IsValid(targetPly) then
        return karmaGetMaxForPlayer(targetPly)
    end
    return zb.MaxKarma or 150
end

KARMA_CFG_PATH = "zcity/karma_config.json"

function saveKarmaConfig()
    local data = {
        MaxKarma = tonumber(zb.MaxKarma) or 150,
        GroupMaxKarma = zb.GroupMaxKarma or {},
        PlayerMaxKarma = zb.PlayerMaxKarma or {},
        Quiet = zb.KarmaQuiet or false
    }
    if not file.IsDir("zcity", "DATA") then
        file.CreateDir("zcity")
    end
    local ok, err = pcall(function()
        file.Write(KARMA_CFG_PATH, util.TableToJSON(data, true))
    end)
    if ok then
        ServerLog("[Karma] Saved config to data/" .. KARMA_CFG_PATH .. " (MaxKarma=" .. data.MaxKarma ..
            ", groups=" .. table.Count(data.GroupMaxKarma) ..
            ", players=" .. table.Count(data.PlayerMaxKarma) .. ")\n")
    else
        ServerLog("[Karma] FAILED to save config: " .. tostring(err) .. "\n")
    end
end

function loadKarmaConfig()
    if not file.Exists(KARMA_CFG_PATH, "DATA") then
        ServerLog("[Karma] No saved config at data/" .. KARMA_CFG_PATH .. " — using defaults (MaxKarma=150)\n")
        return
    end
    local raw = file.Read(KARMA_CFG_PATH, "DATA")
    if not raw or raw == "" then
        ServerLog("[Karma] Config file is empty, using defaults.\n")
        return
    end
    local ok, data = pcall(util.JSONToTable, raw, false, true) -- the last one keeps the steamids as text, or it cuts them
    if not ok or not istable(data) then
        ServerLog("[Karma] Failed to parse karma_config.json: " .. tostring(data) .. "\n")
        return
    end
    if data.MaxKarma then zb.MaxKarma = math.max(tonumber(data.MaxKarma) or 150, 100) end
    zb.KarmaQuiet = data.Quiet or false
    zb.GroupMaxKarma = {}
    if istable(data.GroupMaxKarma) then
        for g, v in pairs(data.GroupMaxKarma) do
            local num = tonumber(v)
            if num then zb.GroupMaxKarma[tostring(g)] = math.max(num, 100) end
        end
    end
    zb.PlayerMaxKarma = {}
    if istable(data.PlayerMaxKarma) then
        for s, v in pairs(data.PlayerMaxKarma) do
            local num = tonumber(v)
            if num then zb.PlayerMaxKarma[tostring(s)] = math.max(num, 100) end
        end
    end
    ServerLog("[Karma] Loaded config (MaxKarma=" .. (zb.MaxKarma or 150) ..
        ", groups=" .. table.Count(zb.GroupMaxKarma) ..
        ", players=" .. table.Count(zb.PlayerMaxKarma) .. ")\n")
end

loadKarmaConfig()

concommand.Add("zb_karma_config_reload", function(ply)
    if IsValid(ply) and not ply:IsAdmin() then return end
    loadKarmaConfig()
    if IsValid(ply) then ply:ChatPrint("[Karma] Re-loaded config from disk.") end
end)

concommand.Add("zb_karma_config_testwrite", function(ply)
    if IsValid(ply) and not ply:IsAdmin() then return end
    saveKarmaConfig()
    if IsValid(ply) then ply:ChatPrint("[Karma] Test-wrote config. Check server console for OK/FAIL.") end
end)

if SERVER then
    hook.Add("InitPostEntity", "karma_config_load_initpost", function()
        loadKarmaConfig()
        saveKarmaConfig()
    end)

    hook.Add("ShutDown", "karma_config_autosave_shutdown", function()
        saveKarmaConfig()
    end)
end

util.AddNetworkString("hg_admin_karma_settings")
local function broadcastKarmaCfgToAdmins()
    for _, p in ipairs(player.GetHumans()) do
        if IsValid(p) and p:IsAdmin() then
            net.Start("hg_admin_karma_settings")
                net.WriteString("sync")
                net.WriteFloat(tonumber(zb.MaxKarma) or 150)
                local grps = zb.GroupMaxKarma or {}
                local keys = table.GetKeys(grps)
                net.WriteUInt(#keys, 16)
                for _, g in ipairs(keys) do
                    net.WriteString(tostring(g))
                    net.WriteFloat(tonumber(grps[g]) or 150)
                end
                local pls = zb.PlayerMaxKarma or {}
                local pkeys = table.GetKeys(pls)
                net.WriteUInt(#pkeys, 16)
                for _, s in ipairs(pkeys) do
                    net.WriteString(tostring(s))
                    net.WriteFloat(tonumber(pls[s]) or 150)
                end
            net.Send(p)
        end
    end
end

zb.SendKarmaConfig = broadcastKarmaCfgToAdmins

hook.Add("PlayerInitialSpawn", "SyncKarmaCfgToClient", function(ply)
    timer.Simple(2, function()
        if IsValid(ply) and ply:IsAdmin() then
            net.Start("hg_admin_karma_settings")
                net.WriteString("sync")
                net.WriteFloat(tonumber(zb.MaxKarma) or 150)
                local grps = zb.GroupMaxKarma or {}
                local keys = table.GetKeys(grps)
                net.WriteUInt(#keys, 16)
                for _, g in ipairs(keys) do
                    net.WriteString(tostring(g))
                    net.WriteFloat(tonumber(grps[g]) or 150)
                end
                local pls = zb.PlayerMaxKarma or {}
                local pkeys = table.GetKeys(pls)
                net.WriteUInt(#pkeys, 16)
                for _, s in ipairs(pkeys) do
                    net.WriteString(tostring(s))
                    net.WriteFloat(tonumber(pls[s]) or 150)
                end
            net.Send(ply)
        end
    end)
end)

local function karmaActorName(ply)
    return IsValid(ply) and ply:Nick() or "Console"
end

local function karmaBroadcast(msg)
    -- then only the admins see it, its a switch in the karma settings
    if zb.KarmaQuiet then
        for _, admin in ipairs(zb.GetAllAdmins()) do
            admin:ChatPrint("[Karma] " .. msg)
        end

        return
    end

    PrintMessage(HUD_PRINTTALK, "[Karma] " .. msg)
end

zb.KarmaBroadcast = karmaBroadcast

hook.Add("HomigradDamage", "GuiltReg", function(ply, dmgInfo, hitgroup, ent, harm) 
    local Attacker, Victim = dmgInfo:GetAttacker(), ply
    
    --[[if !IsValid(Attacker) and dmgInfo:GetInflictor().steamid then
        local steamid = dmgInfo:GetInflictor().steamid
        
        ULib.addBan( steamid, 60, "Kicked and banned for trying to exploit karma system.", steamid, "System" )
    end--]]

    if not IsValid(Attacker) or not Attacker:IsPlayer() then return end
    if not IsValid(Victim) or not (Victim:IsPlayer() or (Victim.organism.fakePlayer and Victim.organism.alive)) then return end
	if Victim:IsNPC() or Victim:IsNextBot() then return end

    local id = Victim:IsPlayer() and Victim:SteamID() or Victim:EntIndex()
    local id2 = Attacker:IsPlayer() and Attacker:SteamID() or Attacker:EntIndex()
    local maxharm = zb.MaximumHarm
    zb.HarmDone[Victim] = zb.HarmDone[Victim] or {}
    zb.HarmDoneDetailed[id] = zb.HarmDoneDetailed[id] or {}
    zb.HarmDoneKarma[Victim] = zb.HarmDoneKarma[Victim] or {}
    zb.HarmDoneKarma[Victim][Attacker] = zb.HarmDoneKarma[Victim][Attacker] or 0
    
    local oldharmdone = zb.HarmDone[Victim][Attacker] or 0
    zb.HarmDone[Victim][Attacker] = math.Clamp((zb.HarmDone[Victim][Attacker] or 0) + harm, 0, maxharm)
    
    zb.HarmAttacked[Attacker] = zb.HarmAttacked[Attacker] or 0
    zb.HarmAttacked[Attacker] = zb.HarmAttacked[Attacker] + harm

    local newharm = math.min(harm + oldharmdone, maxharm)
    local harm = newharm - oldharmdone
    local amt = harm / maxharm
    
    if amt > 0.2 or newharm / maxharm > 0.8 then
        --print("Player "..Attacker:Name().." harmed player "..(Victim:IsPlayer() and Victim:Name() or (tostring(Victim))).." with "..harm.." points.")
        --print("They contributed a total of "..math.Round(newharm / maxharm * 100, 0).."% of "..(Victim:IsPlayer() and Victim:Name() or (tostring(Victim))).."'s death")
    end

    if zb and zb.hostage and Victim == zb.hostage then
        zb.hostageLastTouched = Attacker
    end

    local attackerTeam = dmgInfo:GetInflictor().team or (Attacker:IsPlayer() and Attacker:Team()) or Attacker.team
    zb.HarmDoneDetailed[id][id2] = {
        harm = newharm,
        amt = newharm / maxharm,
        teamVictim = Victim:IsPlayer() and Victim:Team() or Victim.team or -1,
        teamAttacker = attackerTeam or -1,
        lasthitgroup = hitgroup,
        lastdmgtype = dmgInfo:GetDamageType(),
        lastattacked = CurTime(),
    }

    if hg_developer:GetBool() then
        Attacker:ChatPrint("This harm done is: "..math.Round(harm,3))
        Attacker:ChatPrint("Overall amt done is: "..math.Round(amt,3))
        Attacker:ChatPrint("Overall harm done is: "..math.Round(newharm,3))
        Attacker:ChatPrint("Guilt done is: "..math.Round(amt * 60,3))
        Attacker:ChatPrint(" ")
    end

    hook.Run("HarmDone", Attacker, Victim, amt)

    if newharm >= maxharm and oldharmdone < newharm then
        //Attacker:AddFrags(1) -- better make it a system that counts kills and gives frags at the end of the round
    end

    Victim = hg.GetCurrentCharacter(Victim) or Victim
    Victim = hg.RagdollOwner(Victim) or Victim

    local rnd, cround = CurrentRound()
    
    if rnd.GuiltDisabled or zb.KarmaDisabled or GetConVar("zb_dev"):GetBool() then return end

    if Attacker == Victim then return end

    zb.GuiltTable[Attacker] = zb.GuiltTable[Attacker] or {}
    zb.GuiltTable[Victim] = zb.GuiltTable[Victim] or {}
    
    Attacker.LastAttacked = CurTime()

    if rnd.name == "as" then
        if not (Attacker:Team() == 2 and Victim:IsPlayer() and Victim:Team() == 1) then return end
    end

    if Victim.isTraitor and !Attacker.isTraitor and rnd.name == "hmcd" and !zb.IsForce(Attacker) then return end
    if Attacker.isTraitor and !Victim.isTraitor and rnd.name == "hmcd" then return end
    
    if rnd.name != "hmcd" and rnd.name != "as" and (Attacker.Team and Victim.Team and attackerTeam ~= Victim:Team()) then return end
    if zb.ROUND_STATE != 1 and (rnd.name != "cstrike" or !zb.RoundsLeft) then return end
    if Victim.Guilt and Victim.Guilt > 1 and !zb.IsForce(Attacker) then return end
    if Attacker:IsBerserk() then return end

    local victimWep = Victim:IsPlayer() and IsValid(Victim:GetActiveWeapon()) and Victim:GetActiveWeapon()
    
    if newharm >= maxharm and oldharmdone < newharm then
        //Attacker:AddFrags(-1)
    end
    
    amt = amt * 1
        * (Victim:IsPlayer() and math.Clamp(((Victim.Karma or 100) / 100), 1, 1.2) or 1)
        * (Victim:IsPlayer() and ((IsLookingAt(Victim, Attacker:EyePos()) and (victimWep and (ishgweapon(victimWep) or ((victimWep:GetClass() == "weapon_hands_sh" and victimWep:GetFists() or victimWep.ismelee2) and Victim:EyePos():DistToSqr(Attacker:EyePos()) <= (90 * 90))))) and 0.5 or 1) or 1)

    local add = amt * maxharm

    add = add * (Victim:IsPlayer() and Attacker:PlayerClassEvent("Guilt", Victim) or 1)
    add = add * 2

    local mul, shouldBanGuilt
    
    if rnd.GuiltCheck then
        mul, shouldBanGuilt = rnd.GuiltCheck(Attacker, Victim, add, harm, amt)

        add = add * (mul or 1)
    end
    
    local guiltadd = amt * 60
    Attacker.Guilt = (Attacker.Guilt or 0) + guiltadd
    Attacker.Karma = math.Clamp((Attacker.Karma or 100) - add * math.max(((1 - (zb.GuiltTable[Victim][Attacker] or 0)) / 1),0), -60, karmaGetMaxForPlayer(Attacker))

    zb.HarmDoneKarma[Victim][Attacker] = zb.HarmDoneKarma[Victim][Attacker] + add

    if shouldBanGuilt and Attacker.Guilt >= 100 then
		-- if ULib then
        	ULib.addBan( Attacker:SteamID(), 30, "Kicked and banned for dealing too much team damage.", Attacker:Name(), "System" )
		-- else
		-- 	Attacker:Ban(30, true)
		-- end

        PrintMessage(HUD_PRINTTALK, "Player "..Attacker:Name().." has been banned for 30 minutes for RDMing in a team based gamemode.")
    end

    Attacker:SetNetVar("Karma", Attacker.Karma)
    
    zb.GuiltTable[Attacker][Victim] = math.Clamp((zb.GuiltTable[Attacker][Victim] or 0) + guiltadd, 0, 200)

    if Attacker.Karma <= 0 then
        local steamID = Attacker:SteamID()
        local name = Attacker:Name()
        local karma = Attacker.Karma

        Attacker:guilt_SetValue( 10 )

        -- we wait one tick to make them pay for all the murders they've done
        -- also makes sure the message is displayed only once
        timer.Create("simplewaitforkarmadrop"..Attacker:EntIndex(), 0, 1, function()
            if IsValid(Attacker) then -- if the player haven't left in that exact tick then we do him dirty
                karma = Attacker.Karma
            end

            local time = math.Round(60 - karma * 4, 0)

			-- if ULib then
				ULib.addBan( steamID, 60, "Kicked and banned for having too low karma.", name, "System" )
			-- else
			-- 	Attacker:Ban(60, true)
			-- end
            
            PrintMessage(HUD_PRINTTALK, "Player "..name.." has been banned for "..time.." minutes for having too low karma.")
        end)
    end
end)

function zb.IsForce(Attacker)
    return Attacker.PlayerClassName == "police" and Attacker.PlayerClassName == "nationalguard" and Attacker.PlayerClassName == "swat"
end

local function IsLookingAt(ply, targetVec)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local diff = targetVec - ply:GetShootPos()
    return true--ply:GetAimVector():Dot(diff) / diff:Length() >= 0.6 
end -- i dont think it should matter if he looks at you or not. just drop your weapon

function zb.ForcesAttackedInnocent(self, Victim)
    local victimWep = Victim:IsPlayer() and IsValid(Victim:GetActiveWeapon()) and Victim:GetActiveWeapon()

    return 1 * ((!Victim.LastAttacked or (Victim.LastAttacked + 10 > CurTime())) and 0 or 1) + 1 * (Victim:IsPlayer() and ((IsLookingAt(Victim, self:EyePos()) and (victimWep and (ishgweapon(victimWep) or ((victimWep:GetClass() == "weapon_hands_sh" and victimWep:GetFists() or victimWep.ismelee2) and Victim:GetPos():DistanceSqr(self:GetPos()) <= (72 * 72))))) and 0 or 1) or 1)
end

hook.Add("PlayerDisconnected","GuiltSaveOnDisconect",function(ply)
    ply:guilt_SetValue( ply.Karma or 100 )
end)

hook.Add("Player Spawn","SlowlyRestoreKarma",function(ply)
    if OverrideSpawn then return end

    ply.lastwarning = nil
    //ply.firstwarning = nil
    ply.Karma = ply.Karma or 100
    ply:SetNetVar("Karma",ply.Karma)
    //ply:guilt_SetValue( ply.Karma or 100 )
    
    ply.Guilt = 0
end)

hook.Add("Player Think", "karmagain", function(ply)
    if zb.KarmaDisabled then return end
    if (ply.KarmaGainThink or 0) > CurTime() then return end
    ply.KarmaGainThink = CurTime() + 120

    ply.Karma = math.Clamp(ply.Karma + (ply.Karma > 100 and 0.1 or (ply.KarmaGain or 0.75)), 0, karmaGetMaxForPlayer(ply))
    
    ply:SetNetVar("Karma", ply.Karma)
    //ply:guilt_SetValue( ply.Karma or 100 )
end)

hook.Add("Org Clear","removekarmashaking",function(org)
    org.start_shaking = nil
end)

hook.Add("Should Fake Up", "karma", function(ply)
    if ply.organism and ply.organism.start_shaking then return false end
end)

local seizuremsgs = {
    "bllllhlhmmmbmmmmbmbmb",
    "bbb b-bbbbbb bllmbmmbb",
    "ddgdgg-d bbbglgggg",
    "mmmmammmm aaghbgbblllb",
    "hhel-bbbphphpppph",
    "zzzzblzzzmzzzzz",
}
hook.Add("Org Think", "Its_Karma_Bro",function(owner, org, timeValue)
    if not owner or not owner:IsPlayer() or org.otrub or not org.isPly then return end
    if not owner:IsPlayer() or not owner:Alive() then return end
    
    local ply = owner
    
    if (ply.Karma or 100) < 50 then
        if ((math.random(math.Clamp((ply.Karma or 100),20,karmaGetMaxForPlayer(ply)) * 300) == 1 or org.start_shaking)) then
            hg.StunPlayer(ply)
            local time = 15
            
            ply:Notify(seizuremsgs[math.random(#seizuremsgs)], 16, "seizure", 1, function()
                if !IsValid(ply) then return end
                
                ply:ChatPrint("You are experiencing an epileptic seizure.")
            end)

            org.start_shaking = org.start_shaking or (CurTime() + time)
            local ent = hg.GetCurrentCharacter(owner)
            local mul = ((org.start_shaking) - CurTime()) / time
            
            if mul > 0 then
                ent:GetPhysicsObjectNum(math.random(ent:GetPhysicsObjectCount()) - 1):ApplyForceCenter(VectorRand(-750 * mul,750 * mul))
            else
                org.start_shaking = nil
            end
        else
            org.start_shaking = nil
        end
	end

    if (ply.Karma or 100) < 35 then
        if math.random(2000) == 1 then
            hg.organism.Vomit(owner)
        end
    end
end)

hook.Add("ZB_EndRound","savevalues",function()
    local list = {}
    for _, ply in player.Iterator() do
        list[#list + 1] = ply
    end

    local idx = 0
    if timer.Exists("guilt_savevalues") then
        timer.Remove("guilt_savevalues")
    end

    timer.Create("guilt_savevalues", 0.01, 0, function()
        idx = idx + 1
        local ply = list[idx]

        if idx > #list then
            timer.Remove("guilt_savevalues")
            return
        end

        if not IsValid(ply) then return end
        ply:guilt_SetValue(ply.Karma or 100)
    end)
end)

hook.Add("ZB_StartRound","NO_HARM",function()
    for i,ply in player.Iterator() do
        if (ply.Guilt or 0) < 1 then
            ply.KarmaGain = math.Clamp((ply.KarmaGain or 0.75) + 0.25, 0.75, 1.5)
        else
            ply.KarmaGain = 0.75
        end

        //ply:guilt_SetValue( ply.Karma or 100 )
    end
    
    zb.HarmDone = {}
    zb.HarmDoneKarma = {}
end)

util.AddNetworkString("get_karma")
net.Receive("get_karma",function(len, ply)
    if not ply:IsAdmin() then return end

    local tbl = {}

    for i,pl in player.Iterator() do
        tbl[pl:UserID()] = pl.Karma
    end

    net.Start("get_karma")
    net.WriteTable(tbl)
    net.Send(ply)
end)

local function resolveTarget(arg)
    if not arg then return nil, "No target specified." end
    local upper = string.upper(arg)
    
    -- Try UserID
    local uid = tonumber(arg)
    if uid and uid < 32768 then
        local p = Player(uid)
        if IsValid(p) then return p end
    end
    
    -- Try SteamID64
    if #arg == 17 and string.StartWith(arg, "7656119") then
        for _, p in player.Iterator() do
            if p:SteamID64() == arg then return p end
        end
    end
    
    -- Try SteamID
    if string.find(upper, "STEAM_0:[0-1]:%d+") then
        for _, p in player.Iterator() do
            if p:SteamID() == upper then return p end
        end
    end
    
    -- Try Name
    local target = nil
    local argLower = string.lower(arg)
    for _, p in player.Iterator() do
        if string.find(string.lower(p:Nick()), argLower, 1, true) then
            if target then return nil, "Multiple players found with that name!" end
            target = p
        end
    end
    
    if target then return target end
    return nil, "Player not found."
end

concommand.Add("hg_setkarma", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then return end
    
    if #args < 1 then
        if IsValid(ply) then ply:ChatPrint("Usage: hg_setkarma <player> <number>") else print("Usage: hg_setkarma <player> <number>") end
        return
    end

    local target, err = resolveTarget(args[1])
    if not IsValid(target) then
        if IsValid(ply) then ply:ChatPrint(err or "Player not found.") else print(err or "Player not found.") end
        return
    end

    local karma = tonumber(args[2] or karmaResetValue(target))
    karma = math.Clamp(karma, -60, karmaGetMaxForPlayer(target))

    target.Karma = karma
    target:SetNetVar("Karma", karma)
    target:guilt_SetValue(karma)

    local msg = karmaActorName(ply) .. " set karma for " .. target:Nick() .. " to " .. karma
    karmaBroadcast(msg)
end)

concommand.Add("hg_resetkarma", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then return end
    
    if args[1] == "*" or args[1] == "all" then
        for _, p in player.Iterator() do
            local resetValue = karmaResetValue(p)
            p.Karma = resetValue
            p:SetNetVar("Karma", resetValue)
            p:guilt_SetValue(resetValue)
        end
        local msg = karmaActorName(ply) .. " reset karma for ALL players (to each group's maximum)"
        karmaBroadcast(msg)
        return
    end

    if #args < 1 then
        if IsValid(ply) then ply:ChatPrint("Usage: hg_resetkarma <player|all|*>") else print("Usage: hg_resetkarma <player|all|*>") end
        return
    end

    local target, err = resolveTarget(args[1])
    if not IsValid(target) then
        if IsValid(ply) then ply:ChatPrint(err or "Player not found.") else print(err or "Player not found.") end
        return
    end

    local resetValue = karmaResetValue(target)
    target.Karma = resetValue
    target:SetNetVar("Karma", resetValue)
    target:guilt_SetValue(resetValue)

    local msg = karmaActorName(ply) .. " reset karma for " .. target:Nick() .. " to " .. resetValue
    karmaBroadcast(msg)
end)

zb.KarmaDisabled = false
concommand.Add("hg_disablekarma", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then return end
    
    zb.KarmaDisabled = !zb.KarmaDisabled
    local msg = karmaActorName(ply) .. " " .. (zb.KarmaDisabled and "DISABLED" or "ENABLED") .. " the karma system globally."
    karmaBroadcast(msg)
end)

-- Register with ! commands if available
if COMMANDS then
    COMMANDS.hg_setkarma = {function(ply, args)
        if not IsValid(ply) or not ply:IsAdmin() then return end
        local target, err = resolveTarget(args[1])
        if not IsValid(target) then ply:ChatPrint(err or "Player not found.") return end

        local karma = tonumber(args[2] or karmaResetValue(target))
        karma = math.Clamp(karma, -60, karmaGetMaxForPlayer(target))

        target.Karma = karma
        target:SetNetVar("Karma", karma)
        target:guilt_SetValue(karma)

        local msg = karmaActorName(ply) .. " set karma for " .. target:Nick() .. " to " .. karma
        karmaBroadcast(msg)
    end, 1, "<player> <number>"}

    COMMANDS.hg_resetkarma = {function(ply, args)
        if not IsValid(ply) or not ply:IsAdmin() then return end

        local arg = args[1]
        if arg == "*" or arg == "all" then
            for _, p in player.Iterator() do
                local resetValue = karmaResetValue(p)
                p.Karma = resetValue
                p:SetNetVar("Karma", resetValue)
                p:guilt_SetValue(resetValue)
            end
            local msg = karmaActorName(ply) .. " reset karma for ALL players (to each group's maximum)"
            karmaBroadcast(msg)
            return
        end

        local target, err = resolveTarget(arg)
        if not IsValid(target) then ply:ChatPrint(err or "Player not found.") return end

        local resetValue = karmaResetValue(target)
        target.Karma = resetValue
        target:SetNetVar("Karma", resetValue)
        target:guilt_SetValue(resetValue)

        local msg = karmaActorName(ply) .. " reset karma for " .. target:Nick() .. " to " .. resetValue
        karmaBroadcast(msg)
    end, 1, "<player|all|*>"}

    COMMANDS.hg_disablekarma = {function(ply, args)
        if not IsValid(ply) or not ply:IsAdmin() then return end
        zb.KarmaDisabled = not zb.KarmaDisabled
        local msg = karmaActorName(ply) .. " " .. (zb.KarmaDisabled and "DISABLED" or "ENABLED") .. " the karma system globally."
        karmaBroadcast(msg)
    end, 1}
end

util.AddNetworkString("open_guilt_menu")
util.AddNetworkString("forgive_player")

net.Receive("hg_admin_karma_settings", function(len, ply)
    if not IsValid(ply) or not ply:IsAdmin() then return end
    local action = net.ReadString()

    if action == "request" then
        net.Start("hg_admin_karma_settings")
            net.WriteString("sync")
            net.WriteFloat(tonumber(zb.MaxKarma) or 150)
            local grps = zb.GroupMaxKarma or {}
            local keys = table.GetKeys(grps)
            net.WriteUInt(#keys, 16)
            for _, g in ipairs(keys) do
                net.WriteString(tostring(g))
                net.WriteFloat(tonumber(grps[g]) or 150)
            end
            local pls = zb.PlayerMaxKarma or {}
            local pkeys = table.GetKeys(pls)
            net.WriteUInt(#pkeys, 16)
            for _, s in ipairs(pkeys) do
                net.WriteString(tostring(s))
                net.WriteFloat(tonumber(pls[s]) or 150)
            end
        net.Send(ply)
        return
    end
end)

net.Receive("open_guilt_menu",function(len, ply)
    if hg.NetSpam(ply, "open_guilt_menu", 2, 5) then return end
    if ply:Alive() then return end
    local tbl = zb.HarmDoneKarma[ply] or {}
    net.Start("open_guilt_menu")
    net.WriteTable(tbl)
    net.Send(ply)
    //current round guilt
end)

net.Receive("forgive_player", function(len, ply)
    if hg.NetSpam(ply, "forgive_player", 5, 30) then return end
    if zb.KarmaDisabled then return end
    local ent = net.ReadEntity()
    if not IsValid(ent) or not zb.HarmDoneKarma[ply] then return end
    local harm = zb.HarmDoneKarma[ply][ent]
    if not harm then return end

    ent.Karma = math.Clamp(ent.Karma + harm, 0, karmaGetMaxForPlayer(ent))
    ent:SetNetVar("Karma",ent.Karma)
    //ent:guilt_SetValue((ent.Karma or 100))

    zb.HarmDone[ply][ent] = 0
    zb.HarmDoneKarma[ply][ent] = 0
    net.Start("open_guilt_menu")
    net.WriteTable(zb.HarmDoneKarma[ply])
    net.Send(ply)
end)

hook.Add("Player Spawn", "GuiltKnown",function(ply)
    if ply.Karma then
        ply:ChatPrint("Your current karma is "..tostring(math.Round(ply.Karma)).."")
    end
end)

hook.Add("ZC_SomeoneGetFallBy","IdiotsMustBeKilled",function(Attacker,Victim)
    local rnd = CurrentRound()
    
    if rnd.GuiltDisabled or GetConVar("zb_dev"):GetBool() then return end
   
    if Attacker == Victim then return end

    if Victim.isTraitor and !Attacker.isTraitor and rnd.name == "hmcd" and !zb.IsForce(Attacker) then return end
    if Attacker.isTraitor and !Victim.isTraitor and rnd.name == "hmcd" then return end
    if rnd.name != "hmcd" and (Attacker.Team and Victim.Team and Attacker:Team() ~= Victim:Team()) then return end
    if zb.ROUND_STATE != 1 and (rnd.name != "cstrike" or !zb.RoundsLeft) then return end
    if Victim.Guilt and Victim.Guilt > 1 then return end

    Attacker.Guilt = Attacker.Guilt or 0
    Attacker.Guilt = Attacker.Guilt < 4 and 5 or Attacker.Guilt 
end)
