-- the other screens when the round starts, the base for them is in cl_rolecard.lua
-- all of them hide the whole screen so nobody sees where the others spawned
local clr_mode = Color(0, 162, 255)
local clr_blue = Color(0, 100, 255) -- same blue as the EUROGRAD in the main menu
local clr_dim = Color(190, 190, 200)
local clr_mates = Color(165, 165, 170)
local split_role = zb.SplitRole

-- the font is in eurograd content 2, bahnschrift if you dont have it
local logo_font = file.Exists("resource/fonts/corporationgames.ttf", "GAME") and "Corporation Games" or "Bahnschrift"
surface.CreateFont("ZB_Role_Logo", {font = logo_font, size = math.min(ScreenScale(90), 250), weight = 500, extended = true})

local big = {"ZCity_Big", "ZCity_Medium", "ZCity_Small"}
local medium = {"ZCity_Medium", "ZCity_Small", "ZCity_Tiny"}
local small = {"ZCity_Small", "ZCity_Tiny", "ZCity_SuperTiny"}
local tiny = {"ZCity_Tiny", "ZCity_SuperTiny"}

local function S(num)
	return math.Round(num * math.min(ScrH() / 900, ScrW() / 900))
end

-- takes the biggest font that fits
local function text(str, fonts, x, y, color, align, max_w)
	local tw, th

	for _, font in ipairs(fonts) do
		surface.SetFont(font)
		tw, th = surface.GetTextSize(str)

		if(!max_w or tw <= max_w)then break end
	end

	if(align == TEXT_ALIGN_RIGHT)then
		x = x - tw
	elseif(align == TEXT_ALIGN_CENTER)then
		x = x - tw / 2
	end

	surface.SetTextColor(color.r, color.g, color.b, color.a)
	surface.SetTextPos(math.Round(x), math.Round(y))
	surface.DrawText(str)

	return y + th, tw
end

local function rect(x, y, w, h, r, g, b, a)
	surface.SetDrawColor(r, g, b, a or 255)
	surface.DrawRect(x, y, w, h)
end

local function get_name(info)
	return string.upper((split_role(info.Role)))
end

local function register(name, layout)
	-- they fill the whole screen so dont move it
	layout.Slide = function(self, left) self.Left = left end

	vgui.Register(name, layout, "ZB_RoleCard")
end

--\\Your team stands next to you
local TEAM = {}
local spots = {-0.14, 0.14, -0.27, 0.27}

