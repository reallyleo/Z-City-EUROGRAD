if CLIENT then
    zb.availableModes = zb.availableModes or {}
    
    zb.RoundList = zb.RoundList or {}
    zb.nextround = zb.nextround or nil

    net.Receive("hg_admin_karma_settings", function()
        local act = net.ReadString()
        if act ~= "sync" then return end
        local maxK = tonumber(net.ReadFloat()) or 150
        local n = net.ReadUInt(16)
        local groups = {}
        for i = 1, n do
            local g = net.ReadString()
            local v = tonumber(net.ReadFloat()) or 150
            if g and g ~= "" then groups[g] = v end
        end
        local np = net.ReadUInt(16)
        local players = {}
        for i = 1, np do
            local s = net.ReadString()
            local v = tonumber(net.ReadFloat()) or 150
            if s and s ~= "" then players[s] = v end
        end
        zb.MaxKarma = maxK
        zb.GroupMaxKarma = groups
        zb.PlayerMaxKarma = players
    end)

    net.Receive("ZB_SendModesInfo", function()
        zb.availableModes = net.ReadTable()
    end)
    
    net.Receive("ZB_SendRoundList", function()
        zb.RoundList = net.ReadTable()
        zb.nextround = net.ReadString()
        table.insert(zb.RoundList, 1, zb.nextround)
        zb.nextround = nil
        zb.AlwaysMode = net.ReadString()
    end)
    
    net.Receive("ZB_NotifyRoundListChange", function()
        local playerName = net.ReadString()
        
        chat.AddText(Color(180, 180, 255), playerName, Color(255, 255, 255), " has modified the game mode queue")
        
        net.Start("ZB_RequestRoundList")
        net.SendToServer()
    end)

    hook.Add("InitPostEntity", "RequestModeData", function()
        if LocalPlayer():IsAdmin() then
            timer.Simple(2, function()
                net.Start("ZB_RequestRoundList")
                net.SendToServer()
            end)
        end
    end)
end
