MODE.name = "as"

local MODE = MODE

local teams = {
	[0] = {
		objective = "No mercy. Track them down.",
		name = "the Active Threat",
		color1 = Color(200, 40, 40),
		color2 = Color(200, 40, 40)
	},
	[1] = {
		objective = "Run. Hide. Make it out alive.",
		name = "a Civilian",
		color1 = Color(40, 160, 40),
		color2 = Color(40, 160, 40)
	},
}

local song
local songfade = 0
local swatSirensPlayed = false

surface.CreateFont("UnconsciousHint", {
	font = "Bahnschrift",
	size = 16,
	weight = 400,
	antialias = true
})

net.Receive("as_start", function()
	surface.PlaySound("as/zbattle/activestart.ogg")
	zb.RemoveFade()

	timer.Simple(3, function()
		sound.PlayFile("sound/as/zbattle/theyouthinmyblood.mp3", "mono noblock", function(station)
			if IsValid(station) then
				station:SetVolume(0.6)
				station:Play()
				song = station
				songfade = 1
			end
		end)
	end)
end)

net.Receive("as_swat_spawn", function()
	if not swatSirensPlayed then
		surface.PlaySound("snd_jack_hmcd_policesiren.wav")
		swatSirensPlayed = true
	end
end)

function MODE:RenderScreenspaceEffects()
	if zb.ROUND_START + 7.5 < CurTime() then return end
	local fade = math.Clamp(zb.ROUND_START + 7.5 - CurTime(), 0, 1)

	surface.SetDrawColor(0, 0, 0, 255 * fade)
	surface.DrawRect(-1, -1, ScrW() + 1, ScrH() + 1)
end

local posadd = 0
local posaddSWAT = 0
local shooterWaitHintAlpha = 0

function MODE:HUDPaint()
	local sw, sh = ScrW(), ScrH()
	local startTime = zb.ROUND_START or CurTime()
	local shooterSpawnTime = startTime + 55
	local swatArrivalTime = (zb.ROUND_START or startTime) + 300

	local ply = LocalPlayer()
	local waitingShooter = IsValid(ply) and ply:GetNWBool("AS_WaitingShooter", false)
	if waitingShooter then
		surface.SetDrawColor(0, 0, 0, 255)
		surface.DrawRect(0, 0, sw, sh)
	end

	-- opens after the intro text is gone
	if waitingShooter and CurTime() >= startTime + 8.5 and CurTime() < shooterSpawnTime then
		self.OpenShooterLoadout()
	end

	local hintTarget = (waitingShooter and CurTime() >= startTime + 8.5) and 1 or 0
	shooterWaitHintAlpha = math.Approach(shooterWaitHintAlpha, hintTarget, FrameTime() * 2)
	if shooterWaitHintAlpha > 0 and not IsValid(AS_LoadoutMenu) then
		local a = 160 * shooterWaitHintAlpha
		draw.SimpleText("You will spawn in after the countdown.", "UnconsciousHint", sw / 2, sh / 2 - 10, Color(200, 200, 200, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Drink water while you wait.", "UnconsciousHint", sw / 2, sh / 2 + 10, Color(200, 200, 200, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if shooterSpawnTime > CurTime() and not IsValid(AS_LoadoutMenu) then
		posadd = Lerp(FrameTime() * 5, posadd or 0, startTime + 7.3 < CurTime() and 0 or -sw * 0.4)

		local timeLeft = shooterSpawnTime - CurTime()
		local text = "The Shooter will arrive in: " .. string.FormattedTime(timeLeft, "%02i:%02i")

		draw.SimpleText(text, "ZB_HomicideMedium", sw * 0.02 + posadd, sh * 0.95, Color(0, 0, 0), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local pulse = (math.sin(CurTime() * 3) + 1) / 2
		local col = Color(255 * pulse, 0, 0)
		draw.SimpleText(text, "ZB_HomicideMedium", (sw * 0.02) - 2 + posadd, (sh * 0.95) - 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if IsValid(song) then
		if CurTime() >= shooterSpawnTime then
			songfade = Lerp(0.01, songfade, 0)
			song:SetVolume(songfade)

			if songfade <= 0.01 then
				song:Stop()
				song = nil
			end
		else
			song:SetVolume(songfade)
		end
	end

	local timeBeforeSWAT = swatArrivalTime - CurTime()
	if timeBeforeSWAT > 0 and CurTime() >= shooterSpawnTime then
		posaddSWAT = Lerp(FrameTime() * 5, posaddSWAT or -sw * 0.4, shooterSpawnTime + 0.5 < CurTime() and 0 or -sw * 0.4)

		local text = "The SWAT Team will arrive in: " .. string.FormattedTime(timeBeforeSWAT, "%02i:%02i")
		local s = math.sin(CurTime() * 3)
		local col = Color(255 * -s, 25, 255 * s)

		draw.SimpleText(text, "ZB_HomicideMedium", sw * 0.02 + posaddSWAT, sh * 0.95, Color(0, 0, 0), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(text, "ZB_HomicideMedium", (sw * 0.02) - 2 + posaddSWAT, (sh * 0.95) - 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if not IsValid(ply) then return end

	local isShooter = ply:Team() == 0
	if not ply:Alive() and not isShooter then return end

	local showStartIntro = CurTime() < startTime + 8.5

	if showStartIntro then
		zb.RemoveFade()

		local fade = math.Clamp(startTime + 8 - CurTime(), 0, 1)
		local teamId = ply:Team()
		local teamData = teams[teamId]
		if teamData then
			zb.DrawRoleCard({
				Layout = "ZB_RoleHalf",
				Mode = "ZBattle | Active Threat Response",
				Role = teamData.name,
				Color = teamData.color1,
				Goal = teamData.objective,
				Fade = fade,
			})
		end
	end

end
