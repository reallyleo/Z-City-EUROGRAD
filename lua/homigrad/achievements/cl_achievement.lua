hg.achievements = hg.achievements or {}
hg.achievements.achievements_data = hg.achievements.achievements_data or {}
hg.achievements.achievements_data.player_achievements = hg.achievements.achievements_data.player_achievements or {}
hg.achievements.achievements_data.created_achevements = {}

hg.achievements.MenuPanel = hg.achievements.MenuPanel or nil

concommand.Add("hg_achievements",function()
    --hg.DrawAchievmentsMenu() doesn't work as for 15.02.2026 | from bogler with love 🥴
    print('use esc menu')
end)

BlurBackground = BlurBackground or hg.DrawBlur
local gradient_u = Material("vgui/gradient-u")
gradient_r = Material("vgui/gradient-r")

local clr_main = Color(0, 100, 255)
local clr_tile = Color(30, 32, 42, 235)
local clr_done = Color(0, 45, 115, 235)
local clr_line = Color(80, 80, 100)
local clr_dim = Color(165, 165, 175)
local clr_bar = Color(15, 15, 22, 235)
local star = Material("homigrad/vgui/models/star.png")

local function S(num)
    return math.Round(num * math.min(ScrH() / 900, ScrW() / 1300))
end

local function drawIcon(img, x, y, size, alpha)
    local mat = isstring(img) and Material(img) or img
    if not mat or mat:IsError() then mat = star end

    local w, h = math.max(mat:Width(), 1), math.max(mat:Height(), 1)
    local scale = size / math.max(w, h)
    w, h = w * scale, h * scale

    surface.SetDrawColor(255, 255, 255, alpha or 255)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(x + (size - w) / 2, y + (size - h) / 2, w, h)
end

-- smaller font if its too long
local function fitText(text, w)
    surface.SetFont("ZCity_Tiny")

    return surface.GetTextSize(text) <= w and "ZCity_Tiny" or "ZCity_SuperTiny"
end

local function getValue(ach)
    local mine = hg.achievements.GetLocalAchievements() or {}
    local value = mine[ach.key] and mine[ach.key].value or ach.start_value

    return math.Clamp(value, 0, ach.needed_value), value >= ach.needed_value
end

