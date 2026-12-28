local MODE = MODE

zb = zb or {}
zb.Points = zb.Points or {}

zb.Points.HMCD_TDM_CT = zb.Points.HMCD_TDM_CT or {}
zb.Points.HMCD_TDM_CT.Color = Color(0,0,150)
zb.Points.HMCD_TDM_CT.Name = "HMCD_TDM_CT"

zb.Points.HMCD_TDM_T = zb.Points.HMCD_TDM_T or {}
zb.Points.HMCD_TDM_T.Color = Color(150,95,0)
zb.Points.HMCD_TDM_T.Name = "HMCD_TDM_T"

MODE.PrintName = "Team Deathmatch"

--[[
    ["weapon_hk_usp"] = {
        Type = "Weapon",
        Price = "600",
        Category = "Pistols",
        Attachments = {
            "supressor3", "supressor4"
        }
    },
]]

MODE.BuyItems = {}

local priority = 1
local function AddItemToBUY(ItemName, Type, ItemClass, Price, Category, Attachments, Amount, TeamBased)
    if not MODE.BuyItems[Category] then
        MODE.BuyItems[Category] = {}
        MODE.BuyItems[Category].Priority = priority
        priority = priority + 1
    end

    MODE.BuyItems[Category][ItemName] = {
        Type = Type,
        ItemClass = ItemClass,
        Price = Price,
        Category = Category,
        Attachments = Attachments,
        Amount = Amount,
        TeamBased = TeamBased,
    }
end

-- who can buy it, leave it empty and both teams can
local T, CT = 0, 1

-- you dont have to write the attachments anymore, the menu finds the ones that fit the gun
local function AddGun(ItemName, ItemClass, Price, Category, TeamBased)
    AddItemToBUY(ItemName, "Weapon", ItemClass, Price, Category, nil, nil, TeamBased)
end

-- Weapons
AddGun( "HK-USP", "weapon_hk_usp", 500, "Pistols", CT )
AddGun( "Glock-17", "weapon_glock17", 550, "Pistols" )
AddGun( "Glock-18C", "weapon_glock18c", 1400, "Pistols", T )
AddGun( "Walter-P22", "weapon_p22", 300, "Pistols" )
AddGun( "Desert Eagle", "weapon_deagle", 900, "Pistols" )
AddGun( "MR-96", "weapon_revolver2", 750, "Pistols" )
AddGun( "FNX-45", "weapon_fn45", 700, "Pistols", CT )
AddGun( "Colt M45A1", "weapon_m45", 450, "Pistols", CT )
AddGun( "Colt M1911", "weapon_m1911", 400, "Pistols", T )
AddGun( "Browning Hi-Power", "weapon_browninghp", 700, "Pistols" )
AddGun( "Beretta PX4", "weapon_px4beretta", 400, "Pistols", CT )
AddGun( "PL-15", "weapon_pl15", 500, "Pistols", T )
AddGun( "ČZ 75", "weapon_cz75", 500, "Pistols", T )
AddGun( "Colt King Cobra", "weapon_revolver357", 800, "Pistols" )
AddGun( "Makarov", "weapon_makarov", 250, "Pistols", T )
AddGun( "TT-33", "weapon_tokarev", 400, "Pistols", T )
AddGun( "TEC-9", "weapon_tec9", 650, "Pistols", T )
AddGun( "AB-10", "weapon_ab10", 600, "Pistols", T )
AddGun( "Beretta M9", "weapon_m9beretta", 450, "Pistols", CT )
-- from the wfa pack, they only show if you have it
AddGun( "MP-443 Grach", "weapon_grach", 450, "Pistols", T )
AddGun( "APS", "weapon_apsss", 700, "Pistols", T )
AddGun( "MP-412 REX", "weapon_revolver412rex", 800, "Pistols", T )
AddGun( "Micro Uzi", "weapon_microuzi", 1300, "Pistols", T )
AddGun( "P250", "weapon_p250", 450, "Pistols" )
AddGun( "Colt Python", "weapon_python", 800, "Pistols" )
AddGun( "HK VP9", "weapon_vp9hk", 450, "Pistols", CT )
AddGun( "FN Five-seveN", "weapon_fivsevn", 750, "Pistols", CT )
AddGun( "TTI 2011", "weapon_tti2011", 650, "Pistols", CT )
AddGun( "S&W R8", "weapon_revolverswr8", 850, "Pistols", CT )

