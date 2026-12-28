-- items what player hides better, they take longer to find
hg.TraitorLoot = {
	["weapon_sogknife"] = 10,
	["weapon_buck200knife"] = 10,
	["weapon_hg_shuriken"] = 9,
	["weapon_p22"] = 9,
	["weapon_hg_razor"] = 9,
	["weapon_hg_fiberwire"] = 8,
	["weapon_traitor_ied"] = 8,
	["weapon_traitor_poison1"] = 7,
	["weapon_traitor_poison2"] = 6,
	["weapon_traitor_poison3"] = 5,
	["weapon_traitor_poison4"] = 5,
	["weapon_traitor_poison_consumable"] = 5,
	["weapon_hg_smokenade_tpik"] = 4,
	["weapon_hg_rgd_tpik"] = 3,
	["weapon_walkie_talkie"] = 2,
	["weapon_adrenaline"] = 1,
	["hg_flashlight"] = 1,
}

if SERVER then return end

--\\ Loot menu, server side is in sv_inventory.lua
    local clr_main = Color(0, 100, 255)
    local clr_bg = Color(12, 12, 16, 235)
    local clr_tile = Color(42, 44, 56, 235)
    local clr_empty = Color(15, 15, 22, 235)
    local clr_line = Color(80, 80, 100)
    local clr_dim = Color(165, 165, 175)
    local clr_warn = Color(230, 70, 70)

    local plyMenu
    local cooldown = 0

    local function S(num)
        return math.Round(num * ScrH() / 900)
    end

    local function PlayPouch(name)
        surface.PlaySound("arc9_eft_shared/generic_mag_pouch_" .. name .. math.random(7) .. ".ogg")
    end

    --\\ Item info
        local function GetName(tab, key, thing)
            if tab == "Ammo" then return game.GetAmmoName(key) or tostring(key) end
            if tab == "Armor" or tab == "Attachments" then return language.GetPhrase(thing) end

            if tab == "Equipment" then
                local Equip = Entity(thing)
                return IsValid(Equip) and language.GetPhrase(Equip.PrintName) or ""
            end

            local stored = weapons.Get(key) or scripted_ents.Get(key)
            return language.GetPhrase(stored and stored.PrintName or key)
        end

        -- some icons are materials, some are paths and the old ones are texture ids
        local function GetIcon(tab, key, thing)
            local icon

            if tab == "Weapons" then
                local stored = weapons.Get(key)
                local ent = !stored and scripted_ents.Get(key)

                icon = stored and (stored.WepSelectIcon2 or stored.WepSelectIcon) or ent and ent.IconOverride
            elseif tab == "Equipment" then
                icon = IsValid(Entity(thing)) and Entity(thing).IconOverride
            elseif tab == "Attachments" then
                icon = hg.attachmentsIcons[thing]
            elseif tab == "Armor" then
                icon = hg.armorIcons[thing]
            elseif tab == "Ammo" then
                local ent = hg.ammotypeshuy[GetName(tab, key)]
                ent = ent and scripted_ents.Get("ent_ammo_" .. ent.name)
                icon = ent and ent.IconOverride
            end

            if isstring(icon) then return icon != "" and Material(icon) or nil end

            return icon or nil
        end

        -- you can only wear 1 of each
        local function CanTake(tab, key)
            return tab != "Armor" or !LocalPlayer():GetNetVar("Armor", {})[key]
        end
    --//

    --\\ Drawing
        local function DrawIcon(icon, x, y, w, h, alpha)
            local iw, ih = 2, 1

            if isnumber(icon) then
                surface.SetTexture(icon)
            else
                if type(icon) != "IMaterial" or icon:IsError() then return end

                surface.SetMaterial(icon)
                iw, ih = math.max(icon:Width(), 1), math.max(icon:Height(), 1)
            end

            local scale = math.min(w / iw, h / ih)

            surface.SetDrawColor(255, 255, 255, alpha)
            surface.DrawTexturedRect(x + (w - iw * scale) / 2, y + (h - ih * scale) / 2, iw * scale, ih * scale)
        end

        local function DrawName(text, x, y, max_w, clr)
            surface.SetFont("ZCity_VerySuperTiny")

            if surface.GetTextSize(text) > max_w then
                while utf8.len(text) > 1 and surface.GetTextSize(text .. "...") > max_w do
                    text = utf8.sub(text, 1, utf8.len(text) - 1)
                end

                text = text .. "..."
            end

            draw.SimpleText(text, "ZCity_VerySuperTiny", x, y, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local function DrawItem(self, w, h, grow)
            local alpha = self.Dim and 90 or 255

            DrawIcon(self.Icon, S(8) - grow, S(6) - grow, w - S(16) + grow * 2, h - S(30) + grow * 2, alpha)
            DrawName(self.Name, w / 2, h - S(12), w - S(8), ColorAlpha(color_white, alpha))

            if self.Count then
                draw.SimpleText("x" .. self.Count, "ZCity_VerySuperTiny", w - S(5), S(10), clr_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    --//

    --\\ Item slot
        local SLOT = {}

        function SLOT:Init()
            self:SetText("")
            self.HoverLerp = 0
        end

        function SLOT:IsFound()
            return self.Ready <= CurTime()
        end

        function SLOT:Think()
            if self.Found or !self:IsFound() then return end
            self.Found = true
            self.FoundTime = CurTime()

            if self.Length > 0 then PlayPouch("in") end
        end

        function SLOT:Paint(w, h)
            local found = self:IsFound()
            self.HoverLerp = LerpFT(0.2, self.HoverLerp, found and self:IsHovered() and 1 or 0)

            surface.SetDrawColor(found and clr_tile or clr_empty)
            surface.DrawRect(0, 0, w, h)

            if found then
                self.Dim = !CanTake(self.Tab, self.Key)
                DrawItem(self, w, h, S(3) * self.HoverLerp)

                -- small flash when you find it
                local flash = self.Length > 0 and 1 - (CurTime() - (self.FoundTime or 0)) / 0.4 or 0
                if flash > 0 then
                    surface.SetDrawColor(0, 100, 255, 90 * flash)
                    surface.DrawRect(0, 0, w, h)
                end

                -- cooldown after you took something
                local wait = math.Clamp((cooldown - CurTime()) / 0.5, 0, 1)
                if wait > 0 then
                    surface.SetDrawColor(0, 0, 0, 120)
                    surface.DrawRect(0, 0, w, h * wait)
                end
            else
                local progress = math.Clamp(1 - (self.Ready - CurTime()) / self.Length, 0, 1)
                draw.SimpleText("?", "ZCity_Tiny", w / 2, h / 2 - S(4), ColorAlpha(clr_dim, progress > 0 and 255 or 90), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                if progress > 0 then
                    surface.SetDrawColor(clr_line)
                    surface.DrawRect(S(10), h - S(14), w - S(20), S(4))
                    surface.SetDrawColor(clr_main)
                    surface.DrawRect(S(10), h - S(14), (w - S(20)) * progress, S(4))
                end
            end

            surface.SetDrawColor(clr_line:Lerp(clr_main, self.HoverLerp))
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        function SLOT:OnCursorEntered()
            if self:IsFound() then PlayPouch("out") end
        end

        function SLOT:DoClick()
            if !self:IsFound() or cooldown > CurTime() then return end

            if !CanTake(self.Tab, self.Key) then
                plyMenu.WarnTime = CurTime() + 1.5
                surface.PlaySound("buttons/button10.wav")
                return
            end

            cooldown = CurTime() + 0.5
            PlayPouch("in")

            net.Start("ply_take_item")
                net.WriteString(self.Tab)
                net.WriteString(tostring(self.Key))
                net.WriteEntity(plyMenu.ent)
            net.SendToServer()

            self:Remove()
        end

        vgui.Register("HG_LootSlot", SLOT, "DButton")
    --//

    --\\ Menu
        local PANEL = {}

        function PANEL:Init()
            self.WarnTime = 0

            self.Close = vgui.Create("DButton", self)
            self.Close:SetText("")
            self.Close.DoClick = function() self:Remove() end
            self.Close.Paint = function(this, w, h)
                surface.SetDrawColor(clr_empty)
                surface.DrawRect(0, 0, w, h)
                surface.SetDrawColor(this:IsHovered() and clr_main or clr_line)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
                draw.SimpleText("X", "ZCity_SuperTiny", w / 2, h / 2, this:IsHovered() and color_white or clr_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        function PANEL:AddGrid(x, y, w, h)
            local scroll = vgui.Create("DScrollPanel", self)
            scroll:SetPos(x, y)
            scroll:SetSize(w, h)

            local bar = scroll:GetVBar()
            bar:SetWide(S(5))
            bar:SetHideButtons(true)
            bar.Paint = function() end
            bar.btnGrip.Paint = function(_, bw, bh)
                surface.SetDrawColor(clr_main)
                surface.DrawRect(0, 0, bw, bh)
            end

            local layout = vgui.Create("DIconLayout", scroll)
            layout:Dock(TOP)
            layout:SetSpaceX(S(6))
            layout:SetSpaceY(S(6))

            return layout
        end

        function PANEL:Build(ent, list)
            self.ent = ent
            self.isBody = ent:IsPlayer() or ent:IsRagdoll()
            self.Name = self.isBody and (ent:GetPlayerName() or string.NiceName(ent:GetClass())) .. "'s inventory" or "Container"
            self.Slots = {}
            self.EndTime = CurTime() + 1
            self.StartTime = CurTime()

            local w, h = self:GetSize()
            local pad, top = S(16), S(96)
            local slot_w, slot_h = S(104), S(84)
            local yours_w = slot_w * 2 + S(6) + S(10)

            self.YoursX = w - pad - yours_w
            self.Close:SetPos(w - S(44), S(12))
            self.Close:SetSize(S(30), S(30))

            local theirs = self:AddGrid(pad, top, self.YoursX - pad * 2, h - top - pad)

            local inv = ent:GetNetVar("Inventory", {})
            local Items = {
                ["Weapons"] = inv.Weapons,
                ["Ammo"] = inv.Ammo,
                ["Attachments"] = inv.Attachments,
                ["Armor"] = ent:GetNetVar("Armor"),
            }

            for _, info in ipairs(list) do
                local tab, key = info.tab, info.key
                local thing = tab == "Equipment" and key or Items[tab] and Items[tab][key]
                if thing == nil then continue end

                local slot = vgui.Create("HG_LootSlot", theirs)
                slot:SetSize(slot_w, slot_h)
                slot.Tab = tab
                slot.Key = key
                slot.Name = GetName(tab, key, thing)
                slot.Icon = GetIcon(tab, key, thing)
                slot.Count = tab == "Ammo" and thing or nil
                slot.Ready = CurTime() + info.ready
                slot.Length = info.length

                self.EndTime = math.max(self.EndTime, slot.Ready)
                self.Slots[#self.Slots + 1] = slot
            end

            self.Total = #self.Slots
            self.Yours = self:AddGrid(self.YoursX, top, yours_w, h - top - pad)
        end

        -- your own stuff, only to look at
        function PANEL:UpdateYours()
            local lply = LocalPlayer()
            local items = {}

            for _, wep in ipairs(lply:GetWeapons()) do
                if wep:GetClass() != "weapon_hands_sh" then items[#items + 1] = {"Weapons", wep:GetClass(), wep} end
            end

            for placement, armor in SortedPairs(lply:GetNetVar("Armor", {})) do
                items[#items + 1] = {"Armor", placement, armor}
            end

            for _, index in ipairs(lply:GetEquipments()) do
                items[#items + 1] = {"Equipment", index, index}
            end

            local id = ""
            for _, item in ipairs(items) do id = id .. item[1] .. tostring(item[2]) .. tostring(item[3]) end

            if self.YoursID == id then return end
            self.YoursID = id
            self.Yours:Clear()

            for _, item in ipairs(items) do
                local panel = vgui.Create("Panel", self.Yours)
                panel:SetSize(S(104), S(84))
                panel.Name = GetName(item[1], item[2], item[3])
                panel.Icon = GetIcon(item[1], item[2], item[3])
                panel.Paint = function(this, w, h)
                    surface.SetDrawColor(clr_empty)
                    surface.DrawRect(0, 0, w, h)
                    DrawItem(this, w, h, 0)
                    surface.SetDrawColor(clr_line)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)
                end
            end
        end

        function PANEL:Think()
            local lply = LocalPlayer()
            local ent = self.ent

            if !IsValid(ent) then self:Remove() return end
            if !lply:Alive() or (lply.organism and lply.organism.otrub) then self:Remove() return end
            if (ent:GetPos() - lply:GetPos()):LengthSqr() > 125 ^ 2 then self:Remove() return end
            if ent:IsPlayer() and !IsValid(ent.FakeRagdoll) then self:Remove() return end
            if input.IsKeyDown(KEY_R) and !IsValid(vgui.GetKeyboardFocus()) then self:Remove() return end

            if (self.NextUpdate or 0) < CurTime() then
                self.NextUpdate = CurTime() + 0.2
                self:UpdateYours()
            end
        end

        function PANEL:Paint(w, h)
            local pad = S(16)
            local searching = self.EndTime > CurTime()
            local left = 0

            for _, slot in ipairs(self.Slots) do
                if IsValid(slot) and !slot:IsFound() then left = left + 1 end
            end

            surface.SetDrawColor(clr_bg)
            surface.DrawRect(0, 0, w, h)

            local text = searching and "Searching " .. (self.Total > 0 and self.Total - left .. " / " .. self.Total or "") or self.Total == 0 and "Empty" or "Click to take"
            local warn = self.WarnTime > CurTime()

            draw.SimpleText(self.Name, "ZCity_Tiny", pad, S(27), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(warn and "You already wear one" or text, "ZCity_SuperTiny", w - S(56), S(27), warn and clr_warn or clr_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

            local progress = math.Clamp((CurTime() - self.StartTime) / (self.EndTime - self.StartTime), 0, 1)
            surface.SetDrawColor(clr_empty)
            surface.DrawRect(pad, S(52), w - pad * 2, S(5))
            surface.SetDrawColor(clr_main)
            surface.DrawRect(pad, S(52), (w - pad * 2) * progress, S(5))

            draw.SimpleText(self.isBody and "Theirs" or "Inside", "ZCity_VerySuperTiny", pad, S(78), clr_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Yours", "ZCity_VerySuperTiny", self.YoursX, S(78), clr_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            surface.SetDrawColor(clr_line)
            surface.DrawRect(self.YoursX - pad / 2, S(72), 1, h - S(72) - pad)

            surface.SetDrawColor(clr_main)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        -- so the server knows you stopped, what you found stays found
        function PANEL:OnRemove()
            if self.Replaced then return end

            net.Start("loot_close")
            net.SendToServer()
        end

        vgui.Register("HG_LootMenu", PANEL, "EditablePanel")
    --//

    net.Receive("should_open_inv", function()
        local ent = net.ReadEntity()
        local list = {}

        for i = 1, net.ReadUInt(8) do
            local tab, key = net.ReadString(), net.ReadString()

            list[i] = {
                tab = tab,
                key = (tab == "Weapons" or tab == "Armor") and key or tonumber(key),
                ready = net.ReadFloat(),
                length = net.ReadFloat(),
            }
        end

        if IsValid(plyMenu) then
            plyMenu.Replaced = true
            plyMenu:Remove()
        end

        if !IsValid(ent) then return end

        local w, h = math.min(S(820), ScrW() * 0.95), S(440)

        plyMenu = vgui.Create("HG_LootMenu")
        plyMenu:SetSize(w, h)
        plyMenu:SetPos((ScrW() - w) / 2, (ScrH() - h) / 2 + S(30))
        plyMenu:MakePopup()
        plyMenu:SetKeyboardInputEnabled(false)
        plyMenu:Build(ent, list)

        plyMenu:SetAlpha(0)
        plyMenu:AlphaTo(255, 0.15)
        plyMenu:MoveTo((ScrW() - w) / 2, (ScrH() - h) / 2, 0.2, 0, 0.3)
    end)
--//
