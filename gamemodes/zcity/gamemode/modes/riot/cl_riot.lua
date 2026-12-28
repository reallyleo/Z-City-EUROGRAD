MODE.name = "riot"

local MODE = MODE

net.Receive("riot_start", function()
    if RiotSound then
        RiotSound:Stop()
        RiotSound = nil
    end

    sound.PlayFile("sound/zbattle/riot.wav", "noplay", function(station)
        if IsValid(station) then
            station:SetVolume(6) 
            station:Play()
            RiotSound = station
        end
    end)

    zb.RemoveFade()
end)


local teams = {
	[0] = {
		objective = "Take down the police.",
		name = "a Rioter",
		color1 = Color(190,0,0),
		color2 = Color(190,0,0)
	},
	[1] = {
		objective = "Stop the rioters.",
		name = "a Police Officer",
		color1 = Color(0,120,190),
		color2 = Color(0,120,190)
	},
}

function MODE:RenderScreenspaceEffects()
    if zb.ROUND_START + 7.5 < CurTime() then return end
    local fade = math.Clamp(zb.ROUND_START + 7.5 - CurTime(),0,1)

    surface.SetDrawColor(0,0,0,255 * fade)
    surface.DrawRect(-1,-1,ScrW() + 1,ScrH() + 1)
end

function MODE:HUDPaint()
    if zb.ROUND_START + 8.5 < CurTime() then return end
	 
	if not lply:Alive() then return end
	zb.RemoveFade()
    local fade = math.Clamp(zb.ROUND_START + 8 - CurTime(),0,1)
	local team_ = lply:Team()
	zb.DrawRoleCard({
		Layout = "ZB_RoleTeam",
		Mode = "Homicide | Riot",
		Role = teams[team_].name,
		Color = teams[team_].color1,
		Goal = teams[team_].objective,
		Fade = fade,
	})
end

function MODE:RoundStart()
    if IsValid(hmcdEndMenu) then
        hmcdEndMenu:Remove()
        hmcdEndMenu = nil
    end
end