AddGun( "Ruger 10/22", "weapon_ruger", 1000, "Carbines", T )
AddGun( "Mini-14", "weapon_mini14", 2200, "Carbines", CT )
AddGun( "Winchester 1894", "weapon_winchester", 1400, "Carbines" )
AddGun( "VPO-209", "weapon_vpo209", 1900, "Carbines", T )
AddGun( "Vepr SOK-94", "weapon_sok94", 1700, "Carbines", T )
AddGun( "Micro Draco", "weapon_draco", 2000, "Carbines", T )
AddGun( "Colt 9mm", "weapon_colt9mm", 1100, "Carbines", CT )
AddGun( "AR-15", "weapon_ar15", 2200, "Carbines", CT )
AddGun( "Ruger AC-556", "weapon_ac556", 2400, "Carbines", CT )

AddGun( "AKM", "weapon_akm", 3200, "Assault", T )
AddGun( "M4A1", "weapon_m4a1", 2700, "Assault", CT )
AddGun( "M16A2", "weapon_m16a2", 2500, "Assault", CT )
AddGun( "SG552", "weapon_sg552", 2800, "Assault", CT )
AddGun( "HK416", "weapon_hk416", 3000, "Assault", CT )
AddGun( "AK-74", "weapon_ak74", 2400, "Assault", T )
AddGun( "AKS-74U", "weapon_ak74u", 2200, "Assault", T )
AddGun( "ASVAL", "weapon_asval", 3600, "Assault", T )
AddGun( "Underground AKM", "weapon_akmwreked", 2800, "Assault", T )
AddGun( "AK-200", "weapon_ak200", 2500, "Assault", T )
AddGun( "AK-203", "weapon_ak203", 3300, "Assault", T )
AddGun( "ASH-12", "weapon_ash12", 4800, "Assault", T )
-- from the wfa pack, they only show if you have it
AddGun( "AN-94", "weapon_abakan94", 2600, "Assault", T )
AddGun( "Zastava M70", "weapon_m70", 3100, "Assault", T )
AddGun( "Sa vz. 58", "weapon_vz58", 3300, "Assault", T )
AddGun( "OTs-14 Groza", "weapon_groza4", 3500, "Assault", T )
AddGun( "FN FAL", "weapon_fnfal", 3800, "Assault", T )
AddGun( "FAMAS F1", "weapon_famasf1", 2600, "Assault", CT )
AddGun( "L85A2", "weapon_l85a2", 2700, "Assault", CT )
AddGun( "MK 18", "weapon_mk18", 2900, "Assault", CT )
AddGun( "AUG A3", "weapon_auga3", 3200, "Assault", CT )

AddGun( "MP-5", "weapon_mp5", 1500, "Submachine" )
AddGun( "MP-7", "weapon_mp7", 2300, "Submachine" )
AddGun( "MAC-11", "weapon_mac11", 1600, "Submachine", T )
AddGun( "Uzi", "weapon_uzi", 1300, "Submachine", T )
AddGun( "KRISS Vector", "weapon_vector", 2300, "Submachine", CT )
AddGun( "P90", "weapon_p90", 2300, "Submachine", CT )
AddGun( "Steyr TMP", "weapon_tmp", 2100, "Submachine", CT )
AddGun( "Šcorpion vz. 61", "weapon_skorpion", 1200, "Submachine", T )
AddGun( "PM-9", "weapon_pm9", 1300, "Submachine", T )
-- from the wfa pack, they only show if you have it
AddGun( "Mini Uzi", "weapon_miniuzi", 1400, "Submachine", T )
AddGun( "Vityaz", "weapon_vityaz", 1500, "Submachine", T )
AddGun( "PP-19 Bizon", "weapon_bizon", 1600, "Submachine", T )
AddGun( "Thompson", "weapon_thompson", 1600, "Submachine", T )
AddGun( "HK UMP45", "weapon_devochkaump", 1500, "Submachine", CT )
AddGun( "MP5SD", "weapon_mp5sd", 1700, "Submachine", CT )
AddGun( "Scorpion Evo 3", "weapon_scorpievo3", 2000, "Submachine", CT )

