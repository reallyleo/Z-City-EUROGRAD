MODE.name = "tdm"

local MODE = MODE

net.Receive("tdm_start",function()
    surface.PlaySound("csgo_round.wav")
	zb.rtype = net.ReadString()
	hg.DynaMusic:Start( "swat4" )
	zb.RemoveFade()
end)

local teams = {
	[0] = {
		objective = "Kill the other team.",
		name = "a Terrorist",
		color1 = Color(190,0,0),
		color2 = Color(190,0,0)
	},
	[1] = {
		objective = "Kill the other team.",
		name = "a Counter Terrorist",
		color1 = Color(0,120,190),
		color2 = Color(0,120,190)
	},
}

hook.Add( "StartCommand", "TDM_DisallowMoveOrShoting", function( ply, mv )
	--; BLYAT NY NAXUA PISAT VSE V ODNY LINIY BLYAAA
	if zb.CROUND == "tdm" and (zb.ROUND_START or 0) + 20 > CurTime() then 
		mv:RemoveKey(IN_ATTACK)
		mv:RemoveKey(IN_ATTACK2)
		mv:RemoveKey(IN_FORWARD)
		mv:RemoveKey(IN_BACK)
		mv:RemoveKey(IN_MOVELEFT)
		mv:RemoveKey(IN_MOVERIGHT)
	end
end)

function MODE:RenderScreenspaceEffects()
    local StartTime = zb.ROUND_START or CurTime()
	if StartTime + 7.5 < CurTime() then return end
    local fade = math.Clamp(StartTime + 7.5 - CurTime(),0,1)

    surface.SetDrawColor(0,0,0,255 * fade)
    surface.DrawRect(-1,-1,ScrW() + 1,ScrH() + 1)
end

function MODE:DrawRole()
    local StartTime = zb.ROUND_START or CurTime()
    if StartTime + 8.5 < CurTime() then return end
	if not lply:Alive() then return end
	zb.RemoveFade()
    local fade = math.Clamp(StartTime + 8 - CurTime(),0,1)
	local team_ = lply:Team()
	zb.DrawRoleCard({
		Layout = "ZB_RoleTeam",
		Mode = "ZBattle | "..(self.PrintName or "Team Deathmatch"),
		Role = teams[team_].name,
		Color = teams[team_].color1,
		Goal = self.GetGoal and self:GetGoal(team_) or teams[team_].objective,
		Fade = fade,
	})
end

