-- the traps ttt maps already have, traitors can use them in homicide
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "Delay") -- below 0 is single use
	self:NetworkVar("Float", 1, "NextUseTime")
	self:NetworkVar("Bool", 0, "Locked")
	self:NetworkVar("String", 0, "Description")
	self:NetworkVar("Int", 0, "UsableRange", {KeyName = "UsableRange"})
end

function ENT:IsUsable()
	return !self:GetLocked() and self:GetNextUseTime() < CurTime()
end

-- the hud and the server both ask this
function ENT:CanReach(ply)
	if !IsValid(ply) or !ply:Alive() or !ply.isTraitor then return false end

	local mode = CurrentRound and CurrentRound()
	if !mode or mode.name != "hmcd" or zb.ROUND_STATE != 1 then return false end
	if IsValid(ply.FakeRagdoll) or ply.organism and ply.organism.otrub then return false end

	return ply:GetPos():DistToSqr(self:GetPos()) <= self:GetUsableRange() ^ 2
end

if CLIENT then
	function ENT:Draw() end

	return
end

function ENT:Initialize()
	self:SetModel("models/weapons/w_bugbait.mdl")
	self:SetNoDraw(true)
	self:DrawShadow(false)
	self:SetSolid(SOLID_NONE)
	self:SetMoveType(MOVETYPE_NONE)

	self:SetDelay(self.RemoveOnPress and -1 or self.RawDelay or 1)
	self:SetNextUseTime(0)
	self:SetLocked(self:HasSpawnFlags(2048))
	self:SetDescription(self.RawDescription or "Trap")

	if self:GetUsableRange() < 1 then self:SetUsableRange(1024) end
end

function ENT:KeyValue(key, value)
	local low = string.lower(key)

	if low == "onpressed" then
		self:StoreOutput(key, value)
	elseif low == "wait" then
		self.RawDelay = tonumber(value)
	elseif low == "description" then
		value = string.Trim((string.gsub(value, "%([^%)]*[Cc][Rr][Ee][Dd][Ii][Tt][^%)]*%)", ""))) -- there are no credits here
		if value != "" and value != "?" then self.RawDescription = value end
	elseif low == "removeonpress" then
		self.RemoveOnPress = tobool(value)
	else
		self:SetNetworkKeyValue(key, value)
	end
end

function ENT:AcceptInput(name)
	name = string.lower(name)

	if name == "toggle" then
		self:SetLocked(!self:GetLocked())
	elseif name == "hide" or name == "lock" then
		self:SetLocked(true)
	elseif name == "unhide" or name == "unlock" then
		self:SetLocked(false)
	else
		return
	end

	return true
end

function ENT:TraitorUse(ply)
	if !self:IsUsable() or !self:CanReach(ply) then return false end

	self:TriggerOutput("OnPressed", ply)
	ServerLog(string.format("[HMCD] %s [%s] used the trap \"%s\"\n", ply:Nick(), ply:SteamID(), self:GetDescription()))
	if !IsValid(self) then return true end

	if self:GetDelay() < 0 then
		self:SetLocked(true) -- single use
		self:Remove()
	else
		self:SetNextUseTime(CurTime() + self:GetDelay())
	end

	return true
end

-- traitors have to see it through walls
function ENT:UpdateTransmitState()
	return TRANSMIT_ALWAYS
end

util.AddNetworkString("zb_trap_use")
net.Receive("zb_trap_use", function(len, ply)
	if hg.NetSpam(ply, "zb_trap_use", 3, 5) then return end

	local ent = net.ReadEntity()
	if !IsValid(ent) or ent:GetClass() != "ttt_traitor_button" then return end

	local used = ent:TraitorUse(ply)

	net.Start("zb_trap_use")
		net.WriteBool(used)
	net.Send(ply)
end)