AddGun( "\"Deer Hunter\" Bow", "weapon_hg_bow", 2000, "Special" )
AddGun( "Homemade Crossbow", "weapon_hg_crossbow", 1200, "Special", T )
AddGun( "Taser", "weapon_taser", 300, "Special", CT )

AddGun( "Remington-870", "weapon_remington870", 1700, "Shotguns" )
AddGun( "SPAS-12", "weapon_spas12", 2200, "Shotguns", T )
AddGun( "Sawed-off IZh-43", "weapon_doublebarrel_short", 800, "Shotguns", T )
AddGun( "IZh-43", "weapon_doublebarrel", 1100, "Shotguns", T )
AddGun( "XM-1014", "weapon_xm1014", 2300, "Shotguns", CT )
AddGun( "TOZ-106", "weapon_toz106", 700, "Shotguns", T )
AddGun( "KS-23", "weapon_ks23", 2000, "Shotguns", T )
AddGun( "Saiga-12", "weapon_saiga12", 2400, "Shotguns", T )
AddGun( "Mossberg 590A1", "weapon_m590a1", 1600, "Shotguns", CT )
-- from the wfa pack, they only show if you have it
AddGun( "Ithaca 37", "weapon_ithaca37", 1400, "Shotguns" )
AddGun( "Street Sweeper", "weapon_protecta", 2700, "Shotguns", T )
AddGun( "AA-12", "weapon_aa12", 4200, "Shotguns", CT )

AddGun( "M249", "weapon_m249", 5750, "Heavy", CT )
AddGun( "M60", "weapon_m60", 7000, "Heavy" )
AddGun( "PKM", "weapon_pkm", 7800, "Heavy", T )
AddGun( "RPK-74", "weapon_rpk", 3700, "Heavy", T )
AddGun( "HK21", "weapon_hk21", 7600, "Heavy", CT )
-- from the wfa pack, they only show if you have it
AddGun( "RPK-16", "weapon_rpk16", 4200, "Heavy", T )
AddGun( "RPD", "weapon_rpd", 5600, "Heavy", T )
AddGun( "PKP Pecheneg", "weapon_pechenka", 8000, "Heavy", T )
AddGun( "MG36", "weapon_mg36", 5200, "Heavy", CT )
AddGun( "FN Minimi", "weapon_minimi", 5800, "Heavy", CT )

AddGun( "SR-25", "weapon_sr25", 5500, "Marksman/Sniper", CT )
AddGun( "Karabiner 98k", "weapon_kar98", 2100, "Marksman/Sniper", T )
AddGun( "SKS", "weapon_sks", 2900, "Marksman/Sniper", T )
AddGun( "SVD", "weapon_svd", 5200, "Marksman/Sniper", T )
AddGun( "Barrett M98B", "weapon_m98b", 4200, "Marksman/Sniper", CT )
AddGun( "Mosin-Nagant M38", "weapon_mosin", 1900, "Marksman/Sniper", T )
-- from the wfa pack, they only show if you have it
AddGun( "VSS Vintorez", "weapon_vss", 3400, "Marksman/Sniper", T )
AddGun( "SV-98", "weapon_svo98", 3800, "Marksman/Sniper", T )
AddGun( "SVDS", "weapon_svds", 5300, "Marksman/Sniper", T )
AddGun( "M24", "weapon_m24remington", 3600, "Marksman/Sniper", CT )
AddGun( "M14 DMR", "weapon_m14dmr", 5000, "Marksman/Sniper", CT )
AddGun( "PSG1", "weapon_psg1", 5400, "Marksman/Sniper", CT )
AddGun( "Barrett M82", "weapon_barret82", 8500, "Marksman/Sniper" )

-- Armor
AddItemToBUY( "IIIA Vest", "Armor", "ent_armor_vest3", 450, "Equipment", {} )
AddItemToBUY( "III Vest", "Armor", "ent_armor_vest4", 650, "Equipment", {} )
AddItemToBUY( "IV Vest", "Armor", "ent_armor_vest1", 1000, "Equipment", {} )
AddItemToBUY( "ACH III Helmet", "Armor", "ent_armor_helmet1", 350, "Equipment", {} )
AddItemToBUY( "Ballistic Mask", "Armor", "ent_armor_mask1", 650, "Equipment", {} )

