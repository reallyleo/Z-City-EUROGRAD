-- same colors as the settings menu
local clr_title = Color(60, 60, 60, 235)
local clr_title_line = Color(42, 42, 42)
local clr_line = Color(75, 75, 75)
local clr_box = Color(20, 20, 20)
local clr_select = Color(255, 255, 255, 28)
local clr_text = Color(215, 215, 215)
local clr_dim = Color(150, 150, 150)
local clr_off = Color(95, 95, 95)
local clr_warn = Color(225, 85, 85)
local clr_red = Color(180, 30, 30)
local clr_green = Color(80, 140, 50)

local ROW_NUM, GAP_NUM = 24, 3
local SECTION_NUM = 140

-- cl_menus.lua loads after this one
local function S(num) return zb.MenuScale(num) end
local function click_sound() zb.MenuClick() end

local state = {}
local menu

local function PaintRow(w, h, hover)
	local light = 43 + 22 * hover

	surface.SetDrawColor(light, light, light, 235)
	surface.DrawRect(0, 0, w, h)
	surface.SetDrawColor(light + 12, light + 12, light + 12, 235)
	surface.DrawRect(0, h - S(2), w, S(2))
end

local function send_action(id, target, everyone, arg)
	net.Start("zb_admin_action")
		net.WriteString(id)
		net.WriteBool(everyone or false)
		net.WriteEntity(IsValid(target) and target or NULL)
		net.WriteString(arg or "")
	net.SendToServer()
end

net.Receive("zb_admin_state", function()
	for _, name in ipairs({"god", "cloak", "noclip", "ammo", "roundstop", "karmaon", "karmatell"}) do
		state[name] = net.ReadBool()
	end

	state.laststand = net.ReadUInt(7)
end)

local function get_esp()
	return hg.AdminSystem and hg.AdminSystem:GetModule("esp") or {}
end

local function get_mode_name(key)
	if(!key or key == "")then return "Random" end

	local types = zb.modes.hmcd and zb.modes.hmcd.TypeNames
	if(types and types[key])then return key == "standard" and "Homicide" or types[key] end

	for _, mode in pairs(zb.modes) do
		if(mode.name == key and mode.PrintName)then return mode.PrintName end
	end

	-- the ones like soe or standard only have a name on the server, so it sends them
	for _, info in ipairs(zb.availableModes or {}) do
		if(info.key == key)then return info.name end
	end

	return key
end

--\\Picker
-- a list with a search bar, for the items, classes and maps
local PANEL = {}

