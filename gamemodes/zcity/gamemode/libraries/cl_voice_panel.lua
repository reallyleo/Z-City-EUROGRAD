-- the panel when somebody talks, gmod still decides when it comes and goes, this is only the look
local PANEL = vgui.GetControlTable("VoiceNotify")
if(!PANEL)then return end

local clr_panel = Color(20, 20, 28, 240)
local clr_line = Color(80, 80, 100)
local clr_bar = Color(42, 44, 56)
local clr_main = Color(0, 100, 255)
local clr_dim = Color(165, 165, 175)

local function S(num)
	return math.Round(num * ScrH() / 900)
end

function PANEL:Init()
	local tall = S(36)

	self.Volume = 0
	self.Color = color_transparent -- addons use it

	self.Avatar = vgui.Create("AvatarImage", self)
	self.Avatar:SetPos(1, 1)
	self.Avatar:SetSize(tall - 2, tall - 2)

	self:SetTall(tall)
	self:DockMargin(0, S(4), 0, 0)
	self:Dock(BOTTOM)
end

function PANEL:SetText(text)
	self.LastName = text
end

function PANEL:Paint(w, h)
	local ply = self.ply
	local volume = 0

	if(IsValid(ply))then
		volume = ply:VoiceVolume()
	else
		local talking, vol = util.IsPlayerSpeaking(self.plyIndex)
		volume = talking and vol or 0
	end

	-- goes up right away and only falls a bit slower, so it doesnt flicker
	volume = math.min(volume * 1.5, 1)
	self.Volume = math.max(volume, self.Volume - FrameTime() * 4)

	surface.SetDrawColor(clr_panel)
	surface.DrawRect(0, 0, w, h)

	local bar_h = math.max(S(3), 2)
	surface.SetDrawColor(clr_bar)
	surface.DrawRect(h - 1, h - bar_h - 1, w - h, bar_h)
	surface.SetDrawColor(clr_main)
	surface.DrawRect(h - 1, h - bar_h - 1, (w - h) * self.Volume, bar_h)

	surface.SetDrawColor(clr_line)
	surface.DrawOutlinedRect(0, 0, w, h, 1)

	local x, right = h + S(8), w - S(8)
	local show_voice = GetConVar("zb_admin_show_voicechat")

	-- admins with voice names on also see if he is dead
	if(IsValid(ply) and show_voice and show_voice:GetBool() and LocalPlayer():IsAdmin())then
		local tw = draw.SimpleText(ply:Alive() and "Alive" or "Dead", "ZCity_VerySuperTiny", right, (h - bar_h) / 2, clr_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		right = right - tw - S(8)
	end

	-- long names get cut off
	local left, top = self:LocalToScreen(0, 0)
	render.SetScissorRect(left + x, top, left + right, top + h, true)
	draw.SimpleText(self.LastName or "", "ZCity_SuperTiny", x, (h - bar_h) / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	render.SetScissorRect(0, 0, 0, 0, false)
end