-- Other Shit
AddItemToBUY( "NVG-GPNVG-18", "Armor", "ent_armor_nightvision1", 450, "Equipment", {} )
AddItemToBUY( "Flashlight", "Armor", "hg_flashlight", 250, "Equipment", {} )

-- Melee 
AddItemToBUY( "Machete", "Weapon", "weapon_hg_machete", 300, "Melee", {}, nil, 0 )
AddItemToBUY( "Hatchet", "Weapon", "weapon_hatchet", 300, "Melee", {}, nil, 0 )
AddItemToBUY( "Tomahawk", "Weapon", "weapon_tomahawk", 300, "Melee", {}, nil, 1 )
AddItemToBUY( "Police Tonfa", "Weapon", "weapon_hg_tonfa", 100, "Melee", {}, nil, 1 )
AddItemToBUY( "Battering Ram", "Weapon", "weapon_ram", 100, "Melee", {}, nil, 1 )

-- Medical
AddItemToBUY( "Bandage", "Weapon", "weapon_bandage_sh", 200, "Medical", {} )
AddItemToBUY( "Big Bandage", "Weapon", "weapon_bigbandage_sh", 400, "Medical", {} )
AddItemToBUY( "Medkit", "Weapon", "weapon_medkit_sh", 650, "Medical", {} )
AddItemToBUY( "Tourniquet", "Weapon", "weapon_tourniquet", 150, "Medical", {} )
AddItemToBUY( "Painkillers", "Weapon", "weapon_painkillers", 200, "Medical", {} )
AddItemToBUY( "Morphine", "Weapon", "weapon_morphine", 1000, "Medical", {} )
AddItemToBUY( "Fentanyl", "Weapon", "weapon_fentanyl", 2000, "Medical", {} )
AddItemToBUY( "Epipen", "Weapon", "weapon_adrenaline", 800, "Medical", {} )
AddItemToBUY( "Bloodbag", "Weapon", "weapon_bloodbag", 400, "Medical", {} )
AddItemToBUY( "Mannitol", "Weapon", "weapon_mannitol", 300, "Medical", {} )
AddItemToBUY( "Naloxone", "Weapon", "weapon_naloxone", 100, "Medical", {} )
AddItemToBUY( "Decompression needle", "Weapon", "weapon_needle", 50, "Medical", {} )
AddItemToBUY( "Beta-Blocker", "Weapon", "weapon_betablock", 250, "Medical", {} )

-- Explosive
AddItemToBUY( "M67", "Weapon", "weapon_hg_grenade_tpik", 500, "Explosive", {}, nil, CT )
AddItemToBUY( "M14", "Weapon", "weapon_hg_grenade_incendiary_tpik", 500, "Explosive", {}, nil, CT )
AddItemToBUY( "M18", "Weapon", "weapon_hg_m18_tpik", 350, "Explosive", {} )
AddItemToBUY( "RGD-5", "Weapon", "weapon_hg_rgd_tpik", 450, "Explosive", {}, nil, T )
AddItemToBUY( "Flashbang", "Weapon", "weapon_hg_flashbang_tpik", 250, "Explosive", {} )
AddItemToBUY( "F1", "Weapon", "weapon_hg_f1_tpik", 500, "Explosive", {}, nil, T )
AddItemToBUY( "Molotov", "Weapon", "weapon_hg_molotov_tpik", 400, "Explosive", {}, nil, T )
AddItemToBUY( "Pipe Bomb", "Weapon", "weapon_hg_pipebomb_tpik", 450, "Explosive", {}, nil, T )
AddItemToBUY( "Smoke Bomb", "Weapon", "weapon_hg_smokenade_tpik", 200, "Explosive", {}, nil, T )
AddItemToBUY( "SLAM", "Weapon", "weapon_hg_slam", 900, "Explosive", {}, nil, T )
AddItemToBUY( "Claymore", "Weapon", "weapon_claymore", 900, "Explosive", {}, nil, CT )
AddItemToBUY( "Breach Charge", "Weapon", "weapon_breachcharge", 500, "Explosive", {}, nil, CT )

