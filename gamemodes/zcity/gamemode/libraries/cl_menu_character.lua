-- your character and the info card in the esc menu, the menu itself is in initpost/menu-n-derma/derma/cl_menu_panel.lua
local clr_main = Color(0, 100, 255)
local clr_panel = Color(20, 20, 28, 200)
local clr_bar = Color(15, 15, 22, 235)
local clr_line = Color(80, 80, 100)
local clr_dim = Color(165, 165, 175)
local clr_warn = Color(230, 70, 70)

local function S(num)
	return math.Round(num * math.min(ScrH() / 900, ScrW() / 1300))
end

local function get_achievements()
	local created = hg.achievements.achievements_data.created_achevements
	local mine = hg.achievements.GetLocalAchievements() or {}
	local done = 0

	for key, ach in pairs(created) do
		if(mine[key] and (mine[key].value or 0) >= ach.needed_value)then done = done + 1 end
	end

	return done, table.Count(created)
end

-- the menu shows how you looked before you got turned into a furry
local furry_model = "models/eradium/protogen_player.mdl"
local normal_look, normal_color

local function get_look()
	local ply = LocalPlayer()
	local look, color = zb.GetPlayerLook(ply), ply:GetPlayerColor()
	local furry = ply.PlayerClassName == "furry" or string.lower(look.model or "") == furry_model

	-- the visor can stay on a bit longer than the class
	for _, armor in ipairs(look.armor) do
		if(armor[2] == "protovisor")then furry = true end
	end

	if(!furry)then
		normal_look, normal_color = look, color
	end

	return normal_look or look, normal_color or color
end

-- also when the menu is closed, or it doesnt know how you looked before
timer.Create("ZB_MenuCharacterLook", 1, 0, function()
	if(IsValid(LocalPlayer()))then get_look() end
end)

local PANEL = {}

function PANEL:Init()
	local w, h = S(560), S(720)

	surface.CreateFont("ZB_CardBig", {font = GetConVar("hg_font"):GetString() != "" and GetConVar("hg_font"):GetString() or "Bahnschrift", size = S(28), weight = 200, extended = true})

	self:SetSize(w, h)
	self:SetPos(ScrW() - w - S(60), (ScrH() - h) / 2)
	self:SetMouseInputEnabled(false)
	self.HideLerp = 0
	self.NextLook = 0

	-- long names dont fit in the card
	local name = LocalPlayer():Nick()
	self.Name = utf8.len(name) and utf8.len(name) > 18 and utf8.sub(name, 1, 17) .. "..." or name

	hg.achievements.LoadAchievements()
	zb.Experience.OpenMenu(LocalPlayer())

	-- the server saves these, they come a bit later in ply.SvDB
	for _, stat in ipairs({"Kills", "Deaths", "Suicides"}) do LocalPlayer():GetStatVal(stat) end
end

function PANEL:IsHidden()
	return false
end

function PANEL:UpdateLook()
	local look, color = get_look()
	local id = util.TableToJSON(look)

	if(self.LookID == id)then return end
	self.LookID = id

	if(IsValid(self.Portrait))then self.Portrait:Remove() end

	self.Portrait = vgui.Create("ZB_EndPortrait", self)
	self.Portrait:SetSize(S(330), self:GetTall())
	self.Portrait:SetPlayer({look = look, color = {color.x, color.y, color.z}, alive = true}, 84)
end

function PANEL:Think()
	-- goes away when you open something, so its not behind it
	self.HideLerp = LerpFT(0.25, self.HideLerp, self:IsHidden() and 1 or 0)
	self:SetAlpha(255 * (1 - self.HideLerp))

	if(IsValid(self.Portrait))then
		self.Portrait:SetVisible(self.HideLerp < 0.95)
	end

	if(self.NextLook < RealTime())then
		self.NextLook = RealTime() + 0.5
		self:UpdateLook()
	end
end

function PANEL:Paint(w, h)
	local ply = LocalPlayer()
	local box_w, box_h = S(240), S(300)
	local x, y = w - box_w, (h - box_h) / 2
	local pad = S(16)

	surface.SetDrawColor(clr_panel)
	surface.DrawRect(x, y, box_w, box_h)
	surface.SetDrawColor(clr_line)
	surface.DrawOutlinedRect(x, y, box_w, box_h, 1)
	surface.SetDrawColor(clr_main)
	surface.DrawRect(x, y, S(3), box_h)

	draw.SimpleText(self.Name, "ZCity_Tiny", x + pad, y + S(28), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local level, progress, next_exp, icon = zb.Experience.GetLevel(ply.exp or 0)

	if(!icon:IsError())then
		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(icon)
		surface.DrawTexturedRect(x + box_w - S(72), y + S(48), S(60), S(60))
	end

	draw.SimpleText(ply.exp and "Level " .. level or "No level", "ZCity_Tiny", x + pad, y + S(66), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText((ply.exp or 0) .. " / " .. next_exp .. " exp", "ZCity_SuperTiny", x + pad, y + S(90), clr_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	surface.SetDrawColor(clr_bar)
	surface.DrawRect(x + pad, y + S(112), box_w - pad * 2, S(6))
	surface.SetDrawColor(clr_main)
	surface.DrawRect(x + pad, y + S(112), (box_w - pad * 2) * progress, S(6))

	local stats = ply.SvDB or {}
	local gap = S(4)
	local stat_w, stat_h = (box_w - pad * 2 - gap) / 2, S(58)

	for i, stat in ipairs({"Kills", "Deaths"}) do
		local stat_x, stat_y = x + pad + (i - 1) * (stat_w + gap), y + S(132)

		surface.SetDrawColor(clr_bar)
		surface.DrawRect(stat_x, stat_y, stat_w, stat_h)

		draw.SimpleText(stats[stat] or "-", "ZB_CardBig", stat_x + stat_w / 2, stat_y + S(20), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(stat, "ZCity_SuperTiny", stat_x + stat_w / 2, stat_y + S(43), clr_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local karma = math.Round(ply:GetNetVar("Karma", 100))
	local done, total = get_achievements()
	local rows = {
		{"Suicides", stats.Suicides or "-", color_white},
		{"Karma", karma, karma < 50 and clr_warn or color_white},
		{"Achievements", done .. " / " .. total, color_white},
	}

	for i, row in ipairs(rows) do
		local row_y = y + S(182) + i * S(32)

		draw.SimpleText(row[1], "ZCity_SuperTiny", x + pad, row_y, clr_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(row[2], "ZCity_SuperTiny", x + box_w - pad, row_y, row[3], TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("ZB_MenuCharacter", PANEL, "EditablePanel")
