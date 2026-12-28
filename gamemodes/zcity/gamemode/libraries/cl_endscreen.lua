-- the end screen for every mode, each mode just has its own layout
-- the server part is zb.SendEndScreen in sv_endscreen.lua
zb.EndScreens = zb.EndScreens or {}

local clr_red, clr_blue = Color(224, 48, 48), Color(0, 100, 255)
local clr_green, clr_orange = Color(47, 168, 79), Color(240, 138, 36)
local clr_gold, clr_cyan = Color(217, 201, 99), Color(95, 196, 216)
local clr_line, clr_dim = Color(80, 80, 95), Color(165, 165, 175)
local clr_dead, clr_dead_row = Color(230, 125, 125), Color(75, 16, 20, 200)
local clr_row, clr_role = Color(35, 37, 47, 200), Color(140, 180, 240)
local clr_caption, clr_off = Color(16, 16, 20, 235), Color(80, 80, 95)

local gradient_l = Material("vgui/gradient-l")
local bars_x, bars_y = 17, 30
local row_h, max_portraits = 38, 12

local function S(num)
	return math.Round(num * math.min(ScrH() / 900, ScrW() / 1000))
end

-- same moving grid like the other menus have
function zb.PaintGrid(self, w, h, only_lines)
	local sw, sh = ScrW(), ScrH()
	local step_x, step_y = sw / bars_y, sh / bars_x
	local offset = CurTime() * 30
	local line = ScreenScale(1)

	if(!only_lines)then
		surface.SetDrawColor(28, 28, 28, 255)
		surface.DrawRect(0, 0, w, h)
	end

	surface.SetDrawColor(107, 107, 107, 20)

	for i = 1, bars_y + 1 do
		surface.DrawRect(step_x * i - offset % step_x, 0, line, sh)
	end

	for i = 1, bars_x + 1 do
		surface.DrawRect(0, step_y * (i - 1) + offset % step_y, sw, line)
	end

	if(only_lines)then return end

	surface.SetDrawColor(0, 0, 0)
	surface.SetMaterial(gradient_l)
	surface.DrawTexturedRect(0, 0, ScreenScale(2), sh)
end

--\\Portrait, shows the player how he looked in the round
local mat_shadow = Material("models/debug/debugwhite")
local PANEL = {}

function PANEL:Init()
	self:SetMouseInputEnabled(false)
	self:SetAnimated(false)
end

function PANEL:SetPlayer(info, height)
	local look = info.look

	self.Info = info
	self.ViewHeight = height
	self:SetModel(util.IsValidModel(look.model) and look.model or "models/player/group01/male_01.mdl")

	local ent = self.Entity
	if(!IsValid(ent))then return end

	ent:SetSkin(look.skin or 0)
	ent:SetNWVector("PlayerColor", Vector(info.color[1], info.color[2], info.color[3]))

	for i, value in ipairs(look.bodygroups) do
		ent:SetBodygroup(i - 1, value)
	end

	for _, mat in ipairs(look.mats) do
		ent:SetSubMaterial(mat[1], mat[2])
	end

	for slot, name in pairs(look.clothes) do
		ent:SetNWString("Colthes" .. slot, name)
	end

	self.Armor = {}
	ent.shouldTransmit = true -- armor doesnt show without this

	for _, armor in ipairs(look.armor) do
		local placement, name = armor[1], armor[2]
		if(!hg.armor[placement] or !hg.armor[placement][name])then continue end

		self.Armor[placement] = name

		if(armor[3] != "")then
			ent:SetNWString("ArmorMaterials" .. name, armor[3])
		end

		ent:SetNWInt("ArmorSkins" .. name, armor[4])
	end

	ent.armors = self.Armor -- so the hats dont clip in the helmets

	local accessories = look.accessories
	self.Accessories = istable(accessories) and accessories or {accessories}
	ent.PredictedAccessories = self.Accessories

	for _, name in ipairs({"idle_suitcase", "idle_all_01", "idle_all", "idle"}) do
		local seq = ent:LookupSequence(name)
		if(seq and seq > 0)then ent:SetSequence(seq) self.IdleAnim = name break end
	end

	self:SetColor(info.alive and color_white or Color(150, 75, 75))
	self:SetAmbientLight(Color(70, 70, 80))
	self:SetDirectionalLight(BOX_FRONT, Color(170, 170, 170))
	self:SetDirectionalLight(BOX_TOP, Color(200, 200, 200))
	self:SetDirectionalLight(BOX_LEFT, Color(110, 130, 190))
	self:SetDirectionalLight(BOX_RIGHT, Color(150, 60, 60))
end

-- one color with the light from one side, random_gun is for when you dont have a gun out
function PANEL:SetLogo(random_gun)
	self.Shadow = true
	self.RandomGun = random_gun
	self.Yaw = 62
	self:SetAmbientLight(Color(80, 80, 80))
	self:SetDirectionalLight(BOX_FRONT, Color(60, 60, 60))
	self:SetDirectionalLight(BOX_TOP, Color(120, 120, 120))
	self:SetDirectionalLight(BOX_LEFT, Color(255, 255, 255))
	self:SetDirectionalLight(BOX_RIGHT, Color(0, 0, 0))
