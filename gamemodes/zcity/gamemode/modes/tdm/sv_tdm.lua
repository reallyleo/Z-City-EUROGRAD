local MODE = MODE

MODE.name = "tdm"
MODE.StartMoney = 6500
MODE.start_time = 20
MODE.buymenu = true

MODE.ROUND_TIME = 240

MODE.Chance = 0.04

function MODE.GuiltCheck(Attacker, Victim, add, harm, amt)
	return 1, true--returning true so guilt bans
end

function MODE:CanLaunch()
	return true
	--[[local points = zb.GetMapPoints( "HMCD_TDM_T" )
	local points2 = zb.GetMapPoints( "HMCD_TDM_CT" )
    return (#points > 0) and (#points2 > 0)]] -- can work without them
end

MODE.ForBigMaps = true

util.AddNetworkString("tdm_start")
function MODE:Intermission()
	game.CleanUpMap()

	for i, ply in player.Iterator() do
		ply:SetupTeam(ply:Team())
		
		ply:SetNWInt( "TDM_Money", self.StartMoney )
	end

	net.Start("tdm_start")
	net.Broadcast()
end

function MODE:CheckAlivePlayers()
	return zb:CheckAliveTeams(true)
end

function MODE:ShouldRoundEnd()
	local endround, winner = zb:CheckWinner(self:CheckAlivePlayers())
	return endround
end

function MODE:RoundStart()
	for k,ply in player.Iterator() do
		ply:Freeze(false)
	end
end

local tblweps = {
	[0] = {
		"weapon_akm",
	},
	[1] = {
		"weapon_m4a1",
	},
}

local tblatts = {
	[0] = {
		{""},
	},
	[1] = {
		{"holo14","laser2","grip3"},
	},
}

local tblarmors = {
	[0] = {
		{"vest4","helmet1"},
	},
	[1] = {
		{"vest4","helmet1"},
	},
}

-- local giveweapons = CreateConVar("zb_tdm_giveweapon","1",FCVAR_LUA_SERVER,"TDMSPAWNS",0,1)

function MODE:GetPlySpawn(ply)
end

function MODE:GiveEquipment()
	timer.Simple(0.1,function()
		local mrand = math.random(#tblweps[0])

		for _, ply in player.Iterator() do
			if not ply:Alive() then continue end
			
			local inv = ply:GetNetVar("Inventory")
			inv["Weapons"]["hg_sling"] = true
			ply:SetNetVar("Inventory",inv)

			ply:SetSuppressPickupNotices(true)
			ply.noSound = true

			if ply:Team() == 1 then
				ply:SetPlayerClass("swat")
				zb.GiveRole(ply, "Counter Terrorist", Color(0,0,190))
				ply:SetNetVar("CurPluv", "pluvberet")
			else
				ply:SetPlayerClass("terrorist")
				zb.GiveRole(ply, "Terrorist", Color(190,0,0))
				ply:SetNetVar("CurPluv", "pluvboss")
			end

			--[[if giveweapons:GetBool() then
				local gun = ply:Give(tblweps[ply:Team()][mrand])
				ply:GiveAmmo(gun:GetMaxClip1() * 3,gun:GetPrimaryAmmoType(),true)
				
				hg.AddAttachmentForce(ply,gun,tblatts[ply:Team()][mrand])
				hg.AddArmor(ply, tblarmors[ply:Team()][mrand])


				ply:Give("weapon_hg_rgd_tpik")
				ply:Give("weapon_walkie_talkie")
				ply:Give("weapon_bandage_sh")
				ply:Give("weapon_tourniquet")
			end--]]

			//ply:Give("weapon_melee")

			ply:Give("weapon_melee")
			ply:Give("weapon_bandage_sh")
			ply:Give("weapon_tourniquet")
			ply.organism.allowholster = true

			local Radio = ply:Give("weapon_walkie_talkie")
			Radio.Frequency = (ply:Team() == 1 and math.Round(math.Rand(88,95),1)) or math.Round(math.Rand(100,108),1)
			local hands = ply:Give("weapon_hands_sh")
			ply:SelectWeapon("weapon_hands_sh")

			timer.Simple(0.1,function()
				ply.noSound = false
			end)

			ply:SetSuppressPickupNotices(false)
		end
	end)
end

function MODE:RoundThink()
end

function MODE:GetTeamSpawn()
	return zb.TranslatePointsToVectors(zb.GetMapPoints( "HMCD_TDM_T" )), zb.TranslatePointsToVectors(zb.GetMapPoints( "HMCD_TDM_CT" ))
end

function MODE:CanSpawn()
end

function MODE:EndRound()
	local endround, winner = zb:CheckWinner(self:CheckAlivePlayers())
	zb.SendEndScreen("tdm", {winner = winner})
	for k,ply in player.Iterator() do
		if ply:Team() == winner then
			ply:GiveExp(math.random(15,30))
			ply:GiveSkill(math.Rand(0.1,0.15))
			--print("give",ply)
		else
			--print("take",ply)
			ply:GiveSkill(-math.Rand(0.05,0.1))
		end
	end
end

function MODE:PlayerDeath(ply)
end
util.AddNetworkString( "tdm_open_buymenu" )
function MODE:ShowSpare1(ply ) -- OpenMenu
	if not ply:Alive() then return end
	net.Start( "tdm_open_buymenu" )
	net.Send( ply )
end

util.AddNetworkString( "tdm_buyitem" )
util.AddNetworkString( "tdm_quickbuy" )

local function CanBuy(ply)
	local round = CurrentRound()

	if(!round or !round.buymenu or !ply:Alive())then return false end

	if((zb.ROUND_START or 0) + MODE.BuyTime < CurTime())then
		ply:ChatPrint("Time's up!")

		return false
	end

	return true
end

-- gives false if you got nothing, so you dont lose the money
local function GiveItem(ply, item)
	local ent = ply:Give(item.ItemClass)
	if(!IsValid(ent))then return false end

	-- this has to be before Use, or else you always get the normal amount
	if(item.Amount)then
		ent.AmmoCount = item.Amount
	end

	if(ent:GetClass() == "weapon_bloodbag")then
		ent.bloodtype = "o-"
		ent.modeValues[1] = 1
	end

	if(ent.GetPrimaryAmmoType and ent:GetMaxClip1() > 0)then
		ply:GiveAmmo(ent:GetMaxClip1(), ent:GetPrimaryAmmoType(), true)
	end

	if(ent.Use)then
		ent:Use(ply)
	end

	if(item.Type == "Armor" and !MODE.HasItem(ply, item))then
		SafeRemoveEntity(ent)

		return false
	end

	return true
end

local function Buy(ply, item, atts)
	if(!MODE.IsItemAvailable(item))then return false end

	if(!MODE.CanTeamBuy(item, ply:Team()))then
		ply:ChatPrint("Your team can't buy this.")

		return false
	end

	local price, new_atts, owned = MODE.GetBuyPrice(ply, item, atts)
	local money = ply:GetNWInt("TDM_Money", 0)

	if(owned and #new_atts == 0)then
		ply:ChatPrint("You already have this.")

		return false
	end

	if(money < price)then
		ply:ChatPrint("Not enough money.")

		return false
	end

	if(!owned and !GiveItem(ply, item))then return false end

	if(#new_atts > 0)then
		hg.AddAttachmentForce(ply, ply:GetWeapon(item.ItemClass), new_atts)
	end

	ply:SetNWInt("TDM_Money", money - price)

	return true
end

net.Receive("tdm_buyitem", function(len, ply)
	if hg.NetSpam(ply, "tdm_buyitem", 10, 20) then return end
	if(!CanBuy(ply))then return end

	local category = MODE.BuyItems[net.ReadString()]
	local item = category and category[net.ReadString()]
	local atts = {}

	for i = 1, net.ReadUInt(3) do
		atts[i] = net.ReadString()
	end

	if(!istable(item))then return end

	if(Buy(ply, item, atts))then
		ply:EmitSound("items/itempickup.wav")
	end
end)

net.Receive("tdm_quickbuy", function(len, ply)
	if hg.NetSpam(ply, "tdm_quickbuy", 2, 5) then return end
	if(!CanBuy(ply))then return end

	local bought = false

	for _, info in ipairs(MODE.GetQuickBuy(ply)) do
		local item = MODE.BuyItems[info[1]][info[2]]

		-- buys what you can afford and skips the rest
		if(item.Price <= ply:GetNWInt("TDM_Money", 0) and Buy(ply, item, {}))then
			bought = true
		end
	end

	if(bought)then
		ply:EmitSound("items/itempickup.wav")
	else
		ply:ChatPrint("Nothing to buy, or not enough money.")
	end
end)