function MODE:HUDPaint()
	self:DrawRole() -- first so the timers are on top of it

    local StartTime = zb.ROUND_START or CurTime()
	self:AddHudPaint()
	if StartTime + 20 > CurTime() then
		draw.SimpleText( string.FormattedTime(StartTime + 20 - CurTime(), "%02i:%02i:%02i"	), "ZB_HomicideMedium", sw * 0.5, sh * 0.95, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText( "Press F3 to open buymenu", "ZB_HomicideMedium", sw * 0.5, sh * 0.9, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		local time = string.FormattedTime( math.max(StartTime + (zb.ROUND_TIME or 400) - CurTime(), 0), "%02i:%02i:%02i" )
		draw.SimpleText( time, "ZB_HomicideMedium", sw * 0.5, sh * 0.95, ColorObj, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function MODE:AddHudPaint()
end

function MODE:RoundStart()
    if IsValid(hmcdEndMenu) then
        hmcdEndMenu:Remove()
        hmcdEndMenu = nil
    end
end

local clr_main = Color(0, 100, 255)
local clr_tab = Color(15, 15, 22, 235)
local clr_panel = Color(20, 20, 28, 235)
local clr_dim = Color(165, 165, 175)
local clr_money = Color(110, 215, 125)
local clr_warn = Color(230, 70, 70)
local clr_extras = Color(255, 215, 0)

local S = zb.MenuScale
local click_sound = zb.MenuClick
local draw_icon = zb.DrawItemIcon

local slot_names = {
	["sight"] = "Sight",
	["barrel"] = "Muzzle",
	["underbarrel"] = "Laser",
	["grip"] = "Grip",
	["magwell"] = "Mag",
}

local function GetMoney()
	return LocalPlayer():GetNWInt("TDM_Money", 0)
end

local function GetTimeLeft()
	return (zb.ROUND_START or CurTime()) + MODE.BuyTime - CurTime()
end

-- cuts the text if its too long for the space
local function draw_text(text, font, x, y, clr, max_w, align)
	surface.SetFont(font)

	if(surface.GetTextSize(text) > max_w)then
		while(utf8.len(text) > 1 and surface.GetTextSize(text .. "...") > max_w)do
			text = utf8.sub(text, 1, utf8.len(text) - 1)
		end

		text = text .. "..."
	end

	draw.SimpleText(text, font, x, y, clr, align or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function send_buy(category, name, atts)
	net.Start("tdm_buyitem")
		net.WriteString(category)
		net.WriteString(name)
		net.WriteUInt(#atts, 3)

		for _, att in ipairs(atts) do
			net.WriteString(att)
		end
	net.SendToServer()
end

--\\Buy menu
local last_category = "Pistols"
local PANEL = {}

function PANEL:Init()
	self.Atts = {} -- what you picked for each gun
	self.Team = LocalPlayer():Team()
	self.RoundStart = zb.ROUND_START
	self.HasExtrasButton = true -- the quick buy addon from the workshop checks this, so you dont get 2 buttons
end

function PANEL:Paint(w, h)
	zb.PaintGrid(self, w, h)

	surface.SetDrawColor(clr_main)
	surface.DrawOutlinedRect(0, 0, w, h, 2)

	local y = S(30)
	local time_left = math.max(GetTimeLeft(), 0)

	draw.SimpleText("Buy Menu", "ZCity_Small", S(20), y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("$" .. GetMoney(), "ZCity_Small", w - S(70), y, clr_money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(string.FormattedTime(time_left, "%02i:%02i"), "ZCity_Small", w / 2, y, time_left < 10 and clr_warn or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:Think()
	local new_round = self.RoundStart != zb.ROUND_START or self.Team != LocalPlayer():Team()

	if(new_round or !LocalPlayer():Alive() or GetTimeLeft() <= 0 or !CurrentRound() or !CurrentRound().BuyItems)then
		self:Remove()
	end
end

function PANEL:AddTile(parent, x, y, w, h, delay)
	local tile = vgui.Create("ZB_MenuTile", parent)
	tile:SetPos(x, y)
	tile:SetSize(w, h)

	if(delay)then
		tile:Appear(delay)
	end

	return tile
end

function PANEL:AddScroll(parent, x, y, w, h)
	local scroll = vgui.Create("DScrollPanel", parent)
	scroll:SetPos(x, y)
	scroll:SetSize(w, h)

	local bar = scroll:GetVBar()
	bar:SetWide(S(6))
	bar:SetHideButtons(true)
	bar.Paint = function() end
	bar.btnGrip.Paint = function(_, bw, bh)
		surface.SetDrawColor(clr_main)
		surface.DrawRect(0, 0, bw, bh)
	end

	return scroll
end

-- the stuff your team can buy, cheap ones first
function PANEL:GetItems(category)
	local items = {}

	for name, item in pairs(MODE.BuyItems[category] or {}) do
		if(istable(item) and MODE.IsItemAvailable(item) and MODE.CanTeamBuy(item, LocalPlayer():Team()))then
			items[#items + 1] = {Name = name, Item = item, Class = item.ItemClass}
		end
	end

	table.sort(items, function(a, b)
		if(a.Item.Price == b.Item.Price)then return a.Name < b.Name end

		return a.Item.Price < b.Item.Price
	end)

	return items
end

function PANEL:Build()
	local w, h = self:GetSize()
	local margin, gap = S(20), S(8)
	local top, bottom = S(60), S(70)
	local left_w, right_w = S(170), S(320)
	local body_h = h - top - bottom

	local close = self:AddTile(self, w - S(50), S(14), S(32), S(32))
	close.ColorBG = clr_tab
	close.Title = "X"
	close.DoClick = function() self:Remove() end

	--=\\Categories
	local categories = {}

	for category in SortedPairsByMemberValue(MODE.BuyItems, "Priority") do
		if(#self:GetItems(category) > 0)then
			categories[#categories + 1] = category
		end
	end

	local tab_h = math.min(S(44), (body_h - S(4) * (#categories - 1)) / #categories)

	for i, category in ipairs(categories) do
		local tile = self:AddTile(self, margin, top + (i - 1) * (tab_h + S(4)), left_w, tab_h, 0.1 + i * 0.02)
		tile.ColorBG = clr_tab
		tile.Title = category
		tile.IsSelected = function() return self.Category == category end
		tile.DoClick = function()
			if(self.Category == category)then return end

			click_sound()
			self:OpenCategory(category)
		end
	end
	--=//

	self.Grid = self:AddScroll(self, margin + left_w + gap, top, w - margin * 2 - left_w - right_w - gap * 2, body_h)

	self.Details = vgui.Create("Panel", self)
	self.Details:SetPos(w - margin - right_w, top)
	self.Details:SetSize(right_w, body_h)
	self.Details.Paint = function(_, dw, dh)
		surface.SetDrawColor(clr_panel)
		surface.DrawRect(0, 0, dw, dh)
	end

	--=\\Quick buy
	local extras = self:AddTile(self, margin, h - S(58), w - margin * 2, S(42), 0.3)
	extras.PaintContent = function(this, tw, th)
		if((this.NextCheck or 0) < CurTime())then
			this.NextCheck = CurTime() + 0.2
			this.Price = 0
			this.Names = {}

			for _, info in ipairs(MODE.GetQuickBuy(LocalPlayer())) do
				this.Price = this.Price + MODE.BuyItems[info[1]][info[2]].Price
				this.Names[#this.Names + 1] = info[2]
			end
		end

		local empty = #this.Names == 0

		draw_text("Quick Buy Extras", "ZCity_Tiny", S(16), th / 2, empty and clr_dim or clr_extras, tw / 3)
		draw_text(empty and "You have everything" or table.concat(this.Names, ", "), "ZCity_SuperTiny", tw / 2, th / 2, clr_dim, tw * 0.45, TEXT_ALIGN_CENTER)

		if(!empty)then
			draw.SimpleText("$" .. this.Price, "ZCity_Tiny", tw - S(16), th / 2, this.Price > GetMoney() and clr_warn or clr_money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end
	extras.DoClick = function(this)
		click_sound()
		this.NextCheck = 0
		net.Start("tdm_quickbuy")
		net.SendToServer()
	end
	--=//

	self:OpenCategory(table.HasValue(categories, last_category) and last_category or categories[1], 0.15)
end

function PANEL:OpenCategory(category, delay)
	self.Category = category
	last_category = category

	self.Grid:Clear()
	self.Grid:GetVBar():SetScroll(0)

	local gap, columns = S(8), 3
	local tile_w = (self.Grid:GetWide() - S(12) - gap * (columns - 1)) / columns
	local tile_h = S(118)
	local items = self:GetItems(category)

	for i, info in ipairs(items) do
		local index = i - 1
		local tile = self:AddTile(self.Grid, (index % columns) * (tile_w + gap), math.floor(index / columns) * (tile_h + gap), tile_w, tile_h, (delay or 0) + math.min(index, 15) * 0.015)
		tile.IsSelected = function() return self.Selected and self.Selected.Name == info.Name end
		tile.PaintContent = function(this, tw, th, grow)
			local pad = S(10)
			local owned = MODE.HasItem(LocalPlayer(), info.Item)
			local can_buy = owned or info.Item.Price <= GetMoney()

			this.AvailableLerp = LerpFT(0.2, this.AvailableLerp or 1, can_buy and 1 or 0.35)

			local alpha = 255 * this.AvailableLerp
			local price = owned and "Owned" or "$" .. info.Item.Price

			draw_icon(info, pad - grow, pad - grow, tw - pad * 2 + grow * 2, th - S(46) + grow * 2, alpha)

			surface.SetFont("ZCity_SuperTiny")
			local price_w = surface.GetTextSize(price)

			draw_text(info.Name, "ZCity_SuperTiny", pad, th - S(18), ColorAlpha(color_white, alpha), tw - pad * 2 - price_w - S(6))
			draw.SimpleText(price, "ZCity_SuperTiny", tw - pad, th - S(18), ColorAlpha(owned and clr_dim or clr_money, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		tile.DoClick = function()
			if(self.Selected and self.Selected.Name == info.Name)then return end

			click_sound()
			self:Select(info)
		end
		tile.DoDoubleClick = function() self:BuySelected() end
	end

	self:Select(items[1])
end

-- the attachments you picked for the selected gun as a list
function PANEL:GetPicked()
	local atts = {}

	for _, group in ipairs(zb.GetGunAttachments(self.Selected.Class)) do
		local att = (self.Atts[self.Selected.Class] or {})[group.Slot]

		if(att)then
			atts[#atts + 1] = att
		end
	end

	return atts
end

function PANEL:BuySelected()
	local price, new_atts, owned = MODE.GetBuyPrice(LocalPlayer(), self.Selected.Item, self:GetPicked())

	if((owned and #new_atts == 0) or price > GetMoney())then
		surface.PlaySound("buttons/button10.wav")

		return
	end

	click_sound()
	send_buy(self.Category, self.Selected.Name, new_atts)
end

function PANEL:Select(info)
	local details = self.Details
	details:Clear()

	self.Selected = info
	if(!info)then return end

	local w, h = details:GetSize()
	local pad = S(14)
	local inner = w - pad * 2
	local is_gun = info.Item.Type == "Weapon"
	local ammo = is_gun and MODE.GetGunAmmo(info.Class) or {}
	local groups = is_gun and zb.GetGunAttachments(info.Class) or {}
	local caliber = ""

	if(is_gun)then
		local wep = weapons.Get(info.Class)
		caliber = wep.Primary and wep.Primary.Ammo or ""

		if(caliber == "none")then
			caliber = wep.Ammo or ""
		end
	end

	local top = vgui.Create("Panel", details)
	top:SetSize(w, S(170))
	top.Paint = function(_, tw)
		draw_icon(info, pad, S(12), inner, S(100))
		draw_text(info.Name, "ZCity_Tiny", tw / 2, S(130), color_white, inner, TEXT_ALIGN_CENTER)
		draw_text(caliber, "ZCity_SuperTiny", tw / 2, S(153), clr_dim, inner, TEXT_ALIGN_CENTER)
	end
	top:SetAlpha(0)
	top:AlphaTo(255, 0.15)

	--=\\Buy button
	local buy_h = S(46)
	local buy = self:AddTile(details, pad, h - pad - buy_h, inner, buy_h)
	buy.IsSelected = function() return true end
	buy.PaintContent = function(_, tw, th)
		local price, new_atts, owned = MODE.GetBuyPrice(LocalPlayer(), info.Item, self:GetPicked())
		local text = owned and (#new_atts > 0 and "Add attachments $" .. price or "Owned") or "Buy $" .. price

		draw.SimpleText(text, "ZCity_Tiny", tw / 2, th / 2, price > GetMoney() and clr_warn or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	buy.DoClick = function() self:BuySelected() end
	--=//

	--=\\Ammo
	local row_h = S(30)
	local y = h - pad - buy_h - S(10) - #ammo * (row_h + S(4))
	local ammo_y = y

	for i, name in ipairs(ammo) do
		local item = MODE.BuyItems["Ammo"][name]
		local tile = self:AddTile(details, pad, y + (i - 1) * (row_h + S(4)), inner, row_h)
		tile.ColorBG = clr_tab
		tile.PaintContent = function(_, tw, th)
			draw_text(name, "ZCity_SuperTiny", S(10), th / 2, color_white, tw * 0.75)
			draw.SimpleText("$" .. item.Price, "ZCity_SuperTiny", tw - S(10), th / 2, item.Price > GetMoney() and clr_warn or clr_money, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		tile.DoClick = function()
			click_sound()
			send_buy("Ammo", name, {})
		end
	end
	--=//

	if(#groups == 0)then return end

	--=\\Attachments
	local tabs_y = S(174)
	local tab_w = (inner - S(4) * (#groups - 1)) / #groups
	local grid_y = tabs_y + S(36)
	local grid = self:AddScroll(details, pad, grid_y, inner, ammo_y - grid_y - S(30))
	local hovered
	local open_slot

	self.Atts[info.Class] = self.Atts[info.Class] or {}
	local picked = self.Atts[info.Class]

	-- shows the name because the icons are kinda hard to tell apart
	local label = vgui.Create("Panel", details)
	label:SetPos(pad, ammo_y - S(28))
	label:SetSize(inner, S(22))
	label.Paint = function(_, lw, lh)
		local att = IsValid(hovered) and hovered:IsHovered() and hovered.Attachment or picked[open_slot]
		local text = att and string.Replace(hg.attachmentslaunguage[att] or att, "\"", "") or "$" .. MODE.AttachmentPrice .. " each"

		draw_text(text, "ZCity_SuperTiny", lw / 2, lh / 2, clr_dim, lw, TEXT_ALIGN_CENTER)
	end

	local function open(group)
		open_slot = group.Slot
		grid:Clear()

		local columns, gap = 4, S(4)
		local size = (inner - S(10) - gap * (columns - 1)) / columns

		for i, att in ipairs(group.Items) do
			local icon = {Icon = hg.attachmentsIcons[att]}
			local tile = self:AddTile(grid, ((i - 1) % columns) * (size + gap), math.floor((i - 1) / columns) * (size + gap), size, size, i * 0.01)
			tile.Attachment = att
			tile.IsSelected = function() return picked[group.Slot] == att end
			tile.PaintContent = function(_, tw, th, grow)
				draw_icon(icon, S(6) - grow, S(6) - grow, tw - S(12) + grow * 2, th - S(12) + grow * 2)
			end
			tile.OnCursorEntered = function(this) hovered = this end
			tile.DoClick = function()
				click_sound()
				picked[group.Slot] = picked[group.Slot] != att and att or nil
			end
		end
	end

	for i, group in ipairs(groups) do
		local tile = self:AddTile(details, pad + (i - 1) * (tab_w + S(4)), tabs_y, tab_w, S(30))
		tile.ColorBG = clr_tab
		tile.IsSelected = function() return open_slot == group.Slot end
		tile.PaintContent = function(_, tw, th)
			draw.SimpleText(slot_names[group.Slot], "ZCity_SuperTiny", tw / 2, th / 2, picked[group.Slot] and clr_extras or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		tile.DoClick = function()
			click_sound()
			open(group)
		end
	end

	open(groups[1])
	--=//
end

vgui.Register("ZB_BuyMenu", PANEL, "EditablePanel")
--//

net.Receive("tdm_open_buymenu", function()
	-- F3 again closes it
	if(IsValid(TDM_OpenedBuyMenu))then
		TDM_OpenedBuyMenu:Remove()

		return
	end

	if(!LocalPlayer():Alive() or GetTimeLeft() <= 0)then return end

	local w, h = math.min(S(1240), ScrW() * 0.96), S(800)
	local x, y = (ScrW() - w) / 2, (ScrH() - h) / 2

	TDM_OpenedBuyMenu = vgui.Create("ZB_BuyMenu")
	TDM_OpenedBuyMenu:SetSize(w, h)
	TDM_OpenedBuyMenu:MakePopup()
	TDM_OpenedBuyMenu:SetKeyboardInputEnabled(false) -- so F3 and chat still work
	TDM_OpenedBuyMenu:Build()

	-- same slide animation like the other menus
	TDM_OpenedBuyMenu:SetPos(x, ScrH())
	TDM_OpenedBuyMenu:MoveTo(x, y, 0.4, 0, 0.2)
	TDM_OpenedBuyMenu:SetAlpha(0)
	TDM_OpenedBuyMenu:AlphaTo(255, 0.2, 0.1)
end)
