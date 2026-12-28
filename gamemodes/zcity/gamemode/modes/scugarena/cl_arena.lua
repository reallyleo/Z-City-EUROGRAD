MODE.name = "scugarena"

local MODE = MODE

local roundend = false

local snds = {
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/esigrazbvx/RW%2013%20-%20Action%20Scene.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/nhorqnrimw/RW%2043%20-%20Bio%20Engineering.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/mytihhgmqb/RW%2046%20-%20Lonesound.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/lpnpntddfm/RW%2042%20-%20Kayava.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/ksytiscxay/RW%2043%20-%20Albino.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/gwzlivihho/Threat%20-%20Chimney%20Canopy.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/hoizfhtpik/Threat%20-%20Farm%20Arrays.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/nrlhdzzkey/Threat%20-%20Garbage%20Wastes.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/neszrspvqq/Threat%20-%20Heavy%20Industrial.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/xlekgoehuo/Threat%20-%20Outskirts.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/sqnnxelsyr/Threat%20-%20Shoreline.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-gamerip-switch-ps4-windows-2017/opgbomraxz/Threat%20-%20Sky%20Islands.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-downpour-soundtrack-2023/bnibwqpmxd/10.%20Threat%20-%20Waterfront%20Complex.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-downpour-soundtrack-2023/zlemcmhgsb/16.%20Threat%20-%20Metropolis%20%28Day%29.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-downpour-soundtrack-2023/xcjyveuqgx/17.%20Threat%20-%20Metropolis%20%28Night%29.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-downpour-soundtrack-2023/tpekkwpwxt/23.%20Threat%20-%20Pipe%20Yard.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-downpour-soundtrack-2023/ciyrnpxhky/29.%20Threat%20-%20Outer%20Expanse.mp3",
	"https://eta.vgmtreasurechest.com/soundtracks/rain-world-downpour-soundtrack-2023/umipiratiq/41.%20Threat%20-%20Rubicon%20%28Unused%29.mp3",
}

-- threat music is in eurograd content 2, calm is always playing and combat comes on top of it when you fight
-- the links are only if you dont have the content
local music_path = "sound/eurograd/slug/"
local regions = {"cc", "gw", "hi", "lc", "lf", "lm", "si", "sl", "su", "vs"}
local music = {}
local threat, last_threat, next_check = 0, 0, 0

local function stopMusic()
	for _, station in pairs(music) do
		if IsValid(station) then station:Stop() end
	end

	music = {}
end

