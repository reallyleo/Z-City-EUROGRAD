-- the square you see on map traps as a traitor, hold E to use it
local clr_panel = Color(20, 20, 28, 240)
local clr_line = Color(80, 80, 100)
local clr_dim = Color(165, 165, 175)
local clr_red = Color(190, 0, 0)
local clr_once = Color(216, 74, 74)

local hold_time = 0.8
local traps, next_search = {}, 0
local focus, progress, used = nil, 0, false

local function wrap(text, font, max_w)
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

-- goes around the square, starts at the top in the middle
local function draw_progress(x, y, size, frac, thick)
	local left = size * 4 * frac
	local half = size / 2

	local len = math.min(left, half)
	surface.DrawRect(x + half, y, len, thick)
	left = left - len

	len = math.Clamp(left, 0, size)
	surface.DrawRect(x + size - thick, y, thick, len)
	left = left - len

	len = math.Clamp(left, 0, size)
	surface.DrawRect(x + size - len, y + size - thick, len, thick)
	left = left - len

	len = math.Clamp(left, 0, size)
	surface.DrawRect(x, y + size - len, thick, len)
	left = left - len

	surface.DrawRect(x, y, math.Clamp(left, 0, half), thick)
end

local function draw_trap(ent, x, y, dist)
	local S = zb.MenuScale
	local size, pad = S(44), S(10)
	local wait = math.max(ent:GetNextUseTime() - CurTime(), 0)
	local lines = wrap(ent:GetDescription(), "ZCity_SuperTiny", S(280))

	local info = "Hold to use, " .. math.max(math.Round(dist * 0.01905), 1) .. " m"
	if(wait > 0)then
		info = "Ready in " .. math.ceil(wait) .. " s"
	elseif(ent:GetDelay() < 0)then
		info = "Works only once"
	end

	surface.SetFont("ZCity_VerySuperTiny")
	local w, info_h = surface.GetTextSize(info)

	surface.SetFont("ZCity_SuperTiny")
	local _, line_h = surface.GetTextSize("A")
	for _, line in ipairs(lines) do
		w = math.max(w, (surface.GetTextSize(line)))
	end

	w = w + pad * 2
	local h = math.max(size, line_h * #lines + info_h + pad)
	x = math.Clamp(math.Round(x - size / 2), 0, ScrW() - size - w - S(8))
	y = math.Clamp(math.Round(y - size / 2), 0, ScrH() - h)

	surface.SetDrawColor(clr_panel)
	surface.DrawRect(x, y, size, size)

	if(wait > 0)then
		local fill = size * (1 - math.min(wait / math.max(ent:GetDelay(), 1), 1))
		surface.SetDrawColor(clr_line.r, clr_line.g, clr_line.b, 120)
		surface.DrawRect(x, y + size - fill, size, fill)
	end

	surface.SetDrawColor(clr_line)
	surface.DrawOutlinedRect(x, y, size, size, 1)
	surface.SetDrawColor(clr_red)
	draw_progress(x, y, size, progress, S(3))

	local key = wait > 0 and math.ceil(wait) or string.upper(input.LookupBinding("+use") or "E")
	draw.SimpleText(key, "ZCity_Tiny", x + size / 2, y + size / 2, wait > 0 and clr_dim or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	x = x + size + S(8)
	surface.SetDrawColor(clr_panel)
	surface.DrawRect(x, y, w, h)
	surface.SetDrawColor(clr_line)
	surface.DrawOutlinedRect(x, y, w, h, 1)

	local text_y = y + (h - line_h * #lines - info_h) / 2
	for i, line in ipairs(lines) do
		draw.SimpleText(line, "ZCity_SuperTiny", x + pad, text_y + line_h * (i - 1), wait > 0 and clr_dim or color_white)
	end
	draw.SimpleText(info, "ZCity_VerySuperTiny", x + pad, text_y + line_h * #lines, wait <= 0 and ent:GetDelay() < 0 and clr_once or clr_dim)
end

hook.Add("HUDPaint", "HMCD_Traps", function()
	local ply = LocalPlayer()
	if(!ply.isTraitor or !ply:Alive())then focus = nil return end

	if(next_search < CurTime())then
		next_search = CurTime() + 1
		traps = ents.FindByClass("ttt_traitor_button")
	end

	if(#traps == 0)then return end

	local S = zb.MenuScale
	local mid_x, mid_y = ScrW() / 2, ScrH() / 2
	local best, best_dist, best_x, best_y = nil, S(50)

	for _, ent in ipairs(traps) do
		if(!IsValid(ent) or !ent.CanReach or ent:GetLocked() or !ent:CanReach(ply))then continue end

		local pos = ent:GetPos():ToScreen()
		if(!pos.visible)then continue end

		-- stays on the one you look at, some maps have two in one place
		local dist = math.Distance(pos.x, pos.y, mid_x, mid_y) - (ent == focus and S(10) or 0)
		if(dist < best_dist)then
			best, best_dist, best_x, best_y = ent, dist, pos.x, pos.y
		end

		local far = ply:GetPos():Distance(ent:GetPos()) / ent:GetUsableRange()
		local size = S(Lerp(far, 12, 6))

		surface.SetAlphaMultiplier(Lerp(far, 1, 0.25))
		surface.SetDrawColor(clr_panel)
		surface.DrawRect(pos.x - size / 2, pos.y - size / 2, size, size)
		surface.SetDrawColor(ent:IsUsable() and clr_red or clr_line)
		surface.DrawOutlinedRect(pos.x - size / 2, pos.y - size / 2, size, size, math.max(S(2), 1))
		surface.SetAlphaMultiplier(1)
	end

	if(focus != best)then
		focus = best
		progress = 0
	end

	local holding = ply:KeyDown(IN_USE)
	if(!holding)then used = false end

	if(!focus)then return end

	if(holding and !used and focus:IsUsable() and !vgui.CursorVisible())then
		progress = math.min(progress + FrameTime() / hold_time, 1)

		if(progress >= 1)then
			used = true -- let go of E first
			net.Start("zb_trap_use")
				net.WriteEntity(focus)
			net.SendToServer()
		end
	else
		progress = math.max(progress - FrameTime() * 4, 0)
	end

	draw_trap(focus, best_x, best_y, ply:GetPos():Distance(focus:GetPos()))
end)

net.Receive("zb_trap_use", function()
	surface.PlaySound(net.ReadBool() and "buttons/button24.wav" or "buttons/button10.wav")
end)