local function createTile(parent, ach, x, y, w, h)
    local tile = vgui.Create("DPanel", parent)
    tile:SetPos(x, y)
    tile:SetSize(w, h)

    ach.mat = ach.mat or Material(ach.img)

    local size = h - S(24)
    local text_x = size + S(28)

    function tile:Paint(w, h)
        local value, done = getValue(ach)
        local secret = ach.secret and not done
        local count = ach.showpercent and not done
        local name = secret and "Secret" or ach.name
        local right = done and "Done" or count and value .. " / " .. ach.needed_value

        self.HoverLerp = LerpFT(0.2, self.HoverLerp or 0, self:IsHovered() and 1 or 0)

        surface.SetDrawColor(done and clr_done or clr_tile)
        surface.DrawRect(0, 0, w, h)

        if secret then
            draw.SimpleText("?", "ZCity_Small", S(12) + size / 2, h / 2, clr_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            drawIcon(ach.mat, S(12), S(12), size, done and 255 or 160)
        end

        local text_w = w - text_x - S(12)

        if right then
            draw.SimpleText(right, "ZCity_SuperTiny", w - S(12), h * 0.32, done and color_white or clr_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            text_w = text_w - S(80)
        end

        draw.SimpleText(name, fitText(name, text_w), text_x, h * 0.32, done and color_white or clr_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(secret and "Find it out yourself." or ach.description, "ZCity_SuperTiny", text_x, h * 0.64, clr_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if count then
            local bar_w = w - text_x - S(12)

            surface.SetDrawColor(clr_bar)
            surface.DrawRect(text_x, h - S(12), bar_w, S(4))
            surface.SetDrawColor(clr_main)
            surface.DrawRect(text_x, h - S(12), bar_w * value / ach.needed_value, S(4))
        end

        surface.SetDrawColor(clr_line:Lerp(clr_main, done and 1 or self.HoverLerp))
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    return tile
end

function hg.DrawAchievmentsMenu(ParentPanel)
    hg.achievements.LoadAchievements()

    if IsValid(hg.achievements.MenuPanel) then
        hg.achievements.MenuPanel:Remove()
        hg.achievements.MenuPanel = nil
    end

    ParentPanel:SetAlpha(0)
    ParentPanel.Paint = function(self,w,h)
        surface.SetDrawColor(28,28,28,255)
        surface.DrawRect(0, 0, w, h)

        surface.SetDrawColor(107, 107, 107,20)
        for i = 1, (ybars + 1) do
            surface.DrawRect((sw / ybars) * i - (CurTime() * 30 % (sw / ybars)), 0, ScreenScale(1), sh)
        end

        for i = 1, (xbars + 1) do
            surface.DrawRect(0, (sh / xbars) * (i - 1) + (CurTime() * 30 % (sh / xbars)), sw, ScreenScale(1))
        end

        local border_size = ScreenScale(2)

        surface.SetDrawColor(0, 0, 0)
        surface.SetMaterial(gradient_l)
        surface.DrawTexturedRect(0, 0, border_size, sh)
    end
    ParentPanel:AlphaTo(255,0.15,0)

    local w = math.min(ParentPanel:GetWide() - S(60), S(1040))
    local h = ParentPanel:GetTall() - S(100)
    local top = S(84)

    local frame = vgui.Create("DPanel", ParentPanel)
    frame:SetSize(w, h)
    frame:SetPos((ParentPanel:GetWide() - w) / 2, S(50))

    hg.achievements.MenuPanel = frame

    frame.Paint = function(self, w, h)
        local done, total = 0, 0

        for _, ach in pairs(hg.achievements.achievements_data.created_achevements) do
            local _, have = getValue(ach)

            total = total + 1
            if have then done = done + 1 end
        end

        draw.SimpleText("ACHIEVEMENTS", "ZCity_Small", 0, S(28), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(done .. " / " .. total, "ZCity_Small", w, S(28), clr_main, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

        surface.SetDrawColor(clr_bar)
        surface.DrawRect(0, S(60), w, S(6))
        surface.SetDrawColor(clr_main)
        surface.DrawRect(0, S(60), w * done / math.max(total, 1), S(6))
    end

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:SetPos(0, top)
    scroll:SetSize(w, h - top)

    local sbar = scroll:GetVBar()
    sbar:SetWide(S(6))
    sbar:SetHideButtons(true)
    sbar.Paint = function(self, w, h)
        surface.SetDrawColor(clr_bar)
        surface.DrawRect(0, 0, w, h)
    end
    sbar.btnGrip.Paint = function(self, w, h)
        surface.SetDrawColor(clr_main)
        surface.DrawRect(0, 0, w, h)
    end

    function frame:UpdateValues()
        scroll:Clear()

        local gap = S(10)
        local tile_w, tile_h = math.floor((w - S(16) - gap) / 2), S(84)
        local i = 0

        for _, ach in SortedPairsByMemberValue(hg.achievements.achievements_data.created_achevements, "order") do
            createTile(scroll, ach, (i % 2) * (tile_w + gap), math.floor(i / 2) * (tile_h + gap), tile_w, tile_h)
            i = i + 1
        end
    end

    frame:UpdateValues()
end

local time_wait = 0
function hg.achievements.LoadAchievements()
    if time_wait > CurTime() then return end
    time_wait = CurTime() + 2

    net.Start("req_ach")
    net.SendToServer()
end

function hg.achievements.GetLocalAchievements()
    return hg.achievements.achievements_data.player_achievements[tostring(LocalPlayer():SteamID())]
end

net.Receive("req_ach",function()
    hg.achievements.achievements_data.created_achevements = net.ReadTable()
    hg.achievements.achievements_data.player_achievements[tostring(LocalPlayer():SteamID())] = net.ReadTable()
    
    if IsValid(hg.achievements.MenuPanel) then
        hg.achievements.MenuPanel:UpdateValues()
    end
end)

hg.achievements.NewAchievements = hg.achievements.NewAchievements or {}
local AchTable = hg.achievements.NewAchievements 
net.Receive("hg_NewAchievement",function()
    local Ach = {time = CurTime() + 7.5,name = net.ReadString(),img = net.ReadString()}
    table.insert(AchTable,1,Ach)
	surface.PlaySound("homigrad/vgui/achievement_earned.wav")
end)

hook.Add("HUDPaint","hg_NewAchievement", function()
    local h = S(64)

    for i = #AchTable, 1, -1 do
        if AchTable[i].time < CurTime() then table.remove(AchTable, i) end
    end

    for i, ach in ipairs(AchTable) do
        local font = "ZCity_Tiny"
        surface.SetFont(font)

        ach.mat = ach.mat or Material(ach.img)
        ach.Lerp = LerpFT(0.15, ach.Lerp or 0, math.min(ach.time - CurTime(), 1) * i)

        local w = surface.GetTextSize(ach.name) + h + S(24)
        local y = ScrH() - h * ach.Lerp

        -- the spectate addon has a text in the corner when youre dead
        if not LocalPlayer():Alive() then y = y - S(36) * math.min(ach.Lerp, 1) end

        surface.SetDrawColor(clr_done)
        surface.DrawRect(0, y, w, h)
        surface.SetDrawColor(clr_main)
        surface.DrawOutlinedRect(0, y, w, h, 2)

        drawIcon(ach.mat, S(8), y + S(8), h - S(16))
        draw.SimpleText(ach.title or "Achievement!", "ZCity_SuperTiny", h + S(8), y + h * 0.28, clr_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(ach.name, font, h + S(8), y + h * 0.65, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end)