function PANEL:Paint(w, h)
	zb.PaintGrid(self, w, h)

	surface.SetDrawColor(clr_line)
	surface.DrawOutlinedRect(0, 0, w, h, 1)

	draw.SimpleText(self.Title, "ZCity_Tiny", S(16), S(27), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

-- items are {Name = "", Value = "", Class = "", Section = ""}, Class is only for the icon
-- sections is the order of them on the left, leave it out if you dont need any
local last_section

function PANEL:Build(title, items, on_pick, sections)
	local w, h = self:GetSize()

	self.Title = title
	self.Items = items
	self.OnPick = on_pick

	local close = vgui.Create("ZB_AdminRow", self)
	close:SetPos(w - S(44), S(12))
	close:SetSize(S(30), S(30))
	close.Title = "X"
	close.OnUse = function() self:Remove() end

	self.Search = vgui.Create("DTextEntry", self)
	self.Search:SetPos(S(16), S(54))
	self.Search:SetSize(w - S(32), S(30))
	self.Search:SetFont("ZCity_SuperTiny")
	self.Search:SetPlaceholderText("Search")
	self.Search.Paint = function(this, sw, sh)
		surface.SetDrawColor(clr_box)
		surface.DrawRect(0, 0, sw, sh)
		surface.SetDrawColor(clr_line)
		surface.DrawOutlinedRect(0, 0, sw, sh, 1)

		if(this:GetValue() == "")then
			draw.SimpleText("Search", "ZCity_SuperTiny", S(6), sh / 2, clr_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		this:DrawTextEntryText(color_white, clr_line, color_white)
	end
	self.Search:SetUpdateOnType(true)
	self.Search.OnValueChange = function() self:Fill() end

	local left = sections and S(SECTION_NUM + 10) or 0

	if(sections)then self:AddSections(sections) end

	self.Scroll = vgui.Create("DScrollPanel", self)
	self.Scroll:SetPos(S(16) + left, S(94))
	self.Scroll:SetSize(w - S(32) - left, h - S(110))
	self.Scroll:GetVBar():SetWide(S(6))
	self.Scroll:GetVBar():SetHideButtons(true)
	self.Scroll:GetVBar().Paint = function() end
	self.Scroll:GetVBar().btnGrip.Paint = function(_, bw, bh)
		surface.SetDrawColor(clr_line)
		surface.DrawRect(0, 0, bw, bh)
	end

	self:Fill()
end

function PANEL:AddSections(sections)
	local count = {}
	for _, item in ipairs(self.Items) do count[item.Section] = (count[item.Section] or 0) + 1 end

	self.Section = last_section
	local y = S(94)

	for _, name in ipairs(sections) do
		if(!count[name])then continue end
		self.Section = self.Section or name

		local row = vgui.Create("ZB_AdminRow", self)
		row:SetPos(S(16), y)
		row:SetSize(S(SECTION_NUM), S(30))
		row.IsSelected = function() return self.Section == name and self.Search:GetValue() == "" end
		row.PaintContent = function(_, rw, rh)
			draw.SimpleText(name, "ZB_Admin", S(8), rh / 2, clr_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(count[name], "ZB_AdminSmall", rw - S(6), rh / 2, clr_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		row.OnUse = function()
			self.Section, last_section = name, name
			self.Search:SetText("")
			self:Fill()
		end

		y = y + S(34)
	end
end

function PANEL:Fill()
	self.Scroll:Clear()
	self.Scroll:GetVBar():SetScroll(0)

	local search = string.lower(self.Search:GetValue())
	local icons = self.Items[1] and self.Items[1].Class
	local columns, gap = 3, S(6)
	local tile_w = (self.Scroll:GetWide() - S(12) - gap * (columns - 1)) / columns
	local tile_h = icons and S(86) or S(40)
	local index = 0

	local shown = {}

	for _, item in ipairs(self.Items) do shown[#shown + 1] = item end

	-- for the ones that arent in the list
	if(self.GetTyped and search != "")then shown[#shown + 1] = self.GetTyped(string.Trim(self.Search:GetValue())) end

	for _, item in ipairs(shown) do
		-- searching looks in all of them
		if(self.Section and search == "" and item.Section != self.Section)then continue end
		if(search != "" and !string.find(string.lower(item.Name .. " " .. item.Value), search, 1, true))then continue end

		local tile = vgui.Create("ZB_AdminRow", self.Scroll)
		tile:SetPos((index % columns) * (tile_w + gap), math.floor(index / columns) * (tile_h + gap))
		tile:SetSize(tile_w, tile_h)
		tile:SetTooltip(item.Value)
		tile.PaintContent = function(this, tw, th)
			local grow = S(4) * this.HoverLerp
			local has_icon = icons and zb.DrawItemIcon(item, S(8) - grow, S(6) - grow, tw - S(16) + grow * 2, th - S(34) + grow * 2)

			draw.SimpleText(item.Name, "ZCity_VerySuperTiny", tw / 2, has_icon and th - S(14) or th / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		tile.OnUse = function()
			self.OnPick(item.Value)
		end

		index = index + 1
	end
end

function PANEL:Think()
	if(!IsValid(menu))then self:Remove() end
end

vgui.Register("ZB_AdminPicker", PANEL, "EditablePanel")

local picker

local function open_picker(title, items, on_pick, get_typed, sections)
	if(IsValid(picker))then picker:Remove() end

	local w, h = S(sections and 710 or 560), S(620)

	picker = vgui.Create("ZB_AdminPicker")
	picker:SetSize(w, h)
	picker:Center()
	picker:MakePopup()
	picker.GetTyped = get_typed
	picker:Build(title, items, on_pick, sections)
	picker:SetAlpha(0)
	picker:AlphaTo(255, 0.15)
end

local give_sections = {"Pistols", "SMGs", "Rifles", "Carbines", "Shotguns", "Snipers", "Machine guns", "Launchers", "Explosives", "Melee", "Medicine", "Armor", "Ammo", "Other"}

local category_sections = {
	["Weapons - Pistols"] = "Pistols",
	["Weapons - Machine-Pistols"] = "SMGs",
	["Weapons - Assault Rifles"] = "Rifles",
	["Weapons - Carbines"] = "Carbines",
	["Weapons - Shotguns"] = "Shotguns",
	["Weapons - Sniper Rifles"] = "Snipers",
	["Weapons - Machineguns"] = "Machine guns",
	["Weapons - Grenade Launchers"] = "Launchers",
	["Weapons - Explosive"] = "Explosives",
	["Weapons - Melee"] = "Melee",
}

local function get_section(class, category)
	if(string.StartsWith(class, "ent_armor_"))then return "Armor" end
	if(string.StartsWith(class, "ent_ammo_"))then return "Ammo" end
	if(category and string.find(category, "Medicine", 1, true))then return "Medicine" end
	if(!category and weapons.IsBasedOn(class, "weapon_melee"))then return "Melee" end

	return category_sections[category] or "Other"
end

local function get_give_items()
	local items = {}

	for _, wep in ipairs(weapons.GetList()) do
		local class = wep.ClassName

		if(zb.CanAdminGive(class) and !string.find(class, "_base", 1, true))then
			items[#items + 1] = {Name = language.GetPhrase(wep.PrintName or class), Value = class, Class = class, Section = get_section(class, wep.Category)}
		end
	end

	for class, ent in pairs(scripted_ents.GetList()) do
		if(zb.CanAdminGive(class))then
			items[#items + 1] = {Name = language.GetPhrase(ent.t.PrintName or class), Value = class, Class = class, Section = get_section(class)}
		end
	end

	table.sort(items, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)

	return items
end

net.Receive("zb_admin_maps", function()
	local items = {}

	for i, map in ipairs(string.Explode("\n", util.Decompress(net.ReadData(net.ReadUInt(16))) or "")) do
		items[i] = {Name = map, Value = map}
	end

	open_picker("Change map", items, function(map)
		Derma_Query("Change the map to " .. map .. "?", "Are you sure?", "Yes", function() send_action("changemap", nil, false, map) end, "No")
	end)
end)
--//

--\\Row
-- one row like in the settings, can be a button or a switch
local PANEL = {}

function PANEL:Init()
	self:SetText("")
	self.HoverLerp = 0
	self.StateLerp = 0
end

function PANEL:Paint(w, h)
	local works = !self.CanUse or self.CanUse()

	self.HoverLerp = LerpFT(0.25, self.HoverLerp, works and self:IsHovered() and 1 or 0)

	PaintRow(w, h, self.HoverLerp)

	if(self.IsSelected and self:IsSelected())then
		surface.SetDrawColor(clr_select)
		surface.DrawRect(0, 0, w, h)
	end

	self:PaintContent(w, h, works and (self.Color or clr_text) or clr_off)

	if(self.GetState)then
		local on = self.GetState() and true or false

		-- so it doesnt slide when the menu opens
		self.StateLerp = self.WasPainted and LerpFT(0.2, self.StateLerp, on and 1 or 0) or on and 1 or 0
		self.WasPainted = true

		local box_w, box_h = S(24), S(13)
		local x, y = self.Centered and (w - box_w) / 2 or w - box_w - S(5), math.floor((h - box_h) / 2)
		local knob = box_h - S(4)

		surface.SetDrawColor(clr_box)
		surface.DrawRect(x, y, box_w, box_h)
		surface.SetDrawColor(Lerp(self.StateLerp, 180, 80), Lerp(self.StateLerp, 30, 140), Lerp(self.StateLerp, 30, 50))
		surface.DrawRect(x + Lerp(self.StateLerp, S(2), box_w - knob - S(2)), y + S(2), knob, knob)
	end
end

function PANEL:PaintContent(w, h, color)
	draw.SimpleText(self.Title, "ZB_Admin", self.Centered and w / 2 or S(8), h / 2, color, self.Centered and TEXT_ALIGN_CENTER or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function PANEL:DoClick()
	if(self.CanUse and !self.CanUse())then return end

	click_sound()
	self:OnUse()
end

vgui.Register("ZB_AdminRow", PANEL, "DButton")
--//

--\\Slider
-- only sends it when you let go of the mouse
local PANEL = {}

PANEL.Min, PANEL.Max = 0, 100

function PANEL:Init()
	self:SetCursor("hand")
end

function PANEL:Paint(w, h)
	local works = !self.CanUse or self.CanUse()

	PaintRow(w, h, self.Dragging and 1 or 0)

	-- the server needs a moment after you let go
	local value = (self.Dragging or (self.HoldTime or 0) > RealTime()) and self.Value or self.GetValue()
	local x, bar = self:GetBar()

	if(self.Text and self.Text())then
		draw.SimpleText(self.Text(), "ZB_Admin", S(8), h / 2, clr_off, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		return
	end

	local text = self.Karma and math.Round(value) or value <= 0 and "Off" or value < 1 and "<1%" or math.Round(value) .. "%"
	local color = !works and clr_off or value > (self.RedUnder or 0) and clr_green or clr_red
	local fill = bar * math.Clamp((value - self.Min) / (self.Max - self.Min), 0, 1)

	draw.SimpleText(self.Title, "ZB_Admin", S(8), h / 2, works and clr_text or clr_off, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(text, "ZB_Admin", w - S(8), h / 2, works and clr_text or clr_off, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	surface.SetDrawColor(clr_box)
	surface.DrawRect(x, h / 2 - S(2), bar, S(4))
	surface.SetDrawColor(color)
	surface.DrawRect(x, h / 2 - S(2), fill, S(4))
	surface.DrawRect(x + fill - S(4), h / 2 - S(6), S(8), S(12))
end

function PANEL:GetBar()
	local x = self.Title == "" and S(12) or self.Karma and S(62) or S(126)

	return x, self:GetWide() - x - S(50)
end

function PANEL:OnCursorMoved(mouse_x)
	if(!self.Dragging)then return end

	local x, bar = self:GetBar()
	self.Value = math.Clamp(math.Round(self.Min + (mouse_x - x) / bar * (self.Max - self.Min)), self.Min, self.Max)
end

function PANEL:OnMousePressed(key)
	if(key != MOUSE_LEFT or self.Text and self.Text() or self.CanUse and !self.CanUse())then return end

	self.Dragging = true
	self:MouseCapture(true)
	self:OnCursorMoved(self:CursorPos())
end

function PANEL:OnMouseReleased(key)
	if(key != MOUSE_LEFT or !self.Dragging)then return end

	self.Dragging = false
	self.HoldTime = RealTime() + 0.4
	self:MouseCapture(false)
	click_sound()
	self:OnUse(self.Value)
end

vgui.Register("ZB_AdminSlider", PANEL, "Panel")
--//

local function MakeTitle(parent, get_title, x, y, w)
	local title = vgui.Create("Panel", parent)
	title:SetPos(x, y)
	title:SetSize(w, S(ROW_NUM))
	title:SetMouseInputEnabled(false)
	title.Paint = function(_, tw, th)
		surface.SetDrawColor(clr_title)
		surface.DrawRect(0, 0, tw, th)
		surface.SetDrawColor(clr_title_line)
		surface.DrawRect(0, th - S(3), tw, S(3))

		draw.SimpleText(get_title(), "ZB_Admin", tw / 2, th / 2 - S(1), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function MakeScroll(parent, x, y, w, h)
	local scroll = vgui.Create("DScrollPanel", parent)
	scroll:SetPos(x, y)
	scroll:SetSize(w, h)
	scroll:GetVBar():SetWide(S(6))
	scroll:GetVBar():SetHideButtons(true)
	scroll:GetVBar().Paint = function() end
	scroll:GetVBar().btnGrip.Paint = function(_, bw, bh)
		surface.SetDrawColor(clr_title)
		surface.DrawRect(S(2), 0, bw - S(2), bh)
	end

	return scroll
end

local function MakeClose(parent)
	local close = vgui.Create("ZB_AdminRow", parent)
	close:SetPos(parent:GetWide() - S(36), S(8))
	close:SetSize(S(24), S(24))
	close.Title = "X"
	close.Centered = true
	close.OnUse = function() parent:Remove() end
end

--\\Modes
-- everything for one mode is on one line, the queue is on the right
local PANEL = {}
local MODE_LINES = 15
local columns = {{"Mode", 176}, {"Next", 56}, {"Always", 62}, {"Queue", 56}, {"Chance", 206}}

local function get_always()
	return zb.AlwaysMode and zb.AlwaysMode != "" and zb.AlwaysMode != "random" and zb.AlwaysMode or nil
end

function PANEL:Paint(w, h)
	zb.PaintGrid(self, w, h)

	surface.SetDrawColor(clr_line)
	surface.DrawOutlinedRect(0, 0, w, h, 1)

	draw.SimpleText("Modes", "ZB_AdminTitle", S(12), S(20), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("Now: " .. get_mode_name(zb.CROUND), "ZB_Admin", w - S(48), S(20), clr_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

function PANEL:Build()
	local gap, line = S(GAP_NUM), S(ROW_NUM + GAP_NUM)
	local x, top = S(12), S(40)

	for _, column in ipairs(columns) do
		MakeTitle(self, function() return column[1] end, x, top, S(column[2]))
		x = x + S(column[2]) + gap
	end

	-- some space for the scrollbar
	self.Modes = MakeScroll(self, S(12), top + line, x - S(12) + S(5), line * MODE_LINES - gap)

	local queue_x, queue_w = x + S(12), S(214)
	MakeTitle(self, function() return get_always() and "Queue (Always is on)" or "Queue" end, queue_x, top, queue_w)
	self.Queue = MakeScroll(self, queue_x, top + line, queue_w, line * (MODE_LINES - 1) - gap)

	local new = vgui.Create("ZB_AdminRow", self)
	new:SetPos(queue_x, top + line * MODE_LINES)
	new:SetSize(queue_w, S(ROW_NUM))
	new.Title = "New random queue"
	new.Centered = true
	new.CanUse = function() return !get_always() end
	new.OnUse = function() send_action("queuenew") end

	self:SetSize(queue_x + queue_w + S(12), top + line * (MODE_LINES + 1) + S(9))
	MakeClose(self)

	net.Start("ZB_RequestRoundList")
	net.SendToServer()
end

function PANEL:GetPercent(key)
	local info, total = self.Info[key], 0

	for _, other in pairs(self.Info) do
		if(other.onmap)then total = total + math.max(other.chance, 0) end
	end

	return total > 0 and info.chance / total * 100 or 0
end

function PANEL:FillModes()
	self.Modes:Clear()

	local modes = table.Copy(zb.availableModes)
	table.sort(modes, function(a, b)
		if(a.onmap != b.onmap)then return a.onmap end

		return string.lower(get_mode_name(a.key)) < string.lower(get_mode_name(b.key))
	end)

	for i, mode in ipairs(modes) do
		local key = mode.key
		local x, y = 0, (i - 1) * S(ROW_NUM + GAP_NUM)

		local function add(class, column, title)
			local row = vgui.Create(class, self.Modes)
			row:SetPos(x, y)
			row:SetSize(S(columns[column][2]), S(ROW_NUM))
			row.Title = title
			row.Centered = column > 1
			x = x + S(columns[column][2] + GAP_NUM)

			return row
		end

		local name = add("ZB_AdminRow", 1, get_mode_name(key))
		name:SetMouseInputEnabled(false)
		name.Color = !mode.onmap and clr_off or nil

		add("ZB_AdminRow", 2, "Play").OnUse = function() send_action("setmode", nil, false, key) end

		local always = add("ZB_AdminRow", 3, "")
		always.GetState = function() return get_always() == key end
		always.OnUse = function()
			local mode = get_always() == key and "random" or key
			zb.AlwaysMode = mode
			send_action("alwaysmode", nil, false, mode)
		end

		local queue = add("ZB_AdminRow", 4, "+")
		queue.CanUse = function() return !get_always() end
		queue.OnUse = function() send_action("queueadd", nil, false, key) end

		local chance = add("ZB_AdminSlider", 5, "")
		chance.GetValue = function() return self:GetPercent(key) end
		chance.Text = function() return !self.Info[key].onmap and "Not on this map" end
		chance.OnUse = function(_, value) send_action("modechance", nil, false, key .. " " .. value) end
	end
end

function PANEL:FillQueue()
	local scroll = self.Queue:GetVBar():GetScroll()
	self.Queue:Clear()

	for i, key in ipairs(zb.RoundList) do
		local row = vgui.Create("ZB_AdminRow", self.Queue)
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, S(GAP_NUM))
		row:SetTall(S(ROW_NUM))
		row:SetMouseInputEnabled(true)
		row:SetCursor("arrow")
		row.DoClick = function() end
		row.IsSelected = function() return i == 1 end
		row.PaintContent = function(_, w, h)
			local off = get_always() and i > 1

			draw.SimpleText(i, "ZB_AdminSmall", S(14), h / 2, off and clr_off or clr_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(get_mode_name(key), "ZB_Admin", S(26), h / 2, off and clr_off or clr_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		if(get_always())then continue end

		local function add(title, id, dir)
			local button = vgui.Create("ZB_AdminRow", row)
			button:Dock(RIGHT)
			button:SetWide(S(19))
			button.Title = title
			button.Centered = true
			button.Paint = function(this, w, h)
				this:PaintContent(w, h, this:IsHovered() and color_white or clr_dim)
			end
			button.OnUse = function() send_action(id, nil, false, i .. " " .. key .. (dir and " " .. dir or "")) end
		end

		add("X", "queueremove")
		if(i < #zb.RoundList)then add("▼", "queuemove", 1) end
		if(i > 1)then add("▲", "queuemove", -1) end
	end

	-- or it jumps to the top when you change something
	self.Queue:InvalidateLayout(true)
	self.Queue:GetVBar():SetScroll(scroll)
end

function PANEL:Think()
	if(!IsValid(menu))then self:Remove() return end

	if(self.LastModes != zb.availableModes)then
		self.LastModes = zb.availableModes
		self.Info = {}

		local id = ""

		for _, mode in ipairs(zb.availableModes) do
			self.Info[mode.key] = mode
			id = id .. mode.key .. tostring(mode.onmap)
		end

		-- not while you hold a slider
		if(self.ModesID != id)then
			self.ModesID = id
			self:FillModes()
		end
	end

	local id = table.concat(zb.RoundList, ",") .. (get_always() or "")

	if(self.QueueID != id)then
		self.QueueID = id
		self:FillQueue()
	end
end

vgui.Register("ZB_AdminModes", PANEL, "EditablePanel")

local modes_menu

local function open_modes()
	if(IsValid(modes_menu))then modes_menu:Remove() end

	modes_menu = vgui.Create("ZB_AdminModes")
	modes_menu:MakePopup()
	modes_menu:SetKeyboardInputEnabled(false)
	modes_menu:Build()
	modes_menu:Center()
	modes_menu:SetAlpha(0)
	modes_menu:AlphaTo(255, 0.15)
end
--//

--\\Karma settings
local PANEL = {}
local MAX_LIMITS = 10

local karma_menu

-- kind is normal, group or player, 0 removes it
local function send_max(kind, max, name)
	send_action("karmamax", nil, false, kind .. " " .. max .. (name and " " .. name or ""))
end

local names = {}

-- they dont have to be on the server
local function get_steam_name(id)
	local ply = player.GetBySteamID64(id)
	if(IsValid(ply))then return ply:Nick() end

	if(!names[id])then
		names[id] = id
		steamworks.RequestPlayerInfo(id, function(name)
			if(name and name != "")then names[id] = name end
		end)
	end

	return names[id]
end

local function get_limits()
	local limits = {{Kind = "normal", Max = zb.MaxKarma}}

	for name, max in SortedPairs(zb.GroupMaxKarma) do limits[#limits + 1] = {Kind = "group", Name = name, Max = max} end
	for id, max in SortedPairs(zb.PlayerMaxKarma) do limits[#limits + 1] = {Kind = "player", Name = id, Max = max} end

	return limits
end

local function open_add_limit()
	local items, groups = {}, {superadmin = true, admin = true, user = true}

	for name in pairs(CAMI and CAMI.GetUsergroups() or {}) do groups[name] = true end

	for _, ply in ipairs(player.GetHumans()) do
		groups[ply:GetUserGroup()] = true

		if(!zb.PlayerMaxKarma[ply:SteamID64()])then
			items[#items + 1] = {Name = ply:Nick(), Value = "player " .. ply:SteamID64()}
		end
	end

	for name in SortedPairs(groups) do
		if(!zb.GroupMaxKarma[name])then items[#items + 1] = {Name = name .. " (group)", Value = "group " .. name} end
	end

	open_picker("Add a group or player", items, function(value)
		local kind, name = string.match(value, "^(%a+) (.+)$")

		send_max(kind, zb.MaxKarma, name)
		picker:Remove()
	end, function(typed)
		if(typed == "" or groups[typed])then return end
		if(string.match(typed, "^7656%d+$") and #typed == 17)then return {Name = "Add this SteamID", Value = "player " .. typed} end

		return {Name = "Add group " .. typed, Value = "group " .. typed}
	end)
end

function PANEL:Paint(w, h)
	zb.PaintGrid(self, w, h)

	surface.SetDrawColor(clr_line)
	surface.DrawOutlinedRect(0, 0, w, h, 1)

	draw.SimpleText("Karma settings", "ZB_AdminTitle", S(12), S(20), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function PANEL:Build()
	local x, y, w, line = S(12), S(40), self:GetWide() - S(24), S(ROW_NUM + GAP_NUM)

	local function add_switch(title, id)
		local row = vgui.Create("ZB_AdminRow", self)
		row:SetPos(x, y)
		row:SetSize(w, S(ROW_NUM))
		row.Title = title
		row.GetState = function() return state[id] end
		row.OnUse = function() send_action(id) end
		y = y + line
	end

	add_switch("Karma on", "karmaon")
	add_switch("Tell everyone in chat", "karmatell")

	MakeTitle(self, function() return "Max karma" end, x, y, w)

	self.List = MakeScroll(self, x, y + line, w, line)

	self.Add = vgui.Create("ZB_AdminRow", self)
	self.Add:SetSize(w, S(ROW_NUM))
	self.Add.Title = "+ Add a group or player"
	self.Add.Centered = true
	self.Add.OnUse = open_add_limit

	MakeClose(self)
	self:Fill()
	self:Center()
end

function PANEL:Fill()
	local limits = get_limits()
	local line = S(ROW_NUM + GAP_NUM)
	local tall = math.min(#limits, MAX_LIMITS) * line

	self.List:Clear()
	self.List:SetTall(tall)
	self.Add:SetPos(S(12), self.List:GetY() + tall)
	self:SetTall(self.Add:GetY() + line + S(9))

	for _, limit in ipairs(limits) do
		local kind, name = limit.Kind, limit.Name

		local row = vgui.Create("ZB_AdminRow", self.List)
		row:Dock(TOP)
		row:DockMargin(0, 0, #limits > MAX_LIMITS and S(3) or 0, S(GAP_NUM))
		row:SetTall(S(ROW_NUM))
		row:SetCursor("arrow")
		row.DoClick = function() end
		row.PaintContent = function(_, rw, rh)
			local text = kind == "normal" and "Normal" or kind == "group" and name .. " (group)" or get_steam_name(name)

			draw.SimpleText(text, "ZB_Admin", S(8), rh / 2, clr_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local remove = vgui.Create("ZB_AdminRow", row)
		remove:Dock(RIGHT)
		remove:SetWide(S(22))
		remove.Title = kind == "normal" and "" or "X"
		remove.Centered = true
		remove:SetMouseInputEnabled(kind != "normal")
		remove.Paint = function(this, bw, bh) this:PaintContent(bw, bh, this:IsHovered() and color_white or clr_dim) end
		remove.OnUse = function() send_max(kind, 0, name) end

		local entry = vgui.Create("DTextEntry", row)
		entry:Dock(RIGHT)
		entry:DockMargin(0, S(3), 0, S(4))
		entry:SetWide(S(48))
		entry:SetFont("ZB_Admin")
		entry:SetNumeric(true)
		entry.Paint = function(this, ew, eh)
			surface.SetDrawColor(clr_box)
			surface.DrawRect(0, 0, ew, eh)
			surface.SetDrawColor(this:HasFocus() and clr_dim or clr_line)
			surface.DrawOutlinedRect(0, 0, ew, eh, 1)
			this:DrawTextEntryText(color_white, clr_line, color_white)
		end

		local function get_max()
			return kind == "normal" and zb.MaxKarma or (kind == "group" and zb.GroupMaxKarma or zb.PlayerMaxKarma)[name]
		end

		-- saves when you press enter or click somewhere else
		entry.Save = function(this)
			local max = math.floor(tonumber(this:GetText()) or 0)

			if(max > 0 and max != get_max())then send_max(kind, max, name) end
			this.Shown = nil
			this.Wait = RealTime() + 0.4
		end
		entry.OnEnter = function(this) this:KillFocus() end
		entry.OnLoseFocus = entry.Save
		entry.Think = function(this)
			local max = get_max()

			if(max and this.Shown != max and !this:HasFocus() and (this.Wait or 0) < RealTime())then
				this.Shown = max
				this:SetText(math.Round(max))
			end
		end
	end
end

function PANEL:Think()
	if(!IsValid(menu))then self:Remove() return end

	local id = ""

	for _, limit in ipairs(get_limits()) do id = id .. limit.Kind .. (limit.Name or "") .. "," end

	if(self.ID != id)then
		self.ID = id
		self:Fill()
	end
end

vgui.Register("ZB_AdminKarma", PANEL, "EditablePanel")

local function open_karma()
	if(IsValid(karma_menu))then karma_menu:Remove() end

	karma_menu = vgui.Create("ZB_AdminKarma")
	karma_menu:SetWide(S(310))
	karma_menu:MakePopup()
	karma_menu:Build()
	karma_menu:SetAlpha(0)
	karma_menu:AlphaTo(255, 0.15)

	net.Start("hg_admin_karma_settings")
		net.WriteString("request")
	net.SendToServer()
end
--//

--\\Admin panel
local PANEL = {}

function PANEL:Init()
	self.Target = LocalPlayer()
	self.Everyone = false
	self.NextState = 0
end

function PANEL:Paint(w, h)
	zb.PaintGrid(self, w, h)

	surface.SetDrawColor(clr_line)
	surface.DrawOutlinedRect(0, 0, w, h, 1)

	local time_left = math.max((zb.ROUND_START or 0) + (zb.ROUND_TIME or 0) - CurTime(), 0)
	local time = state.roundstop and "Never ends" or string.FormattedTime(time_left, "%02i:%02i")

	draw.SimpleText("Admin Panel", "ZB_AdminTitle", S(12), S(20), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(get_mode_name(zb.CROUND) .. "   " .. time .. "   Next: " .. get_mode_name(zb.RoundList and zb.RoundList[1]), "ZB_Admin", w - S(48), S(20), clr_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

function PANEL:Think()
	if(!LocalPlayer():IsAdmin())then self:Remove() return end

	-- god mode and such can be changed from the chat too, so ask for it all the time
	if(self.NextState < CurTime())then
		self.NextState = CurTime() + 0.5
		net.Start("zb_admin_state")
		net.SendToServer()
	end

	if(!self.Everyone and !IsValid(self.Target))then
		self.Target = LocalPlayer()
	end
end

-- everything you add after this goes under this title, get_title is a function because the player name changes
function PANEL:AddSection(get_title, x, y, w, columns)
	MakeTitle(self, get_title, x, y, w)

	self.Section = {X = x, Y = y + S(ROW_NUM + GAP_NUM), W = w, Columns = columns, Count = 0}
end

-- wide takes the whole line
function PANEL:AddRow(class, title, wide)
	local section = self.Section
	local columns, gap = section.Columns, S(GAP_NUM)

	if(wide)then section.Count = math.ceil(section.Count / columns) * columns end

	local col, line = section.Count % columns, math.floor(section.Count / columns)
	local row_w = wide and section.W or (section.W - gap * (columns - 1)) / columns

	local row = vgui.Create(class, self)
	row:SetPos(section.X + col * (row_w + gap), section.Y + line * S(ROW_NUM + GAP_NUM))
	row:SetSize(row_w, S(ROW_NUM))
	row.Title = title

	section.Count = section.Count + (wide and columns or 1)

	return row
end

-- get_state makes it a switch
function PANEL:AddButton(name, on_click, get_state)
	local row = self:AddRow("ZB_AdminRow", name)
	row.OnUse = on_click
	row.GetState = get_state

	return row
end

function PANEL:GetSectionEnd()
	local section = self.Section

	return section.Y + math.ceil(section.Count / section.Columns) * S(ROW_NUM + GAP_NUM) + S(6)
end

function PANEL:RunAction(action)
	local is_player = action.Tab == "Players"
	local target, everyone = is_player and self.Target or nil, is_player and self.Everyone
	local title = action.Name .. (everyone and ": everyone" or is_player and ": " .. target:Nick() or "")

	local function run(arg)
		send_action(action.ID, target, everyone, arg)
	end

	if(action.ID == "give")then
		open_picker(title, get_give_items(), run, nil, give_sections)
	elseif(action.ID == "class")then
		local items = {}

		for name in SortedPairs(player.classList) do
			items[#items + 1] = {Name = name, Value = name}
		end

		open_picker(title, items, run)
	elseif(action.ID == "changemap")then
		net.Start("zb_admin_maps")
		net.SendToServer()
	elseif(action.Ask)then
		Derma_StringRequest(title, action.Ask, "", run)
	elseif(action.Confirm)then
		Derma_Query(title .. "?", "Are you sure?", "Yes", function() run() end, "No")
	else
		run()
	end
end

-- the reset button is next to it
function PANEL:AddKarma(action)
	local reset_w = S(56)

	local function can_use()
		return self.Everyone or IsValid(self.Target) and zb.CanAdminTarget(LocalPlayer(), self.Target)
	end

	local slider = self:AddRow("ZB_AdminSlider", action.Name, true)
	slider:SetWide(slider:GetWide() - reset_w - S(GAP_NUM))
	slider.Karma = true
	slider.RedUnder = 35 -- you get sick under this
	slider.Min = -60
	slider.CanUse = can_use
	slider.GetValue = function()
		local target = self.Target
		slider.Max = self.Everyone and zb.MaxKarma or IsValid(target) and karmaGetMaxForPlayer(target) or 150

		if(!self.Everyone)then return IsValid(target) and target:GetNetVar("Karma", 100) or 0 end

		-- shows the average
		local all = 0
		for _, ply in player.Iterator() do all = all + ply:GetNetVar("Karma", 100) end

		return all / player.GetCount()
	end
	slider.OnUse = function(_, value) send_action(action.ID, self.Target, self.Everyone, tostring(value)) end
	-- so the old number doesnt show on the next player
	slider.Think = function()
		local target = self.Everyone and 0 or self.Target

		if(slider.LastTarget != target)then slider.LastTarget, slider.HoldTime = target, 0 end
	end

	local reset = vgui.Create("ZB_AdminRow", self)
	reset:SetPos(slider:GetX() + slider:GetWide() + S(GAP_NUM), slider:GetY())
	reset:SetSize(reset_w, S(ROW_NUM))
	reset.Title = "Reset"
	reset.Centered = true
	reset.CanUse = can_use
	reset.OnUse = function() send_action(action.ID, self.Target, self.Everyone, "reset") end
end

function PANEL:AddActions(tab)
	for _, action in ipairs(zb.AdminActions) do
		if(action.Tab != tab or !zb.CanUseAdminAction(LocalPlayer(), action))then continue end

		if(action.Karma)then
			self:AddKarma(action)

			continue
		end

		if(action.Percent)then
			local slider = self:AddRow("ZB_AdminSlider", action.Name, true)
			slider.GetValue = function() return state[action.ID] or 0 end
			slider.OnUse = function(_, value)
				state[action.ID] = value
				send_action(action.ID, nil, false, tostring(value))
			end

			continue
		end

		local row = self:AddButton(action.Name, function() self:RunAction(action) end, action.State and function() return state[action.ID] end)

		if(action.Red)then row.Color = clr_warn end

		if(tab == "Players")then
			row.CanUse = function()
				if(self.Everyone)then return action.Everyone end

				return IsValid(self.Target) and zb.CanAdminTarget(LocalPlayer(), self.Target)
			end
		end
	end
end

function PANEL:AddPlayerList(x, y, w, h)
	self:AddSection(function() return "Players" end, x, y, w, 1)

	local list = MakeScroll(self, x, self.Section.Y, w, h - (self.Section.Y - y))

	local function add_row(ply)
		local row = vgui.Create("ZB_AdminRow", list)
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, S(GAP_NUM))
		row:SetTall(S(ROW_NUM))
		row.IsSelected = function() return ply and !self.Everyone and self.Target == ply or !ply and self.Everyone end
		row.PaintContent = function(_, rw, rh)
			if(!ply)then
				draw.SimpleText("Everyone", "ZB_Admin", S(8), rh / 2, clr_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(player.GetCount(), "ZB_AdminSmall", rw - S(6), rh / 2, clr_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			elseif(IsValid(ply))then
				local alive = ply:Alive() and ply:Team() != TEAM_SPECTATOR

				draw.SimpleText(math.Round(ply:GetNetVar("Karma", 100)), "ZB_AdminSmall", rw - S(6), rh / 2, clr_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

				-- cuts the name before the karma so they dont overlap
				local sx, sy = row:LocalToScreen(S(28), 0)
				local _, list_y = list:LocalToScreen(0, 0)
				render.SetScissorRect(sx, math.max(sy, list_y), sx + rw - S(56), math.min(sy + rh, list_y + list:GetTall()), true)
				draw.SimpleText(ply:Nick(), "ZB_Admin", S(28), rh / 2, alive and clr_text or clr_warn, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				render.SetScissorRect(0, 0, 0, 0, false)
			end
		end
		row.OnUse = function()
			self.Everyone = !ply
			self.Target = ply or LocalPlayer()
		end

		if(ply)then
			local avatar = vgui.Create("AvatarImage", row)
			avatar:SetPos(S(3), S(3))
			avatar:SetSize(S(ROW_NUM - 6), S(ROW_NUM - 6))
			avatar:SetPlayer(ply, 64)
			avatar:SetMouseInputEnabled(false)
		end
	end

	-- makes the list again when somebody joins or leaves
	list.Think = function()
		local id = ""

		for _, ply in player.Iterator() do id = id .. ply:UserID() .. "," end

		if(list.ID == id)then return end
		list.ID = id
		list:Clear()

		add_row()

		local players = player.GetAll()
		table.sort(players, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)

		for _, ply in ipairs(players) do add_row(ply) end
	end
end

function PANEL:Build()
	local top = S(40)
	local list_x, list_w = S(12), S(130)
	local mid_x, mid_w = list_x + list_w + S(10), S(378)
	local right_x, right_w = mid_x + mid_w + S(10), S(284)

	self:AddSection(function() return self.Everyone and "Everyone" or IsValid(self.Target) and self.Target:Nick() or "" end, mid_x, top, mid_w, 3)
	self:AddActions("Players")

	self:AddSection(function() return "Me" end, mid_x, self:GetSectionEnd(), mid_w, 3)
	self:AddActions("Me")

	if(LocalPlayer():IsSuperAdmin())then
		self:AddButton("ESP", function()
			RunConsoleCommand("zb_allesp", get_esp().AllESP and "0" or "1")
		end, function() return get_esp().AllESP end)
	else
		-- normal admins have to be a spectator for it, so they cant play with it
		self:AddButton("Spectate ESP", function()
			local on = get_esp().InAdminMode
			RunConsoleCommand("zb_adminmode")

			if(!on)then
				timer.Simple(0.3, function() RunConsoleCommand("zb_admesp") end)
			end
		end, function() return get_esp().InAdminMode end)
	end

	-- the names of living people when they talk, normally you only see it from dead ones
	local show_voice = GetConVar("zb_admin_show_voicechat")
	if(show_voice)then
		self:AddButton("Voice names", function()
			show_voice:SetBool(!show_voice:GetBool())
		end, function() return show_voice:GetBool() end)
	end

	local bottom = self:GetSectionEnd()

	self:AddSection(function() return "Round" end, right_x, top, right_w, 2)
	self:AddActions("Round")
	self:AddButton("Modes", open_modes)

	self:AddSection(function() return "Server" end, right_x, self:GetSectionEnd(), right_w, 2)
	self:AddActions("Server")
	self:AddButton("Karma settings", open_karma)

	bottom = math.max(bottom, self:GetSectionEnd())

	self:AddPlayerList(list_x, top, list_w, bottom - top - S(6))
	self:SetSize(right_x + right_w + S(12), bottom + S(6))

	MakeClose(self)

	-- for the next mode in the corner
	net.Start("ZB_RequestRoundList")
	net.SendToServer()
end

vgui.Register("ZB_AdminPanel", PANEL, "EditablePanel")

function zb.OpenAdminPanel()
	if(IsValid(menu))then
		menu:Remove()

		return
	end

	local font = GetConVar("hg_font"):GetString()
	if(font == "")then font = "Bahnschrift" end

	surface.CreateFont("ZB_AdminTitle", {font = font, size = S(24), weight = 200, extended = true})
	surface.CreateFont("ZB_Admin", {font = font, size = S(15), weight = 200, extended = true})
	surface.CreateFont("ZB_AdminSmall", {font = font, size = S(13), weight = 200, extended = true})

	menu = vgui.Create("ZB_AdminPanel")
	menu:MakePopup()
	menu:SetKeyboardInputEnabled(false) -- so F6 closes it and the chat works
	menu:Build()
	menu:Center()
	menu:SetAlpha(0)
	menu:AlphaTo(255, 0.15)

	return menu
end

hook.Add("PlayerButtonDown", "OpenAdminMenuF6", function(ply, key)
	if(key == KEY_F6 and IsFirstTimePredicted() and LocalPlayer():IsAdmin())then
		zb.OpenAdminPanel()
	end
end)
--//