--Ammo
AddItemToBUY( "7.62x39mm (30)", "Ammo", "ent_ammo_7.62x39mm", 100, "Ammo", {}, 30)
AddItemToBUY( "7.62x39mm BP (30)", "Ammo", "ent_ammo_7.62x39mmbp", 300, "Ammo", {}, 30)
AddItemToBUY( "7.62x39mm SP (30)", "Ammo", "ent_ammo_7.62x39mmsp", 150, "Ammo", {}, 30)

AddItemToBUY( "7.62x54mm (20)", "Ammo", "ent_ammo_7.62x54mm", 100, "Ammo", {}, 20)

AddItemToBUY( "7.62x51mm (20)", "Ammo", "ent_ammo_7.62x51mm", 150, "Ammo", {}, 20)
AddItemToBUY( "7.62x51mm M993 (20)", "Ammo", "ent_ammo_7.62x51mmm993", 300, "Ammo", {}, 20)

AddItemToBUY( ".338 Lapua Magnum (20)", "Ammo", "ent_ammo_.338lapuamagnum", 350, "Ammo", {}, 20)

AddItemToBUY( "9x19mm (30)", "Ammo", "ent_ammo_9x19mmparabellum", 75, "Ammo", {}, 30)
AddItemToBUY( "9x19mm Green Tracer (30)", "Ammo", "ent_ammo_9x19mmgreentracer", 100, "Ammo", {}, 30)
AddItemToBUY( "9x19mm QuakeMaker (30)", "Ammo", "ent_ammo_9x19mmqm", 150, "Ammo", {}, 30)
AddItemToBUY( "9x17mm (30)", "Ammo", "ent_ammo_9x17mm", 75, "Ammo", {}, 30)
AddItemToBUY( "7.65x17mm (30)", "Ammo", "ent_ammo_7.65x17mm", 75, "Ammo", {}, 30)
AddItemToBUY( "9x39mm (30)", "Ammo", "ent_ammo_9x39mm", 200, "Ammo", {}, 30)

AddItemToBUY( "5.56x45mm (30)", "Ammo", "ent_ammo_5.56x45mm", 100, "Ammo", {}, 30)
AddItemToBUY( "5.56x45mm AP (30)", "Ammo", "ent_ammo_5.56x45mmm995", 200, "Ammo", {}, 30)
AddItemToBUY( "5.56x45mm M855 (30)", "Ammo", "ent_ammo_5.56x45mmm855", 150, "Ammo", {}, 30)

AddItemToBUY( "5.45x39mm (30)", "Ammo", "ent_ammo_5.45x39mm", 100, "Ammo", {}, 30)

AddItemToBUY( "4.6x30mm (30)", "Ammo", "ent_ammo_4.6x30mm", 100, "Ammo", {}, 30)

AddItemToBUY( "5.7x28mm (30)", "Ammo", "ent_ammo_5.7x28mm", 100, "Ammo", {}, 30)

AddItemToBUY( "12/70 Gauge (12)", "Ammo", "ent_ammo_12/70gauge", 100, "Ammo", {}, 12)
AddItemToBUY( "12/70 Beanbag (12)", "Ammo", "ent_ammo_12/70beanbag", 25, "Ammo", {}, 12)
AddItemToBUY( "12/70 RIP (12)", "Ammo", "ent_ammo_12/70rip", 250, "Ammo", {}, 12)
AddItemToBUY( "12/70 Slug (12)", "Ammo", "ent_ammo_12/70slug", 150, "Ammo", {}, 12)

AddItemToBUY( ".22 Long Rifle (60)", "Ammo", "ent_ammo_.22longrifle", 50, "Ammo", {}, 60)

AddItemToBUY( ".45 ACP (30)", "Ammo", "ent_ammo_.45acp", 75, "Ammo", {}, 30)
AddItemToBUY( ".45 ACP Hydro-Shock (30)", "Ammo", "ent_ammo_.45acphydroshock", 125, "Ammo", {}, 30)

AddItemToBUY( ".50 Action Express (20)", "Ammo", "ent_ammo_.50actionexpress", 75, "Ammo", {}, 20)
AddItemToBUY( ".50 Action Express Copper (20)", "Ammo", "ent_ammo_.50actionexpresscopper", 100, "Ammo", {}, 20)
AddItemToBUY( ".50 Action Express JHP (20)", "Ammo", "ent_ammo_.50actionexpressjhp", 100, "Ammo", {}, 20)