function TEAM:Build(info)
	local w, h = ScrW(), ScrH()
	local allies = self:GetPlayers()

	for i = math.min(#allies, #spots), 1, -1 do
		self:AddPerson(allies[i], w * (0.5 + spots[i] - 0.1), h * 0.29, w * 0.2, h * 0.37, 52, clr_mates, spots[i] < 0 and -1 or 1)
	end

	self:AddPerson(LocalPlayer(), w * 0.36, h * 0.23, w * 0.28, h * 0.43, 46)
end

function TEAM:Paint(w, h)
	if(!self.Info)then return end

	local color = self.Info.Color
	local y = h * 0.66

	rect(0, 0, w, h, 40, 40, 40)
	rect(0, y, w, h - y, 0, 0, 0)
	rect(w / 2 * (self.Left or 0), y, w * (1 - (self.Left or 0)), S(4), color.r, color.g, color.b)

	y = text(self.Info.Mode, tiny, w / 2, y + S(12), clr_mode, TEXT_ALIGN_CENTER, w * 0.9)
	y = text(get_name(self.Info), medium, w / 2, y, color_white, TEXT_ALIGN_CENTER, w * 0.9)
	text(self.Info.Goal, tiny, w / 2, y, clr_dim, TEXT_ALIGN_CENTER, w * 0.9)
end

register("ZB_RoleTeam", TEAM)
--//

--\\Just you and the text
local PLAIN = {}

function PLAIN:Build(info)
	local w, h = ScrW(), ScrH()

	self:AddPerson(LocalPlayer(), w * 0.56, h * 0.1, w * 0.4, h * 0.9, 66, nil, 1)
end

function PLAIN:Paint(w, h)
	if(!self.Info)then return end

	local color = self.Info.Color
	local x = w * 0.09 - w * 0.4 * (self.Left or 0)

	rect(0, 0, w, h, 0, 0, 0)
	rect(x - S(24), h * 0.33, S(5), h * 0.2, color.r, color.g, color.b)

	local y = text(self.Info.Mode, small, x, h * 0.33, clr_mode, nil, w * 0.45)
	y = text(get_name(self.Info), big, x, y, color_white, nil, w * 0.45)
	text(self.Info.Goal, tiny, x, y + S(6), clr_dim, nil, w * 0.45)
end

register("ZB_RolePlain", PLAIN)
--//

--\\Only text, events use it. Role and Goal can be empty
local TEXT = {}

function TEXT:Build() end

function TEXT:Paint(w, h)
	if(!self.Info)then return end

	local info = self.Info

	rect(0, 0, w, h, 0, 0, 0)

	local y = text(info.Mode, big, w / 2, h * 0.4, info.Color, TEXT_ALIGN_CENTER, w * 0.9)

	if(info.Role != "")then
		y = text("You are " .. info.Role, small, w / 2, y + S(6), color_white, TEXT_ALIGN_CENTER, w * 0.9)
	end

	if(info.Goal != "")then
		text(info.Goal, tiny, w / 2, y + S(6), clr_dim, TEXT_ALIGN_CENTER, w * 0.9)
	end
end

register("ZB_RoleText", TEXT)
--//

--\\Deathmatch, a blue you stands in front of the name like a logo
local LOGO = {}

-- guns from zcity and wfa, its only one of these if you dont have a gun out yet
local guns = {
	"weapon_ak74",
	"weapon_akm",
	"weapon_m4a1",
	"weapon_hk416",
	"weapon_sr25",
	"weapon_svd",
	"weapon_pkm",
	"weapon_mp7",
	"weapon_p90",
	"weapon_mp5",
	"weapon_vector",
	"weapon_remington870",
	"weapon_m590a1",
	"weapon_xm1014",
	"weapon_spas12",
	"weapon_saiga12",
	"weapon_deagle",
	"weapon_glock17",
	"weapon_revolver2",
	-- wfa
	"weapon_ak12",
	"weapon_fn2000",
	"weapon_l85a2",
	"weapon_g3a3",
	"weapon_xm8",
	"weapon_scarh",
	"weapon_dsr1",
	"weapon_aa12",
	"weapon_vss",
	"weapon_bizon",
	"weapon_scorpievo3",
	"weapon_mk23",
}

function LOGO:Build(info)
	local w, h = ScrW(), ScrH()

	if(!self.Gun)then
		local list = {}

		for _, gun in ipairs(guns) do
			local wep = weapons.Get(gun)

			if(wep and file.Exists(wep.WorldModelFake or "", "GAME"))then list[#list + 1] = gun end
		end

		self.Gun = list[math.random(#list)] or guns[1]
	end

	self:AddPerson(LocalPlayer(), w * 0.2, h * 0.12, w * 0.6, h * 0.8, 84, clr_blue)
	self.People[1].gun = self.Gun
end

function LOGO:Paint(w, h)
	if(!self.Info)then return end

	rect(0, 0, w, h, 0, 0, 0)

	surface.SetFont("ZB_Role_Logo")
	local left_w, th = surface.GetTextSize("DEATH")
	local tw = left_w + surface.GetTextSize("MATCH")
	local size = w * 0.92 / tw * (1 + 0.1 * (self.Left or 0))

	local matrix = Matrix()
	matrix:Translate(Vector((w - tw * size) / 2, h * 0.42 - th * size / 2, 0))
	matrix:Scale(Vector(size, size, 1))

	cam.PushModelMatrix(matrix, true)
		text("DEATH", {"ZB_Role_Logo"}, 0, 0, clr_blue)
		text("MATCH", {"ZB_Role_Logo"}, left_w, 0, color_white)
	cam.PopModelMatrix()

	text(self.Info.Goal, small, w - S(50), h * 0.66, color_white, TEXT_ALIGN_RIGHT)
end

register("ZB_RoleLogo", LOGO)
--//
