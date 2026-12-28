MODE.name = "hl2dm"

local MODE = MODE

net.Receive("hl2dm_start",function()
    surface.PlaySound("hl2mode1.wav")
	zb.RemoveFade()
	hg.DynaMusic:Start( "hl_coop" )
end)

local teams = {
	[0] = {
		objective = "Kill all combines and survive.",
		name = "a Rebel",
		name_refugee = "the Refugee",
		color1 = Color(230,100,5),
		color2 = Color(210,80,0),
		color3 = Color(25, 110, 25),
        color4 = Color(5, 90, 5),
		color_subrole = Color(180, 15, 15),
	},
	[1] = {
        objective = "Destroy all rebel forces.",
        name = "a Combine Soldier",
        name_elite = "the Elite Combine Soldier",
        name_shotgunner = "the Combine Shotgunner",
        color1 = Color(0, 200, 220), -- самый
        color2 = Color(0, 180, 200),
        color3 = Color(180, 15, 15),
		color4 = Color(160, 0, 0),
        color5 = Color(190, 185, 185),
		color6 = Color(170, 175, 175),
	},
}

function MODE:RenderScreenspaceEffects()
    if zb.ROUND_START + 7.5 < CurTime() then return end
    local fade = math.Clamp(zb.ROUND_START + 7.5 - CurTime(),0,1)

    surface.SetDrawColor(0,0,0,255 * fade)
    surface.DrawRect(-1,-1,ScrW() + 1,ScrH() + 1)
end

--// Ну вроде сделал его чуточку читаемым 
function MODE:HUDPaint()
    if zb.ROUND_START + 8.5 < CurTime() then return end
     
    if not lply:Alive() then return end
    zb.RemoveFade()

    local fade = math.Clamp(zb.ROUND_START + 8 - CurTime(), 0, 1)
    local team_id = lply:Team()
    local role = lply:GetNWString("PlayerRole")
    local team_data = teams[team_id]

	zb.DrawRoleCard({
		Layout = "ZB_RoleHalf",
		Mode = "ZBattle | Half-Life 2 Deathmatch",
		Role = team_data.name,
		Sub = role != "" and !string.find(team_data.name, role, 1, true) and role or nil, -- like Elite or Medic
		Color = team_data.color1,
		Goal = team_data.objective,
		Fade = fade,
	})
end

hook.Add("radialOptions", "CMB_Airstrike", function()
     
	local org = lply.organism
	
    if lply:GetNWString("PlayerRole") == "Elite" and not org.otrub then -- that's a feature apparently
		local tbl = {
			function()
				net.Start("ZB_RequestAirStrike") 
				net.SendToServer()
			end,
			"Request Airstrike"
		}
		hg.radialOptions[#hg.radialOptions + 1] = tbl
    end
end)

function MODE:RoundStart()
    if IsValid(hmcdEndMenu) then
        hmcdEndMenu:Remove()
        hmcdEndMenu = nil
    end
end
