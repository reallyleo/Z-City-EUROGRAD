-- the last stand screen. black, a handwritten sentence, noise, and then the world comes back behind it
local TEXTS = {
	normal = {Color(236, 236, 236), {
		"Not like this. Get up.",
		"You're not done yet.",
		"Not today.",
		"One more try.",
		"Wake up. Please.",
		"It's too early for this.",
		"Someone still needs you.",
		"That's not how it ends.",
	}},
	combine = {Color(115, 242, 242), {
		"Unit is still needed.",
		"Death not authorized.",
		"Return to duty.",
		"Contract not finished.",
	}},
	furry = {Color(199, 189, 255), {
		"one more life... uwu",
		"nap time is over!",
		"you still have 8 lives",
		"don't go yet... QwQ",
	}},
}
local CLASSES = {Combine = "combine", Metrocop = "combine", furry = "furry"}

local WAKE = 8 -- same as OUT_TIME in sv_laststand
local LENGTH = 12
local DRONE, HEART = "sound/eurograd/laststand/drone.ogg", "sound/eurograd/laststand/heartbeat.ogg"

local noiseMat = Material("effects/shaders/zb_grainwhite") -- the white noise zcity shows when you run out of air
local blackMat = Material("vgui/white")
local NOISE = 0.23 -- how much noise you see in the corners, 0 to 1
local Clamp = math.Clamp

local started, text, col, last
local sounds = {}

local function Load(path)
	sound.PlayFile(path, "noplay noblock", function(station)
		if not IsValid(station) then return end
		if not started then station:Stop() return end
		station:SetVolume(0)
		station:Play()
		sounds[path] = station
	end)
end

local function Stop()
	started = nil
	for path, station in pairs(sounds) do
		if IsValid(station) then station:Stop() end
		sounds[path] = nil
	end
end

net.Receive("hg_laststand", function()
	Stop()

	local set = TEXTS[CLASSES[LocalPlayer().PlayerClassName] or "normal"]
	repeat text = set[2][math.random(#set[2])] until text ~= last
	last, col = text, set[1]

	surface.CreateFont("LastStand", {font = "i eat crayons", size = math.Round(ScrH() * 0.13), weight = 500, extended = true})

	started = CurTime()
	Load(DRONE)
	timer.Create("hg_laststand_heart", WAKE - 0.5, 1, function()
		if started then Load(HEART) end
	end)
end)

hook.Add("Think", "hg_laststand", function()
	if not started then return end

	local t = CurTime() - started
	if t > LENGTH + 3 or not LocalPlayer():Alive() then Stop() return end

	if IsValid(sounds[DRONE]) then sounds[DRONE]:SetVolume(0.5 * Clamp((t - 0.5) / 2.5, 0, 1) * Clamp((WAKE + 3 - t) / 3, 0, 1)) end
	if IsValid(sounds[HEART]) then sounds[HEART]:SetVolume(0.45 * Clamp((t - WAKE + 0.5) / 1.5, 0, 1) * Clamp((LENGTH + 2.5 - t) / 2, 0, 1)) end
end)

local function DrawNoise(t)
	local a = Clamp((t - 3.6) / 3.5, 0, 1) * Clamp((WAKE + 1.5 - t) / 1.5, 0, 1)
	if a <= 0 then return end

	render.UpdateScreenEffectTexture()
	noiseMat:SetFloat("$c0_y", 0.3) -- gate
	noiseMat:SetFloat("$c0_z", 1) -- color
	noiseMat:SetFloat("$c1_x", a) -- lerp
	noiseMat:SetFloat("$c1_y", 1) -- vignette
	noiseMat:SetFloat("$c2_x", CurTime() + 10000) -- time

	render.SetMaterial(noiseMat)
	render.DrawScreenQuad()
end

-- zcitys noise is all over the screen, so this covers it and only leaves a bit in the corners
local function DrawCover(alpha)
	if alpha <= 0 then return end

	local w, h = ScrW() / 2, ScrH() / 2
	local function Point(ang, r, a)
		mesh.Position(Vector(w + math.cos(ang) * w * r, h + math.sin(ang) * h * r, 0))
		mesh.TexCoord(0, 0, 0)
		mesh.Color(0, 0, 0, 255 * a * alpha)
		mesh.AdvanceVertex()
	end

	render.SetMaterial(blackMat)
	mesh.Begin(MATERIAL_QUADS, 96)
	for i = 0, 47 do
		local a1, a2 = i / 48 * math.pi * 2, (i + 1) / 48 * math.pi * 2
		Point(a1, 0, 1) Point(a1, 0.8, 1) Point(a2, 0.8, 1) Point(a2, 0, 1)
		Point(a1, 0.8, 1) Point(a1, 1.45, 1 - NOISE) Point(a2, 1.45, 1 - NOISE) Point(a2, 0.8, 1)
	end
	mesh.End()
end

local function DrawSentence(t)
	local a = Clamp((t - 3) / 2.6, 0, 1) * Clamp((11.8 - t) / 3, 0, 1)
	if a <= 0 then return end

	surface.SetFont("LastStand")
	local wide, tall = surface.GetTextSize(text)
	local x, y = (ScrW() - wide) / 2, (ScrH() - tall) / 2
	local split = math.max(1, ScrH() * 0.002)
	local frame = math.floor(CurTime() * 12)

	for i = 1, #text do
		local ch = text[i]
		local cy = y + math.sin(i * 2.3) * tall * 0.05
		if ch == "." then cy = cy + tall * 0.3 end -- the dots of this font are way too high

		local ca = 255 * a * util.SharedRandom("ls" .. i, 0.7, 1, frame)
		surface.SetTextColor(255, 40, 40, ca * 0.4)
		surface.SetTextPos(x - split, cy)
		surface.DrawText(ch)
		surface.SetTextColor(40, 235, 255, ca * 0.4)
		surface.SetTextPos(x + split, cy)
		surface.DrawText(ch)
		surface.SetTextColor(col.r, col.g, col.b, ca)
		surface.SetTextPos(x, cy)
		surface.DrawText(ch)

		x = x + surface.GetTextSize(ch)
	end
end

-- after the whole hud, so the unconscious ring and the hints are gone too
hook.Add("PostRenderVGUI", "hg_laststand", function()
	if not started or IsValid(MainMenu) then return end

	local t = CurTime() - started
	if t > LENGTH then return end

	cam.Start2D()
		local black = 1 - Clamp((t - WAKE) / 3.5, 0, 1)
		surface.SetDrawColor(0, 0, 0, 255 * black)
		surface.DrawRect(0, 0, ScrW(), ScrH())

		DrawNoise(t)
		DrawCover(black)
		DrawSentence(t)
	cam.End2D()
end)

local tab = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

-- blurry and gray when you wake up
hook.Add("RenderScreenspaceEffects", "hg_laststand", function()
	if not started then return end

	local t = CurTime() - started
	if t < WAKE - 0.5 or t > LENGTH then return end

	local k = 1 - Clamp((t - WAKE) / (LENGTH - WAKE), 0, 1)
	tab["$pp_colour_colour"] = 1 - k * 0.9
	DrawColorModify(tab)
	DrawToyTown(math.ceil(k * 8), ScrH())
end)
