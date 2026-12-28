-- the card with your role when the round starts, every mode uses it
local clr_mode = Color(0, 162, 255)
local clr_panel = Color(20, 20, 28, 240)
local clr_dim = Color(165, 165, 175)
local clr_partner = Color(107, 184, 238)
local card

local function S(num)
	return math.Round(num * math.min(ScrH() / 900, ScrW() / 900))
end

local function wrap_text(text, font, max_w)
	surface.SetFont(font)

	local lines, line = {}, ""

	for _, word in ipairs(string.Explode(" ", text)) do
		local new = line == "" and word or line .. " " .. word

		if(line != "" and surface.GetTextSize(new) > max_w)then
			lines[#lines + 1] = line
			line = word
		else
			line = new
		end
	end

	lines[#lines + 1] = line

	return lines
end

-- the other mode screens use these too, they are in cl_rolecard_modes.lua
-- roles are like "a Murderer", the "a" goes in the small text
function zb.SplitRole(role)
	local article, name = string.match(role, "^([Aa]n?) (.+)$")

	if(!article)then
		article, name = string.match(role, "^([Tt]he) (.+)$")
	end

	return name or role, article
end

local split_role = zb.SplitRole
local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)
	self:SetPaintedManually(true) -- so the timers and such are still on top of it
	self:SetAlpha(0)
	self.StartTime = RealTime()
	self.NextLook = 0

	-- the end screen of the last round would be on top of it
	if(IsValid(hmcdEndMenu))then hmcdEndMenu:Close() end
end

function PANEL:AddLine(text, font, color, gap)
	surface.SetFont(font)

	local _, h = surface.GetTextSize("A")

	self.TextH = self.TextH + (gap or 0)
	self.Lines[#self.Lines + 1] = {text = text, font = font, color = color, y = self.TextH}
	self.TextH = self.TextH + h
end

function PANEL:SetInfo(info)
	local id = {info.Mode, info.Role, info.Sub or "", info.Goal or "", info.Partners or ""}

	for _, extra in ipairs(info.Extra or {}) do
		id[#id + 1] = extra[1] .. extra[2]
	end

	id = table.concat(id, "|")

	if(self.ID == id)then return end
	self.ID = id
	self.Info = info
	self.Lines = {}
	self.TextH = 0

	for _, person in ipairs(self.People or {}) do
		if(IsValid(person.portrait))then person.portrait:Remove() end
	end

	self.People = {}
	self:Build(info)
	self.NextLook = 0
end

-- who is with you and who isnt
function PANEL:GetPlayers()
	local allies, enemies, me = {}, {}, LocalPlayer()

	for _, ply in player.Iterator() do
		if(ply == me or ply:Team() == TEAM_SPECTATOR or ply:Team() == TEAM_UNASSIGNED)then continue end

		if(ply:Team() == me:Team())then
			allies[#allies + 1] = ply
		else
			enemies[#enemies + 1] = ply
		end
	end

	return allies, enemies
end

-- view is how much of the body you see, dir is from which side he slides in
function PANEL:AddPerson(ply, x, y, w, h, view, color, dir)
	self.People[#self.People + 1] = {ply = ply, x = math.Round(x), y = math.Round(y), w = math.Round(w), h = math.Round(h), view = view, color = color, dir = dir or 0}
end

function PANEL:Build(info)
	self.CardW = S(620)
	self.PortraitW = S(220)

	local text_w = self.CardW - self.PortraitW - S(48)
	local name, article = split_role(info.Role)

	surface.SetFont("ZCity_Medium")
	local fits = surface.GetTextSize(name) <= text_w

	self:AddLine("You are" .. (article and " " .. string.lower(article) or ""), "ZCity_Tiny", clr_dim)

	for _, line in ipairs(fits and {name} or wrap_text(name, "ZCity_Small", text_w)) do
		self:AddLine(line, fits and "ZCity_Medium" or "ZCity_Small", info.Color)
	end

	if(info.Sub)then
		self:AddLine(info.Sub, "ZCity_Tiny", color_white)
	end

	if(info.Goal and info.Goal != "")then
		for i, line in ipairs(wrap_text(info.Goal, "ZCity_SuperTiny", text_w)) do
			self:AddLine(line, "ZCity_SuperTiny", color_white, i == 1 and S(12) or S(2))
		end
	end

	for _, extra in ipairs(info.Extra or {}) do
		self:AddLine(extra[1], "ZCity_VerySuperTiny", clr_dim, S(12))

		for _, line in ipairs(wrap_text(extra[2], "ZCity_Tiny", text_w)) do
			self:AddLine(line, "ZCity_Tiny", extra[3] or color_white)
		end
	end

	self.CardH = math.max(S(320), self.TextH + S(48))
	self.CardX = math.Round((ScrW() - self.CardW) / 2)
	self.CardY = math.Round((ScrH() - self.CardH) / 2)
	self:AddPerson(LocalPlayer(), self.CardX + 1, self.CardY + 1, self.PortraitW, self.CardH - 2, 60)
end

-- your clothes and armor come a bit after you spawn
function PANEL:UpdateLook()
	for i, person in ipairs(self.People) do
		local ply = person.ply
		if(!IsValid(ply))then continue end

		local look = zb.GetPlayerLook(ply)
		local id = util.TableToJSON(look)

		if(person.id == id)then continue end
		person.id = id

		if(IsValid(person.portrait))then person.portrait:Remove() end

		local color = ply:GetPlayerColor()

		person.portrait = vgui.Create("ZB_EndPortrait", self)
		person.portrait:SetPos(person.x, person.y)
		person.portrait:SetSize(person.w, person.h)
		person.portrait:SetZPos(i)
		person.portrait:SetPlayer({look = look, color = {color.x, color.y, color.z}, alive = true}, person.view)

		person.portrait:Follow(ply)

		if(person.gun)then person.portrait:SetLogo(person.gun) end

		if(person.color)then person.portrait:SetColor(person.color) end
	end
end

function PANEL:Think()
	-- the mode stopped drawing it
	if(RealTime() - self.LastDraw > 0.2)then self:Remove() return end

	if(self.NextLook < RealTime())then
		self.NextLook = RealTime() + 0.3

		-- someone joined or left the team
		local allies, enemies = self:GetPlayers()
		local count = #allies .. "|" .. #enemies

		if(self.PlayerCount and self.PlayerCount != count)then
			self.ID = nil
			self:SetInfo(self.Info)
		end

		self.PlayerCount = count
		self:UpdateLook()
	end

	self.Appear = math.ease.OutCubic(math.min((RealTime() - self.StartTime) / 0.5, 1))
	self:SetAlpha(255 * self.Appear * self.Fade)
	self:Slide(1 - self.Appear)

	for _, person in ipairs(self.People) do
		if(IsValid(person.portrait))then
			person.portrait:SetX(person.x + person.dir * ScrW() * 0.5 * (1 - self.Appear))
		end
	end
end

function PANEL:Slide(left)
	self:SetPos(0, S(40) * left)
end

function PANEL:Paint(w, h)
	if(!self.Info)then return end

	local x, y, card_w, card_h = self.CardX, self.CardY, self.CardW, self.CardH
	local color = self.Info.Color

	draw.SimpleText(self.Info.Mode, "ZCity_Small", w / 2, y - S(30), clr_mode, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	surface.SetDrawColor(clr_panel)
	surface.DrawRect(x, y, card_w, card_h)
	surface.SetDrawColor(color.r, color.g, color.b, 45)
	surface.DrawRect(x, y, self.PortraitW, card_h)
	surface.SetDrawColor(color.r, color.g, color.b, 255)
	surface.DrawOutlinedRect(x, y, card_w, card_h, 2)

	local text_x, text_y = x + self.PortraitW + S(24), y + (card_h - self.TextH) / 2

	for _, line in ipairs(self.Lines) do
		draw.SimpleText(line.text, line.font, text_x, text_y + line.y, line.color)
	end
end

function PANEL:PaintOver(w, h)
	if(!hg.PluvTown.Active)then return end

	surface.SetMaterial(hg.PluvTown.PluvMadness)
	surface.SetDrawColor(255, 255, 255, math.random(175, 255) / 2)
	surface.DrawTexturedRect(w * 0.25, h * 0.44 - ScreenScale(15), w / 2, ScreenScale(30))

	draw.SimpleText("SOMEWHERE IN PLUVTOWN", "ZB_ScrappersLarge", w / 2, h * 0.44 - ScreenScale(2), color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("ZB_RoleCard", PANEL, "EditablePanel")

--\\Half of the screen is you and the other half is the text, homicide uses it
local HALF = {}

function HALF:Build(info)
	local w, h = ScrW(), ScrH()
	local text_w = w * 0.46
	local name = string.upper((split_role(info.Role)))

	surface.SetFont("ZCity_Big")
	local fits = surface.GetTextSize(name) <= text_w

	self:AddLine(info.Mode, "ZCity_Small", clr_mode)

	for _, line in ipairs(fits and {name} or wrap_text(name, "ZCity_Medium", text_w)) do
		self:AddLine(line, fits and "ZCity_Big" or "ZCity_Medium", color_white)
	end

	if(info.Partners)then
		for _, line in ipairs(wrap_text("You're with " .. info.Partners, "ZCity_Small", text_w)) do
			self:AddLine(line, "ZCity_Small", clr_partner)
		end
	end

	if(info.Sub)then
		self:AddLine(info.Sub, "ZCity_Tiny", color_white, S(10))
	end

	if(info.Goal and info.Goal != "")then
		for i, line in ipairs(wrap_text(info.Goal, "ZCity_Tiny", text_w)) do
			self:AddLine(line, "ZCity_Tiny", clr_dim, i == 1 and S(10) or 0)
		end
	end

	for _, extra in ipairs(info.Extra or {}) do
		for i, line in ipairs(wrap_text(extra[1] .. ": " .. extra[2], "ZCity_Tiny", text_w)) do
			self:AddLine(line, "ZCity_Tiny", extra[3] or color_white, i == 1 and S(10) or 0)
		end
	end

	self:AddPerson(LocalPlayer(), 0, S(30), w * 0.46, h - S(30), 58, nil, -1)
end

function HALF:Slide(left)
	self.Left = left
end

function HALF:Paint(w, h)
	if(!self.Info)then return end

	local color = self.Info.Color
	local move = w * 0.55 * (self.Left or 0)

	draw.NoTexture()
	surface.SetDrawColor(color.r * 0.6, color.g * 0.6, color.b * 0.6, 255)
	surface.DrawPoly({
		{x = -move, y = 0},
		{x = w * 0.52 - move, y = 0},
		{x = w * 0.4 - move, y = h},
		{x = -move, y = h},
	})

	local text_x, text_y = w - S(50) + move, (h - self.TextH) / 2

	for _, line in ipairs(self.Lines) do
		draw.SimpleText(line.text, line.font, text_x, text_y + line.y, line.color, TEXT_ALIGN_RIGHT)
	end
end

vgui.Register("ZB_RoleHalf", HALF, "ZB_RoleCard")
--//

-- call it every frame in HUDPaint, it goes away when you stop
-- Role is like "a Murderer", Extra is for more info like {{"With you", "Stacey", color}}
function zb.DrawRoleCard(info)
	local layout = info.Layout or "ZB_RoleCard"

	if(IsValid(card) and card.Layout != layout)then card:Remove() end

	if(!IsValid(card))then
		card = vgui.Create(layout)
		card.Layout = layout
	end

	card.LastDraw = RealTime()
	card.Fade = info.Fade
	card:SetInfo(info)
	card:PaintManual()
end