end

-- does the same thing as the player, so his gun, crouching, walking and where he aims
function PANEL:Follow(ply)
	self.Ply = ply
end

function PANEL:UseGun(class)
	if(self.GunClass == class)then return end
	self.GunClass = class

	if(IsValid(self.Gun))then self.Gun:Remove() end
	self.Gun, self.GunData = nil, nil

	local wep = class and weapons.Get(class)
	if(!wep)then return end

	local fake = wep.WorldModelFake
	-- IsValidModel says no to some of the shotguns even if they work
	local model = isstring(fake) and file.Exists(fake, "GAME") and fake or wep.WorldModel
	if(!isstring(model) or !file.Exists(model, "GAME"))then return end

	local gun = ClientsideModel(model, RENDERGROUP_OTHER)
	if(!IsValid(gun))then return end

	gun:SetNoDraw(true)
	self.Gun = gun
	self.GunData = wep

	-- normal world models snap to the hand on their own
	if(model != fake)then
		gun:SetParent(self.Entity)
		gun:AddEffects(EF_BONEMERGE)
		return
	end

	self.GunFake = gun

	if(wep.FakeScale)then gun:SetModelScale(wep.FakeScale, 0) end
	if(isstring(wep.FakeBodyGroups))then gun:SetBodyGroups(wep.FakeBodyGroups) end
	if(wep.MagIndex)then gun:ManipulateBoneScale(wep.MagIndex, vector_origin) end

	-- hides the second mag and such, some guns need a real weapon for it so they can fail
	if(wep.ModelCreated)then
		wep.worldModel = gun
		wep.GetWM = function() return gun end
		pcall(wep.ModelCreated, wep, gun)
	end

	local idle = gun:LookupSequence(wep.AnimList and wep.AnimList["idle"] or "idle")
	if(idle and idle >= 0)then gun:ResetSequence(idle) end
end

-- same math as WorldModel_Transform in homigrad_base
function PANEL:MoveGun(ent)
	local gun, wep = self.Gun, self.GunData
	if(gun != self.GunFake)then return end

	local hand = ent:LookupBone("ValveBiped.Bip01_R_Hand")
	local matrix = hand and ent:GetBoneMatrix(hand)
	if(!matrix)then return end

	local hand_pos = matrix:GetTranslation()
	local pos, ang = LocalToWorld(wep.WorldPos, wep.WorldAng, hand_pos, Angle(self.Pitch or 0, ent:GetAngles().y, 180))
	ang:RotateAroundAxis(ang:Forward(), 180)
	pos, ang = LocalToWorld(wep.FakePos or vector_origin, wep.FakeAng or angle_zero, pos, ang)

	gun:SetPos(pos)
	gun:SetAngles(ang)
	gun:SetupBones()

	-- most of them have a hand bone where the grip is
	local grip = gun:LookupBone("ValveBiped.Bip01_R_Hand")
	local grip_matrix = grip and gun:GetBoneMatrix(grip)
	local move = grip_matrix and hand_pos - grip_matrix:GetTranslation()

	if(move and move:LengthSqr() < 1600)then
		gun:SetPos(pos + move)
		gun:SetupBones()
	end
end

function PANEL:CopyPlayer(ent)
	local ply = self.Ply
	if(!IsValid(ply) or !ply:Alive() or ply:IsDormant())then return end

	local wep = ply:GetActiveWeapon()
	self:UseGun(IsValid(wep) and wep.ishgweapon and wep:GetClass() or self.RandomGun)

	local hold = self.GunData and (self.GunData.HoldType == "revolver" and "revolver" or "ar2")
	local vel = ply:GetVelocity()
	local speed = vel:Length2D()
	local anim

	if(ply:Crouching())then
		anim = (speed > 15 and "cwalk_" or "cidle_") .. (hold or "all")
	elseif(!ply:OnGround() and ply:GetMoveType() == MOVETYPE_WALK)then
		anim = "jump_" .. (hold or "slam")
	elseif(speed > 160)then
		anim = "run_" .. (hold or "all_01")
	elseif(speed > 15)then
		anim = "walk_" .. (hold or "all")
	else
		anim = hold and "idle_" .. hold or self.IdleAnim
	end

	if(self.Anim != anim)then
		local seq = ent:LookupSequence(anim or "")

		if(seq and seq > 0)then ent:ResetSequence(seq) end
		self.Anim = anim
		self.Cycle = 0
	end

	self.Cycle = (self.Cycle + RealFrameTime() / math.max(ent:SequenceDuration(), 0.1)) % 1
	ent:SetCycle(self.Cycle)

	local eye = ply:EyeAngles()
	local dir = WorldToLocal(vel:GetNormalized(), angle_zero, vector_origin, Angle(0, eye.y, 0))

	self.Pitch = math.Clamp(math.NormalizeAngle(eye.p), -60, 60)
	ent:SetPoseParameter("move_x", dir.x)
	ent:SetPoseParameter("move_y", -dir.y)
	ent:SetPoseParameter("aim_pitch", self.Pitch)
	ent:InvalidateBoneCache()
end

