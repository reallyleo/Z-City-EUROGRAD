-- saves how the player looks so it still works if he died or left
-- the end screen, the role card and the main menu use it
function zb.GetPlayerLook(ply)
	local look = {
		model = ply:GetModel(),
		skin = ply:GetSkin(),
		bodygroups = {},
		mats = {},
		clothes = {},
		accessories = ply:GetNetVar("Accessories"),
		armor = {},
	}

	for i = 0, ply:GetNumBodyGroups() - 1 do
		look.bodygroups[i + 1] = ply:GetBodygroup(i)
	end

	for i = 0, 31 do
		local mat = ply:GetSubMaterial(i)

		if(mat and mat != "")then
			look.mats[#look.mats + 1] = {i, mat}
		end
	end

	for _, slot in ipairs({"main", "pants", "boots"}) do
		look.clothes[slot] = ply:GetNWString("Colthes" .. slot, "normal")
	end

	if(!ply:GetNetVar("HideArmorRender", false))then
		for placement, armor in pairs(ply:GetNetVar("Armor", {})) do
			look.armor[#look.armor + 1] = {placement, armor, ply:GetNWString("ArmorMaterials" .. armor), ply:GetNWInt("ArmorSkins" .. armor, 0)}
		end
	end

	return look
end
