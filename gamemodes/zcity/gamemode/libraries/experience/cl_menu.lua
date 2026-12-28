--
zb = zb or {}

zb.Experience = zb.Experience or {}


local EXP = zb.Experience

EXP.OpenedMenu = EXP.OpenedMenu or nil

--local function BG()
--    
--end
local gradient_u = Material("vgui/gradient-u")

local blurMat = Material("pp/blurscreen")
local Dynamic = 0

BlurBackground = hg.DrawBlur

local function PaintFrame(self,w,h)
	BlurBackground(self)
    surface.SetDrawColor(155, 0, 0, 155)
    surface.SetMaterial(gradient_u)
    surface.DrawTexturedRect( 0, 0, w, h )

	surface.SetDrawColor( 255, 0, 0, 128)
    surface.DrawOutlinedRect( 0, 0, w, h, 2.5 )
end

function EXP.Menu( ply )
    if IsValid(EXP.OpenedMenu) then
        EXP.OpenedMenu:Remove()
        EXP.OpenedMenu = nil
    end

    EXP.OpenedMenu = vgui.Create( "ZFrame" )
    EXP.OpenedMenu:SetSize( ScrW()*0.2, ScrH()*0.5 )
    EXP.OpenedMenu:Center()
    EXP.OpenedMenu:MakePopup()
    EXP.OpenedMenu:SetTitle("Medal")

    EXP.OpenedMenu.Medal = vgui.Create( "ZB_ExpPanel", EXP.OpenedMenu )
    local ExpPanel = EXP.OpenedMenu.Medal
    ExpPanel:Dock( FILL )
    ExpPanel:SetPlayer( ply )

    function EXP.OpenedMenu:Paint( w,h )
        PaintFrame(self,w,h)
    end
end

function EXP.OpenMenu( ply )
    net.Start("zb_xp_get")
        net.WriteEntity( ply )
    net.SendToServer()
end

EXP.OpenedAccount = EXP.OpenedAccount or nil
local needCallback = false
-- looks the same as when you get an achievement
net.Receive("zb_level_up",function()
    local level = net.ReadUInt(16)
    local bands = zb.Experience.Bands

    table.insert(hg.achievements.NewAchievements, 1, {
        time = CurTime() + 7.5,
        title = "Level up!",
        name = "Level " .. level,
        mat = bands[math.max(#bands - level + 1, 1)].icon,
    })
    surface.PlaySound("homigrad/vgui/achievement_earned.wav")
end)

net.Receive("zb_xp_get",function()
    local ply = net.ReadEntity()
    ply.skill = net.ReadFloat()
    ply.exp = net.ReadInt(32)
    --print(ply.exp,ply.skill)
    if needCallback then
        if IsValid(EXP.OpenedAccount) then
            EXP.OpenedAccount:Remove()
            EXP.OpenedAccount = nil
        end
        
        EXP.OpenedAccount = vgui.Create("ZB_AccountFrame")
        local AcMenu = EXP.OpenedAccount
        AcMenu:MakePopup()
        AcMenu:SetPlayer( ply )
        AcMenu:SetTitle( "" )
        needCallback = false
    end
end)

function EXP.AccountMenu( ply )
    needCallback = true
    EXP.OpenMenu( ply )
end