function PANEL:LayoutEntity(ent)
	-- how high he is when he stands, so you can see when he crouches
	if(!self.Top)then
		ent:SetupBones()

		local head = ent:LookupBone("ValveBiped.Bip01_Head1")
		local matrix = head and ent:GetBoneMatrix(head)
		local _, maxs = ent:GetRenderBounds()

		self.Slugcat = string.find(ent:GetModel(), "scug", 1, true) -- long ears
		self.Top = (matrix and matrix:GetTranslation().z or maxs.z - 8) + (self.Slugcat and 38 or 13)
	end

	self:CopyPlayer(ent)

	-- turn a bit with a gun or you only see the barrel
	ent:SetAngles(Angle(0, self.Yaw or IsValid(self.Gun) and 35 or 12, 0))
	ent:SetupBones()

	local w, h = self:GetSize()
	local view = self.ViewHeight * (self.Slugcat and 1.35 or 1)
	local side = 0

	-- zoom out and move to the side a bit so the gun fits
	if(IsValid(self.Gun) and !self.Shadow)then
		local head = ent:LookupBone("ValveBiped.Bip01_Head1")
		local matrix = head and ent:GetBoneMatrix(head)

		view = view * 1.3
		side = (matrix and matrix:GetTranslation().y or 0) + 8
	end

	-- camera starts a bit above the head, ViewHeight is how much of the body you see
	self:SetCamPos(Vector(110, side, self.Top - view / 2))
	self:SetLookAng(Angle(0, 180, 0))
	self:SetFOV(math.deg(2 * math.atan(view * (w / h) / 220)))
end

function PANEL:PreDrawModel(ent)
	local alpha, parent = 1, self

	while(IsValid(parent)) do
		alpha = alpha * parent:GetAlpha() / 255
		parent = parent:GetParent()
	end

	-- draw only the depth first, or you see inside of his head while it fades
	if(alpha < 0.99)then
		render.SetBlend(1)
		render.OverrideColorWriteEnable(true, false)
		ent:DrawModel()
		render.OverrideColorWriteEnable(false)
	end

	render.SetBlend(alpha)

	-- some clothes ignore the color so shadows get another material
	if(self.Shadow)then
		render.MaterialOverride(mat_shadow)
	end
end

function PANEL:PostDrawModel(ent)
	local clr = self.colColor

	for _, name in ipairs(self.Accessories or {}) do
		local data = hg.Accessories[name]

		if(data)then
			render.SetColorModulation(clr.r / 255, clr.g / 255, clr.b / 255)
			DrawAccesories(ent, ent, name, data, false, true)
		end
	end

	render.SetColorModulation(clr.r / 255, clr.g / 255, clr.b / 255)

	if(self.Armor and next(self.Armor))then
		DrawArmors(ent, self.Armor, ent)
	end

	if(IsValid(self.Gun))then
		self:MoveGun(ent)
		self.Gun:DrawModel()
	end

	if(self.Shadow)then
		render.MaterialOverride()
	end
end

function PANEL:OnRemove()
	if(IsValid(self.Gun))then self.Gun:Remove() end

	local ent = self.Entity
	if(!IsValid(ent))then return end

	for _, models in ipairs({ent.modelAccess or {}, ent.modelArmor or {}}) do
		for _, model in pairs(models) do
			if(IsValid(model))then model:Remove() end
		end
	end

	ent:Remove()
end

vgui.Register("ZB_EndPortrait", PANEL, "DModelPanel")
--//

--\\Parts
local function label(parent, text, font, color, x, y, w, h, align)
	local lbl = vgui.Create("DLabel", parent)
	lbl:SetPos(x, y)
	lbl:SetSize(w, h)
	lbl:SetFont(font)
	lbl:SetTextColor(color)
	lbl:SetText(text)
	lbl:SetContentAlignment(align or 4)
	lbl:SetMouseInputEnabled(false)

	return lbl
end

local function appear(panel, delay)
	panel:SetAlpha(0)
	panel:AlphaTo(255, 0.25, 0.25 + delay)
end

local function get_name(info)
	return info.name != "" and info.name or info.nick
end

local function get_kills(info)
	return info.kills == 1 and "1 kill" or info.kills .. " kills"
end

local function get_status(info)
	local state = !info.alive and (info.dead_text or "died") or info.cuffed and "arrested" or info.out and "incapacitated"
	local kills = info.kills > 0 and get_kills(info)

	return state and kills and state .. ", " .. kills or state or kills or ""
end

