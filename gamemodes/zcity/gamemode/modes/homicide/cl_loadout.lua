local MODE = MODE

local clr_main = Color(0, 100, 255)
local clr_tab = Color(15, 15, 22, 235)
local clr_dim = Color(165, 165, 175)
local clr_cost = Color(110, 165, 255)
local clr_empty = Color(45, 45, 55)
local clr_warn = Color(200, 30, 30)


local S = zb.MenuScale
local click_sound = zb.MenuClick
local draw_icon = zb.DrawItemIcon

--\\Menu
local PANEL = {}

PANEL.Title = "Traitors Loadout"

function PANEL:Init()
	-- dont put this on PANEL, vgui.Create merges the tables and then the shooter loadout ends up in here
	self.Data = MODE
	self.Mode = "standard"
	self.Category = self.Data.LoadoutCategories[1]
	self.WarnTime = 0
	self.PointsLerp = 0
	self.Items = {}
end

function PANEL:Paint(w, h)
	local margin = S(24)
	local bar_w = w - margin * 2
	local used = self.Data.GetLoadoutCost(self.Items)
	local warn = math.Clamp(self.WarnTime - CurTime(), 0, 1)

	draw.SimpleText(self.Title, "ZCity_Small", margin, S(42), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(used .. " / " .. self.Data.LoadoutPoints, "ZCity_Tiny", w - margin, S(82), clr_dim:Lerp(clr_warn, warn), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	self.PointsLerp = LerpFT(0.15, self.PointsLerp, used)

	local bar_h = S(10)
	local y = S(100)

	surface.SetDrawColor(clr_empty)
	surface.DrawRect(margin, y, bar_w, bar_h)
	surface.SetDrawColor(clr_main:Lerp(clr_warn, warn))
	surface.DrawRect(margin, y, bar_w * math.min(self.PointsLerp / self.Data.LoadoutPoints, 1), bar_h)
end

function PANEL:Load(mode)
	self.Mode = mode
	-- make a copy or else it changes the role itself
	self.Items = table.Copy(self.Data.ParseLoadout(GetConVar(self.Data.LoadoutConVars[mode]):GetString()) or self.Data.GetLoadoutRoleItems(self.Data.LoadoutRoles[1], mode))
	self:Refresh()
end

function PANEL:Save()
	RunConsoleCommand(self.Data.LoadoutConVars[self.Mode], #self.Items > 0 and table.concat(self.Items, ",") or self.Data.LoadoutEmpty or "none")
	self:Refresh()
end

function PANEL:Refresh()
	self.RoleName = self.Data.GetLoadoutRoleName(self.Items, self.Mode)
	self:BuildEquipped()
end

-- what you would have if you take this item, same slot gets swapped
function PANEL:GetItemsWith(id)
	local slot = self.Data.LoadoutItemsByID[id].Slot
	local items = {}

	for _, other_id in ipairs(self.Items) do
		if(!slot or self.Data.LoadoutItemsByID[other_id].Slot != slot)then
			items[#items + 1] = other_id
		end
	end

	items[#items + 1] = id

	return items
end

function PANEL:CanTake(id)
	return self.Data.GetLoadoutCost(self:GetItemsWith(id)) <= self.Data.LoadoutPoints
end

function PANEL:ToggleItem(id)
	if(table.HasValue(self.Items, id))then
		table.RemoveByValue(self.Items, id)
	elseif(self:CanTake(id))then
		self.Items = self:GetItemsWith(id)
	else
		self.WarnTime = CurTime() + 1
		surface.PlaySound("buttons/button10.wav")

		return
	end

	click_sound()
	self:Save()
end

function PANEL:AddTile(parent, x, y, w, h, delay)
	local tile = vgui.Create("ZB_MenuTile", parent)
	tile:SetPos(x, y)
	tile:SetSize(w, h)
	tile:Appear(delay)

	return tile
end

--=\\Round type
function PANEL:BuildTypes()
	local w = self:GetWide()
	local margin, gap = S(24), S(8)
	local type_w = S(90)

	for i, info in ipairs({{"standard", "STD"}, {"soe", "SOE"}}) do
		local tile = self:AddTile(self, w - margin - type_w * (3 - i) - gap * (2 - i), S(24), type_w, S(34), 0.1)
		tile.ColorBG = clr_tab
		tile.Title = info[2]
		tile.IsSelected = function() return self.Mode == info[1] end
		tile.DoClick = function()
			click_sound()
			self:Load(info[1])
		end
	end
end
--=//

function PANEL:Build()
	local w = self:GetWide()
	local margin, gap = S(24), S(8)
	local inner = w - margin * 2

	self:BuildTypes()

	--=\\Roles
	local roles = #self.Data.LoadoutRoles
	local role_w = (inner - gap * (roles - 1)) / roles

	for i, role in ipairs(self.Data.LoadoutRoles) do
		local tile = self:AddTile(self, margin + (i - 1) * (role_w + gap), S(130), role_w, S(120), 0.1 + i * 0.03)
		tile.IsSelected = function() return self.RoleName == role.Name end
		tile.PaintContent = function(_, tw, th, grow)
			local icon = self.Data.LoadoutItemsByID[role.Icon]

			if(icon)then
				draw_icon(icon, S(10) - grow, S(12) - grow, tw - S(20) + grow * 2, th - S(50) + grow * 2)
			else
				draw.SimpleText("?", "ZCity_Small", tw / 2, th / 2 - S(12), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			draw.SimpleText(role.Name, "ZCity_SuperTiny", tw / 2, th - S(20), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		tile.DoClick = function()
			click_sound()
			self.Items = table.Copy(self.Data.GetLoadoutRoleItems(role, self.Mode))
			self:Save()
		end
	end
	--=//

	--=\\Categories
	local tabs = #self.Data.LoadoutCategories
	local tab_w = (inner - gap * (tabs - 1)) / tabs

	for i, category in ipairs(self.Data.LoadoutCategories) do
		local tile = self:AddTile(self, margin + (i - 1) * (tab_w + gap), S(278), tab_w, S(36), 0.2 + i * 0.03)
		tile.ColorBG = clr_tab
		tile.Title = category
		tile.IsSelected = function() return self.Category == category end
		tile.DoClick = function()
			if(self.Category == category)then return end

			click_sound()
			self.Category = category
			self:BuildItems(0)
		end
	end
	--=//

	self.Grid = vgui.Create("Panel", self)
	self.Grid:SetPos(margin, S(326))
	self.Grid:SetSize(inner, S(430))

	self.Equipped = vgui.Create("Panel", self)
	self.Equipped:SetPos(margin, S(796))
	self.Equipped:SetSize(inner, S(70))

	self:BuildItems(0.25)
	self:Load(self.Mode)
end

function PANEL:BuildItems(delay)
	self.Grid:Clear()

	local gap, columns = S(8), 5
	local tile_w = (self.Grid:GetWide() - gap * (columns - 1)) / columns
	local tile_h = S(120)
	local index = 0

	for _, item in ipairs(self.Data.LoadoutItems) do
		if(item.Category != self.Category or !self.Data.IsLoadoutItemAvailable(item))then continue end

		local id = item.ID
		local tile = self:AddTile(self.Grid, (index % columns) * (tile_w + gap), math.floor(index / columns) * (tile_h + gap), tile_w, tile_h, delay + index * 0.02)
		tile.IsSelected = function() return table.HasValue(self.Items, id) end
		tile.DoClick = function() self:ToggleItem(id) end
		tile.PaintContent = function(this, tw, th, grow)
			local available = this:IsSelected() or self:CanTake(id)
			local pad = S(10)

			this.AvailableLerp = LerpFT(0.2, this.AvailableLerp or 1, available and 1 or 0.3)

			local clr_text = ColorAlpha(color_white, 255 * this.AvailableLerp)

			if(!item.Hint)then
				draw_icon(self.Data.LoadoutItemsByID[id], pad - grow, pad - grow, tw - S(56) + grow * 2, th - S(48) + grow * 2, 255 * this.AvailableLerp)
				draw.SimpleText(item.Name, "ZCity_SuperTiny", pad, th - S(18), clr_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			else
				draw.SimpleText(item.Name, "ZCity_Tiny", pad, th / 2 - S(4), clr_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(item.Hint, "ZCity_SuperTiny", pad, th / 2 + S(20), ColorAlpha(clr_dim, 255 * this.AvailableLerp), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			draw.SimpleText(item.Cost, "ZCity_Tiny", tw - pad, S(20), ColorAlpha(clr_cost:Lerp(color_white, this.SelectLerp), 255 * this.AvailableLerp), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		index = index + 1
	end
end

-- everything you are bringing, click it to remove
function PANEL:BuildEquipped()
	self.Equipped:Clear()

	local gap = S(6)
	local count = #self.Items
	local tile_w = math.min(S(110), (self.Equipped:GetWide() - gap * (count - 1)) / math.max(count, 1))

	for i, id in ipairs(self.Items) do
		local item = self.Data.LoadoutItemsByID[id]
		local tile = vgui.Create("ZB_MenuTile", self.Equipped)
		tile:SetPos((i - 1) * (tile_w + gap), 0)
		tile:SetSize(tile_w, self.Equipped:GetTall())
		tile.DoClick = function() self:ToggleItem(id) end
		tile.PaintContent = function(_, tw, th, grow)
			if(!item.Hint)then
				draw_icon(self.Data.LoadoutItemsByID[id], S(8) - grow, S(8) - grow, tw - S(16) + grow * 2, th - S(16) + grow * 2)
			else
				local words = string.Explode(" ", item.Name)

				for line, word in ipairs(words) do
					draw.SimpleText(word, "ZCity_SuperTiny", tw / 2, th / 2 + (line - (#words + 1) / 2) * S(17), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
		end
	end
end

vgui.Register("HMCD_TraitorsLoadout", PANEL, "EditablePanel")
--//

--\\Gunman kits, uses the same stuff from the menu above
local PANEL = {}

function PANEL:Paint(w, h)
	draw.SimpleText("Gunman Kit", "ZCity_Small", S(24), S(42), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function PANEL:Load(mode)
	self.Mode = mode
	self.Kit = MODE.GetGunmanKit(GetConVar(MODE.GunmanConVars[mode]):GetString(), mode)
end

function PANEL:Build()
	local margin, gap = S(24), S(12)
	local count = #MODE.GunmanKits
	local card_w = (self:GetWide() - margin * 2 - gap * (count - 1)) / count

	self:BuildTypes()
	self:Load(self.Mode)

	for i, kit in ipairs(MODE.GunmanKits) do
		local tile = self:AddTile(self, margin + (i - 1) * (card_w + gap), S(90), card_w, S(300), 0.1 + i * 0.05)
		tile.IsSelected = function() return self.Kit == kit end
		tile.PaintContent = function(_, tw, th, grow)
			local pad = S(20)
			local items = kit.Items or {}
			local icon_w = tw - pad * 2

			-- shows the first gun he can get, then the small stuff under it
			draw_icon({Class = MODE.GetGunmanGuns(kit, self.Mode)[1]}, pad - grow, pad - grow, icon_w + grow * 2, S(110) + grow * 2)

			for index, class in ipairs(items) do
				draw_icon({Class = class}, pad + (index - 1) * icon_w / #items, S(145), icon_w / #items, S(55))
			end

			draw.SimpleText(kit.Name, "ZCity_Tiny", tw / 2, th - S(62), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(kit.Hint, "ZCity_SuperTiny", tw / 2, th - S(32), clr_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		tile.DoClick = function()
			click_sound()
			self.Kit = kit
			RunConsoleCommand(MODE.GunmanConVars[self.Mode], kit.ID)
		end
	end
end

vgui.Register("HMCD_GunmanKits", PANEL, "HMCD_TraitorsLoadout")
--//

hook.Add("radialOptions", "HMCD_TraitorArmor", function()
	if(!lply:Alive() or lply.organism and lply.organism.otrub)then return end

	for _, item in ipairs(MODE.LoadoutItems) do
		if(item.Armor and hg.HasTraitorSkill(lply, item.ID))then
			hg.radialOptions[#hg.radialOptions + 1] = {function()
				net.Start("HMCD_TraitorArmor")
					net.WriteString(item.ID)
				net.SendToServer()
			end, "Put on " .. string.lower(item.Name)}
		end
	end
end)

local function open_menu(parent, class)
	parent:SetAlpha(0)
	parent.Paint = zb.PaintGrid
	parent:AlphaTo(255, 0.15, 0)

	-- the parent goes a bit off the screen
	local w, h = math.min(parent:GetWide(), ScrW() - parent:GetX()), parent:GetTall()

	local menu = vgui.Create(class, parent)
	menu:SetSize(w, h)
	menu:Build()

	-- same slide animation like the appearance menu
	menu:SetPos(0, h)
	menu:MoveTo(0, 0, 0.4, 0, 0.2)
	menu:SetAlpha(0)
	menu:AlphaTo(255, 0.2, 0.1)

	return menu
end

function hg.DrawTraitorsLoadout(parent)
	return open_menu(parent, "HMCD_TraitorsLoadout")
end

function hg.DrawGunmanKits(parent)
	return open_menu(parent, "HMCD_GunmanKits")
end