local function restartMusic()
	stopMusic()
	threat, last_threat = 0, 0

	local region = music_path .. "threat_" .. regions[math.random(#regions)]

	if file.Exists(region .. "_calm.ogg", "GAME") then
		if IsValid(dmmusic) then
			dmmusic:Stop()
			dmmusic = nil
		end

		local new = {}
		music = new

		for _, name in ipairs({"calm", "combat"}) do
			sound.PlayFile(region .. "_" .. name .. ".ogg", "noplay noblock", function(station, errID, err)
				if not IsValid(station) then print(errID, err) return end
				if music ~= new then station:Stop() return end -- another round has started already

				station:EnableLooping(true)
				station:SetVolume(0)
				new[name] = station
			end)
		end

		return
	end

	local snd = snds[math.random(#snds)]

	if IsValid(dmmusic) then
		dmmusic:Stop()
		dmmusic = nil
	end
	
	sound.PlayURL(snd, "mono noblock noplay", function(station, errID, err)
		if IsValid(station) then
			station:SetVolume(0.1)
			
			dmmusic = station
		else
			print(errID, err)
		end
	end)
end

-- you are fighting when you see someone close or get hurt
local function isFighting(ply)
	if not ply:Alive() then return false end

	local health = ply:Health()
	local hurt = health < (ply.scugLastHealth or health)
	ply.scugLastHealth = health

	if hurt then return true end

	local eye = ply:EyePos()

	for _, enemy in player.Iterator() do
		if enemy == ply or not enemy:Alive() or enemy:GetPos():DistToSqr(eye) > 1200 * 1200 then continue end
		if ply:GetAimVector():Dot((enemy:WorldSpaceCenter() - eye):GetNormalized()) < 0.5 then continue end

		local tr = util.TraceLine({start = eye, endpos = enemy:WorldSpaceCenter(), filter = {ply, enemy}, mask = MASK_OPAQUE})
		if not tr.Hit then return true end
	end

	return false
end

local function updateMusic(ply, volume)
	local calm, combat = music.calm, music.combat
	if not IsValid(calm) or not IsValid(combat) then return end

	if calm:GetState() ~= GMOD_CHANNEL_PLAYING then
		calm:Play()
		combat:Play()
	end

	if next_check < CurTime() then
		next_check = CurTime() + 0.25

		if isFighting(ply) then last_threat = CurTime() end
	end

	-- comes in fast and goes away slow
	local fighting = last_threat > 0 and last_threat + 8 > CurTime()
	threat = math.Approach(threat, fighting and 1 or 0, FrameTime() / (fighting and 0.7 or 5))

	calm:SetVolume(volume)
	combat:SetVolume(volume * threat)
end

-- mode was changed in the middle of the round
local in_arena = false

hook.Add("Think", "scugarena_stopmusic", function()
	if zb.CROUND == "scugarena" then
		in_arena = true
	elseif in_arena then
		in_arena = false
		stopMusic()
	end
end)

net.Receive("scugarena_start", function()
	roundend = false

	restartMusic()

	zb.RemoveFade()
	
    StartTime = CurTime()
	--surface.PlaySound("snd_jack_hmcd_deathmatch.mp3")

	if file.Exists(music_path .. "round_start.ogg", "GAME") then
		surface.PlaySound("eurograd/slug/round_start.ogg")
	end
end)

local slugcat = {
    objective = "Survive and eliminate others.",
    name = "Slugcat",
    color1 = Color(127,163,176)
}

function MODE:RenderScreenspaceEffects()
    if not zb.ROUND_START or zb.ROUND_START + 7.5 < CurTime() then return end
	
    local fade = math.Clamp(zb.ROUND_START + 7.5 - CurTime(),0,1)

    surface.SetDrawColor(0,0,0,255 * fade)
    surface.DrawRect(-1,-1,ScrW() + 1,ScrH() + 1)
end

function MODE:DrawRole()
	if not lply:Alive() then return end
    if zb.ROUND_START + 8.5 < CurTime() then return end
	zb.RemoveFade()
    local fade = math.Clamp(zb.ROUND_START + 8 - CurTime(),0,1)
    
	zb.DrawRoleCard({
		Layout = "ZB_RolePlain",
		Mode = "Slug Arena",
		Role = "a " .. slugcat.name,
		Color = slugcat.color1,
		Goal = slugcat.objective,
		Fade = fade,
	})
end

function MODE:HUDPaint()
	self:DrawRole() -- first so the timers are on top of it

	if zb.ROUND_START + 20 > CurTime() then
		draw.SimpleText( string.FormattedTime(zb.ROUND_START + 20 - CurTime(), "%02i:%02i:%02i"	), "ZB_HomicideMedium", sw * 0.5, sh * 0.75, Color(255,55,55), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		local ply = LocalPlayer()

		if next(music) then
			local vol = math.Clamp((CurTime() - (zb.ROUND_START + 20)) / 2, 0, 1)
			if roundend then
				vol = math.Clamp((roundend - CurTime() + 1) / 2, 0, 1)
			end
			if ply:Alive() and ply.organism and ply.organism.otrub then vol = vol * 0.1 end

			updateMusic(ply, vol * GetConVar("snd_musicvolume"):GetFloat())
		end

		if IsValid(dmmusic) then
			if dmmusic:GetTime() >= (dmmusic:GetLength() - 1) then
				restartMusic()

				return
			end

			if dmmusic:GetState() != GMOD_CHANNEL_PLAYING then
				dmmusic:Play()
				
				return
			end

			local vol = math.Clamp((CurTime() - (zb.ROUND_START + 22)),0.1, ply:Alive() and ply.organism.otrub and 0.1 or 1)
			if roundend then
				vol =  math.Clamp((roundend - CurTime() + 1) / 2,0, ply:Alive() and ply.organism.otrub and 0 or 1)
			end
			local musicVolume = GetConVar("snd_musicvolume"):GetFloat()
			dmmusic:SetVolume(vol*musicVolume)
		end
	end
end


net.Receive("scugarena_end", function()
	roundend = CurTime()
end)

function MODE:RoundStart()
    if IsValid(hmcdEndMenu) then
        hmcdEndMenu:Remove()
        hmcdEndMenu = nil
    end
end
