-- the box you see on map traps as a traitor, hold E to use it
local clr_panel = Color(20, 20, 28, 240)
local clr_line = Color(80, 80, 100)
local clr_red = Color(190, 0, 0)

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

local function draw_trap(ent, x, y, dist)
	local wait = math.max(ent:GetNextUseTime() - CurTime(), 0)
	local lines = wrap(ent:GetDescription(), "ZCity_Tiny", zb.MenuScale(280))
	local title = table.remove(lines, 1)

	if(wait > 0)then
		lines[#lines + 1] = "Ready in " .. math.ceil(wait) .. " s"
	else
		lines[#lines + 1] = "Hold " .. string.upper(input.LookupBinding("+use") or "E") .. " to use, " .. math.max(math.Round(dist * 0.01905), 1) .. " m"
		if(ent:GetDelay() < 0)then lines[#lines + 1] = "Works only once" end
	end

	hg.DrawHintBox(x, y + zb.MenuScale(12), title, lines, progress > 0 and "Activating " .. math.Round(progress * 100) .. "%")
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