AddItemToBUY( ".357 Magnum (20)", "Ammo", "ent_ammo_.357magnum", 75, "Ammo", {}, 20)
AddItemToBUY( ".38 Special (20)", "Ammo", "ent_ammo_.38special", 75, "Ammo", {}, 20)
AddItemToBUY( ".40 Smith & Wesson (30)", "Ammo", "ent_ammo_.40sw", 75, "Ammo", {}, 30)
AddItemToBUY( ".44 Remington Magnum (20)", "Ammo", "ent_ammo_.44remingtonmagnum", 75, "Ammo", {}, 20)

AddItemToBUY( "Arrow", "Ammo", "ent_ammo_arrow", 25, "Ammo", {}, 5)

AddItemToBUY( "9x18mm (30)", "Ammo", "ent_ammo_9x18mm", 60, "Ammo", {}, 30)
AddItemToBUY( "9x18mm PBM (30)", "Ammo", "ent_ammo_9x18mmpbm", 125, "Ammo", {}, 30)
AddItemToBUY( "9x19mm PBP (30)", "Ammo", "ent_ammo_9x19mmpbp", 200, "Ammo", {}, 30)
AddItemToBUY( "7.62x25mm (30)", "Ammo", "ent_ammo_7.62x25mm", 75, "Ammo", {}, 30)
AddItemToBUY( "5.45x39mm 7N22 (30)", "Ammo", "ent_ammo_5.45x39mm7n22", 200, "Ammo", {}, 30)
AddItemToBUY( "7.62x54mm 7N26 (20)", "Ammo", "ent_ammo_7.62x54mm7n26", 300, "Ammo", {}, 20)
AddItemToBUY( "9x39mm SP-6 (30)", "Ammo", "ent_ammo_9x39mmsp6", 300, "Ammo", {}, 30)
AddItemToBUY( "4.6x30mm AP (30)", "Ammo", "ent_ammo_4.6x30mmap", 200, "Ammo", {}, 30)
AddItemToBUY( "5.7x28mm AP (30)", "Ammo", "ent_ammo_5.7x28mmap", 200, "Ammo", {}, 30)
AddItemToBUY( ".366 TKM (30)", "Ammo", "ent_ammo_.366tkmfmj", 100, "Ammo", {}, 30)
AddItemToBUY( "12.7x55mm (20)", "Ammo", "ent_ammo_12.7x55mm", 250, "Ammo", {}, 20)
AddItemToBUY( "20/70 Gauge (12)", "Ammo", "ent_ammo_20/70gauge", 75, "Ammo", {}, 12)
AddItemToBUY( "23x75mm (10)", "Ammo", "ent_ammo_23x75sh10", 150, "Ammo", {}, 10)
AddItemToBUY( "Crossbow Bolt (5)", "Ammo", "ent_ammo_armature", 50, "Ammo", {}, 5)
AddItemToBUY( "Taser Cartridge (2)", "Ammo", "ent_ammo_tasercartridge", 50, "Ammo", {}, 2)
AddItemToBUY( ".300 Blackout (30)", "Ammo", "ent_ammo_.300aacblackout", 125, "Ammo", {}, 30)
AddItemToBUY( ".50 BMG (10)", "Ammo", "ent_ammo_.50bmg", 350, "Ammo", {}, 10)

--\\Buying
MODE.BuyTime = 40
MODE.AttachmentPrice = 50

function MODE.IsItemAvailable(item)
	return zb.WeaponExists(item.ItemClass) or scripted_ents.GetStored(item.ItemClass) != nil
end

function MODE.CanTeamBuy(item, team_id)
	return !item.TeamBased or item.TeamBased == team_id
end

function MODE.HasItem(ply, item)
	if(item.Type == "Weapon")then return ply:HasWeapon(item.ItemClass) end
	if(item.Type == "Ammo")then return false end

	if(item.ItemClass == "hg_flashlight")then
		local inv = ply:GetNetVar("Inventory", {})

		return inv["Weapons"] and inv["Weapons"]["hg_flashlight"] or false
	end

	return table.HasValue(ply:GetNetVar("Armor", {}), (string.Replace(item.ItemClass, "ent_armor_", "")))
