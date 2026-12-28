-- d1_trainstation_01 starts with the gman intro, hl2 made it for only one player
-- only the first player saw it, everybody else stood in a dark room for over a minute
if game.GetMap() ~= "d1_trainstation_01" then return end

local introdone = false
local maxtime = 120 -- if the train never starts

local function InCoop()
    local round = CurrentRound and CurrentRound()
    return round and round.name == "coop"
end

local function SomebodyPlays()
    for _, ply in player.Iterator() do
        if ply:Alive() then return true end
    end
    return false
end

-- out of the camera and no black screen
local function FreePlayers()
    for _, ply in player.Iterator() do
        if IsValid(ply:GetViewEntity()) and ply:GetViewEntity():GetClass() == "point_viewcontrol" then
            ply:SetViewEntity(ply)
        end

        ply:Freeze(false)
        ply:ScreenFade(SCREENFADE.PURGE, color_black, 0, 0)
    end
end

local function EndIntro()
    if introdone then return end
    introdone = true
    timer.Remove("coop_intro")

    for _, cam in ipairs(ents.FindByClass("point_viewcontrol")) do
        cam:Fire("Disable")
    end

    -- everybody who isnt in the train yet
    local train = ents.FindByName("intro_train_2")[1]
    if IsValid(train) then
        local pos = train:LocalToWorld(Vector(-233, 1, 47))

        for _, ply in player.Iterator() do
            if ply:Alive() and ply:GetPos():Distance(pos) > 500 then
                hg.FakeUp(ply, true, true)
                ply:SetPos(pos)
            end
        end
    end

    -- a few times, the map can still send a fade after this
    FreePlayers()
    for _, time in ipairs({0.2, 1, 3, 6}) do
        timer.Simple(time, function()
            if introdone then FreePlayers() end
        end)
    end
end

hook.Add("PostCleanupMap", "coop_intro", function()
    if not InCoop() then return end

    introdone = false
    FreePlayers()
    timer.Create("coop_intro", maxtime, 1, EndIntro)
end)

hook.Add("AcceptInput", "coop_intro", function(ent, input)
    if not IsValid(ent) then return end

    local class = ent:GetClass()
    if class ~= "point_viewcontrol" and class ~= "env_fade" and class ~= "point_teleport" and ent:GetName() ~= "logic_start_train" then return end
    if not InCoop() then return end

    input = string.lower(input)

    -- the map also starts the intro while everybody waits for the round
    if (class == "point_viewcontrol" and input == "enable" or class == "env_fade" and input == "fade") and not SomebodyPlays() then return true end

    if class == "point_viewcontrol" and input == "enable" then
        if introdone then return true end

        -- everybody watches the intro, not only the first player
        timer.Simple(0, function()
            if introdone or not IsValid(ent) then return end

            for _, ply in player.Iterator() do
                if ply:Alive() then ply:SetViewEntity(ent) end
            end
        end)
    elseif class == "point_teleport" and input == "teleport" and ent:GetInternalVariable("target") == "!player" then
        -- same here, it only takes the first player
        timer.Simple(0, function()
            if not IsValid(ent) then return end

            for _, ply in player.Iterator() do
                if ply:Alive() then ply:SetPos(ent:GetPos()) end
            end
        end)
    elseif ent:GetName() == "logic_start_train" and input == "trigger" then
        timer.Simple(0, EndIntro)
    end
end)
