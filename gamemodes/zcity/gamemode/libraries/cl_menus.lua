-- the tiles and icons for the menus, traitors loadout, gunman kit, buy menu and shooter loadout all use this

local clr_main = Color(0, 100, 255)
local clr_selected = Color(0, 50, 130, 235)
local clr_tile = Color(42, 44, 56, 235)
local clr_line = Color(80, 80, 100)
local clr_dim = Color(165, 165, 175)

function zb.MenuScale(num)
	return math.Round(num * ScrH() / 900)
end

function zb.MenuClick()
	for i = 1, 3 do
		surface.PlaySound("shitty/tap_depress.wav")
	end
end

function zb.DrawItemIcon(item, x, y, w, h, alpha)
	local mat

	if(item.Icon)then
		item.IconMaterial = item.IconMaterial or Material(item.Icon)
		mat = item.IconMaterial
	else
		local wep = weapons.GetStored(item.Class or "weapon_hands_sh")
		local ent = !wep and scripted_ents.GetStored(item.Class)

		mat = wep and (wep.WepSelectIcon2 or wep.WepSelectIcon)

		-- some stuff only has the spawnmenu icon
		if(type(mat) != "IMaterial")then
			local path = wep and wep.IconOverride or ent and ent.t.IconOverride

			if(path)then
				item.IconMaterial = item.IconMaterial or Material(path)
				mat = item.IconMaterial
			end
		end
	end

	if(type(mat) != "IMaterial" or mat:IsError())then return end

	local mat_w, mat_h = math.max(mat:Width(), 1), math.max(mat:Height(), 1)
	local scale = math.min(w / mat_w, h / mat_h)

	surface.SetDrawColor(255, 255, 255, alpha or 255)
	surface.SetMaterial(mat)
	surface.DrawTexturedRect(x + (w - mat_w * scale) / 2, y + (h - mat_h * scale) / 2, mat_w * scale, mat_h * scale)

	return true
end

--\\Tile
local PANEL = {}

function PANEL:Init()
	self:SetText("")
	self.HoverLerp = 0
	self.SelectLerp = 0
	self.ColorBG = clr_tile
end

function PANEL:IsSelected()
	return false
end

function PANEL:Appear(delay)
	self:SetAlpha(0)
	self:AlphaTo(255, 0.2, delay)
end

function PANEL:Paint(w, h)
	self.HoverLerp = LerpFT(0.2, self.HoverLerp, self:IsHovered() and 1 or 0)
	self.SelectLerp = LerpFT(0.2, self.SelectLerp, self:IsSelected() and 1 or 0)

	surface.SetDrawColor(self.ColorBG:Lerp(clr_selected, self.SelectLerp))
	surface.DrawRect(0, 0, w, h)

	self:PaintContent(w, h, zb.MenuScale(4) * self.HoverLerp)

	surface.SetDrawColor(clr_line:Lerp(clr_main, math.max(self.HoverLerp, self.SelectLerp)))
	surface.DrawOutlinedRect(0, 0, w, h, self:IsSelected() and 2 or 1)
end

function PANEL:PaintContent(w, h, grow)
	draw.SimpleText(self.Title, "ZCity_Tiny", w / 2, h / 2, clr_dim:Lerp(color_white, math.max(self.HoverLerp, self.SelectLerp)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("ZB_MenuTile", PANEL, "DButton")
--//