-- text under the name on the card, no need to say died since its red already
local function get_card_text(info, role)
	local state = info.dead_text and !info.alive and info.dead_text or info.alive and (info.cuffed and "arrested" or info.out and "incapacitated")
	local parts = {}

	if(role)then parts[1] = role end
	if(state)then parts[#parts + 1] = state end
	if(info.kills > 0 or #parts == 0)then parts[#parts + 1] = get_kills(info) end

	return table.concat(parts, ", ")
end

local function draw_cross(x, y, size)
	surface.SetDrawColor(clr_red)

	for i = -1, 1 do
		surface.DrawLine(x + i, y, x + size + i, y + size)
		surface.DrawLine(x + size + i, y, x + i, y + size)
	end
end

local function open_profile(info)
	if(!info.sid)then chat.AddText(Color(255, 0, 0), "That's a bot.") return end

	gui.OpenURL("https://steamcommunity.com/profiles/" .. info.sid)
end

local function avatar(parent, info, x, y, size)
	local ava = vgui.Create("AvatarImage", parent)
	ava:SetPos(x, y)
	ava:SetSize(size, size)
	ava:SetMouseInputEnabled(false)

	if(info.sid)then
		ava:SetSteamID(info.sid, 64)
	end

	if(!info.alive)then
		ava.PaintOver = function(_, w, h)
			surface.SetDrawColor(90, 0, 0, 130)
			surface.DrawRect(0, 0, w, h)
			draw_cross(S(3), S(3), w - S(6))
		end
	end

	return ava
end

local function button(parent, info, x, y, w, h)
	local but = vgui.Create("DButton", parent)
	but:SetPos(x, y)
	but:SetSize(w, h)
	but:SetText("")
	but:SetTooltip(info.nick)
	but.HoverLerp = 0
	but.DoClick = function() open_profile(info) end

	return but
end

-- steam avatar, name, role and what happened to him
local function add_row(parent, info, clr, x, y, w, num)
	local h = S(row_h - 4)
	local but = button(parent, info, x, y, w, h)
	local clr_bg = !info.alive and clr_dead_row or info.mark and clr_row:Lerp(clr, 0.35) or clr_row
	local clr_text = info.alive and color_white or clr_dead

	but.Paint = function(self, w, h)
		self.HoverLerp = LerpFT(0.2, self.HoverLerp, self:IsHovered() and 1 or 0)

		surface.SetDrawColor(clr_bg:Lerp(clr, self.HoverLerp * 0.3))
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(clr)
		surface.DrawRect(0, 0, S(3), h)
	end

	avatar(but, info, S(9), S(4), h - S(8))

	local status = info.status or get_status(info)
	surface.SetFont("ZCity_SuperTiny")
	local status_w = surface.GetTextSize(status) + S(4)
	local name_x = h + S(10)

	label(but, status, "ZCity_SuperTiny", info.alive and clr_dim or clr_dead, w - status_w - S(8), 0, status_w, h, 6)

	local space = w - status_w - S(14) - name_x
	surface.SetFont("ZCity_Tiny")
	local name_w = math.min(surface.GetTextSize(get_name(info)) + S(4), space)

	label(but, get_name(info), "ZCity_Tiny", clr_text, name_x, 0, name_w, h)

	if(info.role and space - name_w > S(30))then
		label(but, info.role, "ZCity_SuperTiny", clr_role, name_x + name_w + S(6), 0, space - name_w - S(6), h)
	end

	appear(but, math.min(num, 12) * 0.04)
end

-- if the list is too long and its wide enough then it gets a second column
local function list_columns(num, wide)
	return wide and num > 12 and 2 or 1
end

local function add_list(parent, players, clr, x, y, w, h, wide)
	local scroll = vgui.Create("DScrollPanel", parent)
	scroll:SetPos(x, y)
	scroll:SetSize(w, h)

	local bar = scroll:GetVBar()
	bar:SetWide(S(6))
	bar:SetHideButtons(true)
	bar.Paint = function() end
	bar.btnGrip.Paint = function(self, w, h)
		surface.SetDrawColor(clr_line)
		surface.DrawRect(0, 0, w, h)
	end

	local cols = list_columns(#players, wide)
	local gap = S(8)

	if(math.ceil(#players / cols) * S(row_h) > h + S(4))then w = w - S(10) end

	local row_w = (w - gap * (cols - 1)) / cols
	local per_col = math.ceil(#players / cols)

	-- goes top to bottom and then the next column
	for i, info in ipairs(players) do
		local col = math.floor((i - 1) / per_col)
		add_row(scroll, info, info.clr or clr, col * (row_w + gap), (i - 1) % per_col * S(row_h), row_w, (i - 1) % per_col + 1)
	end

	return scroll
end

-- the character with his name under it
local function add_card(parent, info, clr, x, y, w, h, opts)
	opts = opts or {}

	local but = button(parent, info, x, y, w, h)
	local caption_h = S(opts.sub and 46 or 28)
	local clr_bg = opts.mark and clr_row:Lerp(clr, 0.35) or !info.alive and clr_dead_row or clr_row

	but.Paint = function(self, w, h)
		self.HoverLerp = LerpFT(0.2, self.HoverLerp, self:IsHovered() and 1 or 0)

		surface.SetDrawColor(clr_bg:Lerp(clr, self.HoverLerp * 0.2))
		surface.DrawRect(0, 0, w, h)
	end

	but.PaintOver = function(self, w, h)
		surface.SetDrawColor(clr)
		surface.DrawOutlinedRect(0, 0, w, h, opts.mark and 2 or 1)

		if(!info.alive and !opts.avatar)then
			draw_cross(w - S(24), S(10), S(14))
		end
	end

	if(opts.avatar)then
		local size = math.min(w - S(16), h - caption_h - S(12))
		avatar(but, info, (w - size) / 2, S(8), size)
	else
		local portrait = vgui.Create("ZB_EndPortrait", but)
		portrait:SetPos(1, 1)
		portrait:SetSize(w - 2, h - caption_h - 1)
		portrait:SetPlayer(info, opts.view or 42)

		-- the alive ones do what they are doing right now
		local ply = info.alive and info.ent and Entity(info.ent)
		if(IsValid(ply) and ply:IsPlayer())then portrait:Follow(ply) end
	end

	local caption = vgui.Create("DPanel", but)
	caption:SetPos(0, h - caption_h)
	caption:SetSize(w, caption_h)
	caption:SetMouseInputEnabled(false)
	caption.Paint = function(_, w, h)
		surface.SetDrawColor(clr_caption)
		surface.DrawRect(0, 0, w, h)
	end

	label(caption, get_name(info), "ZCity_Tiny", info.alive and color_white or clr_dead, S(6), S(2), w - S(12), S(24), 5)

	if(opts.sub)then
		label(caption, opts.sub, "ZCity_SuperTiny", clr_dim, S(6), S(24), w - S(12), S(18), 5)
	end

	appear(but, opts.delay or 0)

	return but
end

-- row of cards, too many characters at once would lag so if theres a lot of players it uses avatars instead
local function add_cards(parent, players, clr, x, y, w, h, max_w, get_opts)
	local gap = S(8)
	local card_w = math.min((w - gap * (#players - 1)) / math.max(#players, 1), max_w)
	local start = x + (w - card_w * #players - gap * (#players - 1)) / 2

	for i, info in ipairs(players) do
		local opts = get_opts(info)
		opts.delay = i * 0.05
		add_card(parent, info, info.clr or clr, start + (i - 1) * (card_w + gap), y, card_w, h, opts)
	end
end

local function add_bar(parent, x, y, w, h, parts)
	local bar = vgui.Create("DPanel", parent)
	bar:SetPos(x, y)
	bar:SetSize(w, h)
	bar.Paint = function(_, w, h)
		local pos = 0

		for _, part in ipairs(parts) do
			surface.SetDrawColor(part[2])
			surface.DrawRect(pos * w, 0, part[1] * w - (part[3] or 0), h)
			pos = pos + part[1]
		end
	end

	appear(bar, 0)
end

local function add_pips(parent, x, y, w, h, colors)
	local parts = {}

	for i, clr in ipairs(colors) do
		parts[i] = {1 / #colors, clr, S(4)}
	end

	add_bar(parent, x, y, w, h, parts)
end

local function filter(players, func)
	local result = {}

	for _, info in ipairs(players) do
		if(func(info))then result[#result + 1] = info end
	end

	return result
end

local function count_alive(players)
	return #filter(players, function(info) return info.alive and !info.out and !info.cuffed end)
end

local function sort_players(a, b)
	if(a.kills != b.kills)then return a.kills > b.kills end
	if(a.alive != b.alive)then return a.alive end
	if(a.harm != b.harm)then return a.harm > b.harm end

	return a.nick < b.nick
end

local function list_height(num, min, max, wide)
	return math.Clamp(math.ceil(num / list_columns(num, wide)) * row_h - 4, min or row_h - 4, max or 566)
end
--//

--\\Layouts
-- every layout gives back the title, title color, width, height and the function that fills the rest
-- the sizes are for 900p and S() scales it for other screens
local function columns(left, right)
	local height = list_height(math.max(#left.players, #right.players)) + 28

	return height, function(area, w, h)
		local col_w = (w - S(14)) / 2

		for i, side in ipairs({left, right}) do
			local x = (i - 1) * (col_w + S(14))

			label(area, side.name, "ZCity_Tiny", side.clr:Lerp(color_white, 0.35), x, 0, col_w, S(24))
			add_list(area, side.players, side.clr, x, S(28), col_w, h - S(28))
		end
	end
end

local function split_teams(data)
	table.sort(data.players, sort_players)

	return filter(data.players, function(info) return info.team == 0 end), filter(data.players, function(info) return info.team == 1 end)
end

function zb.EndScreens.homicide(data)
	local traitors, others = {}, {}

	for _, info in ipairs(data.players) do
		info.clr = info.traitor and clr_red or info.alive and clr_blue or clr_line
		info.mark = info.traitor

		local list = info.traitor and traitors or others
		list[#list + 1] = info
	end

	table.sort(traitors, function(a, b)
		if((a.main or false) != (b.main or false))then return a.main or false end

		return sort_players(a, b)
	end)

	local many = #traitors > 1
	local killed = count_alive(traitors) == 0 and #filter(traitors, function(info) return info.alive end) == 0
	local title = many and "The traitors were " or "The traitor was "

	if(#traitors == 0)then
		title = "The traitor left"
	elseif(data.winner == 1)then
		title = many and "The traitors won" or "The traitor won"
	else
		title = title .. (killed and "killed" or "stopped")
	end

	table.sort(others, sort_players)

	local main = table.remove(traitors, 1)
	local rows = table.Add(traitors, others)

	for _, info in ipairs(rows) do
		if(info.gunner)then
			local status = get_status(info)
			info.status = "gunman" .. (status != "" and ", " .. status or "")
		end
	end

	return title, data.winner == 1 and clr_red or color_white, #rows > 12 and 900 or 760, list_height(#rows, 330, nil, true), function(area, w, h)
		local x = 0

		if(main)then
			add_card(area, main, clr_red, 0, 0, S(250), h, {mark = true, view = 50, sub = get_card_text(main, main.role)})
			x = S(264)
		end

		add_list(area, rows, clr_blue, x, 0, w - x, h, true)
	end
end

function zb.EndScreens.as(data)
	local shooters, civilians = split_teams(data)
	local swat = filter(data.players, function(info) return info.team == 2 end)
	local survived = filter(civilians, function(info) return info.alive end)
	local dead = filter(civilians, function(info) return !info.alive end)
	local title = data.winner == 0 and "The active threat won" or data.winner == 1 and "The civilians won" or "Nobody won"

	for _, info in ipairs(shooters) do info.mark = true end
	for _, info in ipairs(swat) do info.clr = clr_cyan end

	table.Add(shooters, swat)

	local shooters_h = list_height(#shooters, 0, 148)
	local lists_h = list_height(math.max(#survived, #dead), nil, 412)

	return title, data.winner == 0 and clr_red or color_white, 640, 90 + shooters_h + 10 + lists_h, function(area, w, h)
		local col_w = (w - S(14)) / 2

		for i, stat in ipairs({{#survived, "Survived", clr_blue}, {#dead, "Killed", clr_red}}) do
			local box = vgui.Create("DPanel", area)
			box:SetPos((i - 1) * (col_w + S(14)), 0)
			box:SetSize(col_w, S(80))
			box.Paint = function(_, w, h)
				surface.SetDrawColor(clr_row)
				surface.DrawRect(0, 0, w, h)
				surface.SetDrawColor(stat[3])
				surface.DrawOutlinedRect(0, 0, w, h, 1)
			end

			label(box, stat[1], "ZCity_Small", color_white, 0, S(8), col_w, S(36), 5)
			label(box, stat[2], "ZCity_Tiny", clr_dim, 0, S(48), col_w, S(24), 5)
			appear(box, i * 0.05)
		end

		add_list(area, shooters, clr_red, 0, S(90), w, S(shooters_h))

		local y = S(100 + shooters_h)
		add_list(area, survived, clr_blue, 0, y, col_w, h - y)
		add_list(area, dead, clr_line, col_w + S(14), y, col_w, h - y)
	end
end

local team_titles = {[0] = "Terrorists win", [1] = "Counter-terrorists win"}

function zb.EndScreens.cstrike(data)
	local t, ct = split_teams(data)
	local height, fill = columns({name = "Counter-terrorists", clr = clr_blue, players = ct}, {name = "Terrorists", clr = clr_orange, players = t})

	return data.reason or team_titles[data.winner] or "Nobody won", color_white, 720, height + 92, function(area, w, h)
		local mid = w / 2

		label(area, "CT", "ZCity_Tiny", clr_blue:Lerp(color_white, 0.35), mid - S(190), 0, S(100), S(54), 6)
		label(area, data.score[2] .. " : " .. data.score[1], "ZCity_Medium", color_white, mid - S(90), 0, S(180), S(54), 5)
		label(area, "T", "ZCity_Tiny", clr_orange, mid + S(90), 0, S(100), S(54), 4)

		local pips = {}

		for i = 1, math.max(data.rounds, #data.history) do
			pips[i] = data.history[i] == 1 and clr_blue or data.history[i] == 0 and clr_orange or data.history[i] and clr_line or clr_off
		end

		add_pips(area, 0, S(64), w + S(4), S(10), pips)

		local lists = vgui.Create("Panel", area)
		lists:SetPos(0, S(92))
		lists:SetSize(w, h - S(92))
		fill(lists, w, h - S(92))
	end
end

function zb.EndScreens.tdm(data)
	local t, ct = split_teams(data)
	local height, fill = columns(
		{name = "Counter-terrorists: " .. count_alive(ct) .. " left standing", clr = clr_blue, players = ct},
		{name = "Terrorists: " .. count_alive(t) .. " left standing", clr = clr_red, players = t}
	)

	return team_titles[data.winner] or "Nobody won", color_white, 720, height, fill
end

function zb.EndScreens.gwars(data)
	local bloodz, groove = split_teams(data)
	local sides = {{"Groove", clr_green, groove, 1}, {"Bloodz", clr_red, bloodz, 0}}
	if(data.winner == 0)then sides[1], sides[2] = sides[2], sides[1] end

	local title = data.winner == 1 and "Groove won the turf" or data.winner == 0 and "Bloodz won the turf" or "Nobody won the turf"
	local share = (data.winner == 0 or data.winner == 1) and 0.6 or 0.5

	return title, data.winner == 1 and clr_green or data.winner == 0 and clr_red or color_white, 760, list_height(math.max(#bloodz, #groove)) + 52, function(area, w, h)
		local x = 0

		for i, side in ipairs(sides) do
			local side_w = i == 1 and math.Round(w * share) or w - x
			local half = vgui.Create("DPanel", area)
			half:SetPos(x, 0)
			half:SetSize(side_w, h)

			local clr = side[2]
			half.Paint = function(_, w, h)
				surface.SetDrawColor(clr.r * 0.3, clr.g * 0.3, clr.b * 0.3, 230)
				surface.DrawRect(0, 0, w, h)
			end

			label(half, side[1], "ZCity_Tiny", clr:Lerp(color_white, 0.4), S(12), S(8), side_w - S(24), S(24))
			add_list(half, side[3], clr, S(12), S(40), side_w - S(24), h - S(52))
			x = x + side_w
		end
	end
end

function zb.EndScreens.riot(data)
	local rioters, police = split_teams(data)
	local title = data.winner == 1 and "The riot was stopped" or data.winner == 0 and "The rioters won" or "Nobody won"
	local alive_p, alive_r = count_alive(police), count_alive(rioters)
	local share = alive_p + alive_r > 0 and alive_p / (alive_p + alive_r) or 0.5
	local use_cards = math.max(#police, #rioters) <= 6
	local height, fill = columns({name = "Police", clr = clr_blue, players = police}, {name = "Rioters", clr = clr_red, players = rioters})

	return title, color_white, 760, use_cards and 24 + (28 + 170) * 2 + 12 or 24 + height, function(area, w, h)
		add_bar(area, 0, 0, w, S(10), {{share, clr_blue}, {1 - share, clr_red}})

		if(!use_cards)then
			local lists = vgui.Create("Panel", area)
			lists:SetPos(0, S(24))
			lists:SetSize(w, h - S(24))
			fill(lists, w, h - S(24))

			return
		end

		for i, side in ipairs({{"Police", clr_blue, police}, {"Rioters", clr_red, rioters}}) do
			local y = S(24 + (i - 1) * (28 + 170 + 12))

			label(area, side[1], "ZCity_Tiny", side[2]:Lerp(color_white, 0.35), 0, y, w, S(24), 5)
			add_cards(area, side[3], side[2], 0, y + S(28), w, S(170), S(140), function(info)
				return {sub = get_card_text(info, info.role)}
			end)
		end
	end
end

function zb.EndScreens.dm(data)
	local players = data.players
	table.sort(players, function(a, b)
		if((a.won or false) != (b.won or false))then return a.won or false end
		if((a.violent or false) != (b.violent or false))then return a.violent or false end
		if(a.kills != b.kills)then return a.kills > b.kills end

		return a.harm > b.harm
	end)

	local first = players[1]
	local rest = {unpack(players, 4)}
	local title = first and first.won and get_name(first) .. " won" or "Nobody won"

	return title, first and first.won and clr_gold or color_white, 640, 300 + (#rest > 0 and list_height(#rest, nil, 338, true) + 12 or 0), function(area, w, h)
		local card_w = S(190)
		local mid = w / 2 - card_w / 2
		local places = {{mid, 300}, {mid - card_w - S(10), 240}, {mid + card_w + S(10), 210}}

		for i, place in ipairs(places) do
			local info = players[i]
			if(!info)then break end

			local sub = info.won and "Last alive" or info.violent and "Most damage" or get_card_text(info, info.role)
			if(info.won and info.violent)then sub = "Last alive, most damage" end

			add_card(area, info, i == 1 and clr_gold or info.violent and clr_red or clr_line, place[1], S(300 - place[2]), card_w, S(place[2]), {
				sub = sub,
				mark = i == 1,
				view = place[2] / 6,
				delay = i * 0.08
			})
		end

		add_list(area, rest, clr_line, 0, S(312), w, h - S(312), true)
	end
end

local function split_winner(data)
	local winner
	local others = {}
	table.sort(data.players, sort_players)

	for _, info in ipairs(data.players) do
		if(info.won and !winner)then
			winner = info
		else
			others[#others + 1] = info
		end
	end

	return winner, others
end

function zb.EndScreens.sfd(data)
	local winner, others = split_winner(data)
	local per_row = #others > 14 and 10 or 7
	local rows = math.Clamp(math.ceil(#others / per_row), 0, 3)
	local too_many = #others > per_row * 3
	local others_h = too_many and 300 or rows * 120

	for _, info in ipairs(others) do info.dead_text = "K.O." end

	return winner and get_name(winner) .. " wins!" or "Nobody wins!", clr_gold, per_row == 10 and 900 or 720, (winner and 270 or 0) + others_h, function(area, w, h)
		if(winner)then
			add_card(area, winner, clr_gold, w / 2 - S(120), 0, S(240), S(258), {mark = true, view = 46, sub = get_card_text(winner, winner.role)})
		end

		local y = winner and S(270) or 0

		if(too_many)then
			add_list(area, others, clr_red, 0, y, w, h - y, true)

			return
		end

		for i = 1, rows do
			add_cards(area, {unpack(others, (i - 1) * per_row + 1, i * per_row)}, clr_red, 0, y + S((i - 1) * 120), w, S(112), S(96), function(info)
				return {avatar = true, sub = get_card_text(info)}
			end)
		end
	end
end

function zb.EndScreens.lastalive(data)
	local winner, others = split_winner(data)
	local title = winner and get_name(winner) .. (data.word or " won") or "Nobody" .. (data.word or " won")

	return title, winner and clr_gold or color_white, #others > 12 and 900 or 720, list_height(#others, winner and 330, nil, true), function(area, w, h)
		local x = 0

		if(winner)then
			add_card(area, winner, clr_gold, 0, 0, #others > 0 and S(300) or w, h, {mark = true, view = 62, sub = get_card_text(winner, winner.role)})
			x = S(314)
		end

		if(#others > 0)then
			add_list(area, others, clr_line, x, 0, w - x, h, true)
		end
	end
end

function zb.EndScreens.hl2dm(data)
	local rebels, combine = split_teams(data)
	local title = data.winner == 0 and "The resistance won" or data.winner == 1 and "The Combine won" or "Nobody won"

	for _, info in ipairs(combine) do info.dead_text = "offline" end

	local lost = #combine - count_alive(combine)
	local height, fill = columns(
		{name = "Resistance", clr = clr_orange, players = rebels},
		{name = "Combine units lost: " .. lost .. " of " .. #combine, clr = clr_cyan, players = combine}
	)

	return title, data.winner == 0 and clr_orange or data.winner == 1 and clr_cyan or color_white, 720, height, fill
end

function zb.EndScreens.coop(data)
	local players = data.players
	table.sort(players, sort_players)

	for _, info in ipairs(players) do
		info.clr = info.leader and clr_orange or info.alive and clr_blue or clr_line
	end

	local per_row = 6
	local rows = math.ceil(math.min(#players, max_portraits) / per_row)
	local rest = {unpack(players, max_portraits + 1)}

	return data.completed and "Map complete" or "The squad was lost", data.completed and color_white or clr_red, 800, rows * 230 + (#rest > 0 and list_height(#rest, nil, 224, true) or -10), function(area, w, h)
		for i = 1, rows do
			add_cards(area, {unpack(players, (i - 1) * per_row + 1, math.min(i * per_row, max_portraits))}, clr_blue, 0, S((i - 1) * 230), w, S(220), S(160), function(info)
				return {mark = info.leader, sub = get_card_text(info, info.role)}
			end)
		end

		add_list(area, rest, clr_line, 0, S(rows * 230), w, h - S(rows * 230), true)
	end
end

function zb.EndScreens.defense(data)
	local players = data.players
	table.sort(players, sort_players)

	return data.held and "The base was held" or "The base fell on wave " .. math.max(data.wave, 1), data.held and clr_green or color_white, #players > 12 and 760 or 560, 24 + list_height(#players, nil, nil, true), function(area, w, h)
		local pips = {}

		for i = 1, data.waves do
			pips[i] = (data.held or i < data.wave) and clr_green or i == math.max(data.wave, 1) and clr_red or clr_off
		end

		add_pips(area, 0, 0, w + S(4), S(10), pips)
		add_list(area, players, clr_blue, 0, S(24), w, h - S(24), true)
	end
end
--//

if(IsValid(hmcdEndMenu))then
	hmcdEndMenu:Remove()
	hmcdEndMenu = nil
end

function zb.OpenEndScreen(data)
	local layout = zb.EndScreens[data.layout]
	if(!layout)then return end

	if(IsValid(hmcdEndMenu))then
		hmcdEndMenu:Remove()
	end

	-- this banner says the same thing and it would cover the list
	if(data.layout == "cstrike" and IsValid(zb.CSIntermission))then
		zb.CSIntermission:Remove()
	end

	local title, clr_title, w, h, fill = layout(data)
	local pad, top = S(16), S(58)
	w, h = S(w) + pad * 2, S(h) + top + pad

	local frame = vgui.Create("ZFrame")
	hmcdEndMenu = frame -- cl_init.lua closes this when the round begins

	frame:SetSize(w, h)
	frame:Center()
	frame:MakePopup()
	frame:SetKeyboardInputEnabled(false)
	frame:ShowCloseButton(false)
	frame:SetDraggable(false)

	local paint = frame.Paint -- the see through background with blur like the old one
	frame.Paint = function(self, w, h)
		paint(self, w, h)
		zb.PaintGrid(self, w, h, true)
	end

	label(frame, title, "ZCity_Small", clr_title, pad, S(8), w - pad * 2 - S(40), S(42))

	local close = vgui.Create("DButton", frame)
	close:SetPos(w - S(46), S(12))
	close:SetSize(S(34), S(34))
	close:SetText("")
	close.DoClick = function() frame:Close() end
	close.Paint = function(self, w, h)
		surface.SetDrawColor(self:IsHovered() and color_white or clr_dim)

		for i = 0, 1 do
			surface.DrawLine(w * 0.3 + i, h * 0.3, w * 0.7 + i, h * 0.7)
			surface.DrawLine(w * 0.7 + i, h * 0.3, w * 0.3 + i, h * 0.7)
		end
	end

	local area = vgui.Create("Panel", frame)
	area:SetPos(pad, top)
	area:SetSize(w - pad * 2, h - top - pad)
	fill(area, area:GetWide(), area:GetTall())

	surface.PlaySound("ambient/alarms/warningbell1.wav")
end

net.Receive("ZB_EndScreen", function()
	local data = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))) or "")

	if(data)then
		zb.OpenEndScreen(data)
	end
end)
