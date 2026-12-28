-- the pointshop is gone, but some clothing mods from the workshop still ask for it
-- this just tells them that everybody has everything, dont remove it or their clothes break
hg.PointShop = {Items = {}}
hg.Appearance = hg.Appearance or {}

function hg.PointShop:CreateItem(uid, name, model, bodygroups, skin, pos, price, donate, data)
	self.Items[uid] = {ID = uid, DATA = data or {}}
end

function hg.Appearance.GetAccessToAll()
	return true
end

local plyMeta = FindMetaTable("Player")

function plyMeta:PS_HasItem()
	return true
end

if CLIENT then
	function hg.PointShop:SendNET(name, vars, callback)
		local data = {items = {}}

		if IsValid(LocalPlayer()) then LocalPlayer().PS_MyItensens = data end
		if callback then callback(data) end
	end
end

-- the mods add their gloves here
hook.Add("Think", "ZPointshopLoaded", function()
	hook.Remove("Think", "ZPointshopLoaded")
	hook.Run("ZPointshopLoaded")
end)
