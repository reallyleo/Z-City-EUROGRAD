local MODE = MODE

-- the traitors loadout menu but with the shooter stuff in it
local clr_warn = Color(230, 70, 70)
local PANEL = {}

PANEL.Title = "Shooter Loadout"

function PANEL:Init()
	self.Data = MODE
end

function PANEL:Paint(w, h)
	zb.PaintGrid(self, w, h)
	vgui.GetControlTable("HMCD_TraitorsLoadout").Paint(self, w, h)

	local time_left = math.max((zb.ROUND_START or 0) + 55 - CurTime(), 0)

	draw.SimpleText("You arrive in " .. string.FormattedTime(time_left, "%02i:%02i"), "ZCity_Small", w - zb.MenuScale(24), zb.MenuScale(42), time_left < 10 and clr_warn or color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

-- theres only 1 type here so no STD and SOE buttons
function PANEL:BuildTypes()
	self.Mode = "as"
	self.Category = MODE.LoadoutCategories[1]
end

function PANEL:Think()
	if(!LocalPlayer():GetNWBool("AS_WaitingShooter", false) or zb.CROUND != "as")then
		self:Remove()
	end
end

vgui.Register("AS_ShooterLoadout", PANEL, "HMCD_TraitorsLoadout")

function MODE.OpenShooterLoadout()
	if(IsValid(AS_LoadoutMenu))then return end

	local w, h = math.min(zb.MenuScale(1240), ScrW()), ScrH()
	local x = (ScrW() - w) / 2

	AS_LoadoutMenu = vgui.Create("AS_ShooterLoadout")
	AS_LoadoutMenu:SetSize(w, h)
	AS_LoadoutMenu:MakePopup()
	AS_LoadoutMenu:SetKeyboardInputEnabled(false) -- so you can still use the chat
	AS_LoadoutMenu:Build()

	AS_LoadoutMenu:SetPos(x, h)
	AS_LoadoutMenu:MoveTo(x, 0, 0.4, 0, 0.2)
	AS_LoadoutMenu:SetAlpha(0)
	AS_LoadoutMenu:AlphaTo(255, 0.2, 0.1)
end