end

-- if you already have the gun then you only pay for the new attachments
function MODE.GetBuyPrice(ply, item, atts)
	local owned = MODE.HasItem(ply, item)
	local price = owned and 0 or item.Price
	local new_atts, used = {}, {}
	local wep = owned and item.Type == "Weapon" and ply:GetWeapon(item.ItemClass)
	local current = IsValid(wep) and wep:GetNetVar("attachments", wep.attachments) or {}

	for _, att in ipairs(atts) do
		local slot = zb.GetAttachmentSlot(att)

		if(!slot or used[slot] or !zb.CanAttach(item.ItemClass, att))then continue end

		used[slot] = true

		if(!current[slot] or current[slot][1] != att)then
			new_atts[#new_atts + 1] = att
			price = price + MODE.AttachmentPrice
		end
	end

	return price, new_atts, owned
end

-- all ammo you can buy for this gun, the normal one is first
function MODE.GetGunAmmo(class)
	local wep = weapons.Get(class)
	local ammo = wep and (wep.Primary and wep.Primary.Ammo != "none" and wep.Primary.Ammo or wep.Ammo)
	local result = {}

	if(!ammo)then return result end

	for _, info in ipairs(wep.AmmoTypes2 and wep.AmmoTypes2[ammo] or {{ammo}}) do
		local ammo_type = hg.ammotypeshuy[info[1]]
		if(!ammo_type)then continue end

		for name, item in pairs(MODE.BuyItems["Ammo"]) do
			if(istable(item) and item.ItemClass == "ent_ammo_" .. ammo_type.name)then
				result[#result + 1] = name
			end
		end
	end

	return result
end

-- quick buy extras, only gives {category, name} of the stuff you dont have yet
function MODE.GetQuickBuy(ply)
	local list = {}
	local armor = ply:GetNetVar("Armor", {})
	local grenade = ply:Team() == T and "RGD-5" or "M67"

	if(!armor["torso"])then list[#list + 1] = {"Equipment", "IIIA Vest"} end
	if(!armor["head"])then list[#list + 1] = {"Equipment", "ACH III Helmet"} end
	if(!ply:HasWeapon("weapon_medkit_sh"))then list[#list + 1] = {"Medical", "Medkit"} end
	if(!ply:HasWeapon(MODE.BuyItems["Explosive"][grenade].ItemClass))then list[#list + 1] = {"Explosive", grenade} end

	-- ammo for the big gun, or the pistol if thats all you have
	local gun

	for _, wep in ipairs(ply:GetWeapons()) do
		if(wep.weaponInvCategory == 1 or (wep.weaponInvCategory == 2 and !gun))then
			gun = wep
		end
	end

	if(gun and gun:GetMaxClip1() > 0 and ply:GetAmmoCount(gun:GetPrimaryAmmoType()) < gun:GetMaxClip1() * 2)then
		local ammo = MODE.GetGunAmmo(gun:GetClass())[1]

		if(ammo)then list[#list + 1] = {"Ammo", ammo} end
	end

	return list
end
--//

function MODE:HG_MovementCalc_2( mul, ply, cmd, mv )
    if (zb.ROUND_START or 0) + 20 > CurTime() and cmd then
        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_FORWARD)
        cmd:RemoveKey(IN_BACK)
        cmd:RemoveKey(IN_MOVELEFT)
        cmd:RemoveKey(IN_MOVERIGHT)

        if mv then
            mv:RemoveKey(IN_ATTACK)
            mv:RemoveKey(IN_FORWARD)
            mv:RemoveKey(IN_BACK)
            mv:RemoveKey(IN_MOVELEFT)
            mv:RemoveKey(IN_MOVERIGHT)
        end

        if IsValid(ply) and IsValid(ply:GetWeapon("weapon_hands_sh")) then
            cmd:SelectWeapon(ply:GetWeapon("weapon_hands_sh"))
            if SERVER then ply:SelectWeapon("weapon_hands_sh") end
        end
        
        mul[1] = 0
    end
end

function MODE:PlayerCanLegAttack( ply )
	if zb.CROUND == "dm" and (zb.ROUND_START or 0) + 20 > CurTime() then
		return false
	end
end
