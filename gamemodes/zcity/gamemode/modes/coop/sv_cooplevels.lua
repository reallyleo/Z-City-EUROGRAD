-- fixes for the hl2 levels, they were made for only one player
-- level order, doors and story npcs are from lambda: https://github.com/GMLambda/Lambda
-- MIT License, Copyright (c) 2017 Zeh Matt
-- Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
-- The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

local map = string.lower(game.GetMap())

local function InCoop()
    local round = CurrentRound and CurrentRound()
    return round and round.name == "coop"
end

--\\ level order
    -- d1_town_02 and d2_coast_07 are in here two times, you come back to them
    local levels = {
        "d1_trainstation_01", "d1_trainstation_02", "d1_trainstation_03", "d1_trainstation_04", "d1_trainstation_05", "d1_trainstation_06",
        "d1_canals_01", "d1_canals_01a", "d1_canals_02", "d1_canals_03", "d1_canals_05", "d1_canals_06", "d1_canals_07", "d1_canals_08",
        "d1_canals_09", "d1_canals_10", "d1_canals_11", "d1_canals_12", "d1_canals_13", "d1_eli_01", "d1_eli_02",
        "d1_town_01", "d1_town_01a", "d1_town_02", "d1_town_03", "d1_town_02", "d1_town_02a", "d1_town_04", "d1_town_05",
        "d2_coast_01", "d2_coast_03", "d2_coast_04", "d2_coast_05", "d2_coast_07", "d2_coast_08", "d2_coast_07", "d2_coast_09",
        "d2_coast_10", "d2_coast_11", "d2_coast_12", "d2_prison_01", "d2_prison_02", "d2_prison_03", "d2_prison_04", "d2_prison_05",
        "d2_prison_06", "d2_prison_07", "d2_prison_08", "d3_c17_01", "d3_c17_02", "d3_c17_03", "d3_c17_04", "d3_c17_05", "d3_c17_06a",
        "d3_c17_06b", "d3_c17_07", "d3_c17_08", "d3_c17_09", "d3_c17_10a", "d3_c17_10b", "d3_c17_11", "d3_c17_12", "d3_c17_12b",
        "d3_c17_13", "d3_citadel_01", "d3_citadel_02", "d3_citadel_03", "d3_citadel_04", "d3_citadel_05", "d3_breen_01",
    }

    -- where you come in when you visit the level the second time
    local secondspawn = {
        ["d1_town_02"] = Vector(-3764, -333, -3327),
        ["d2_coast_07"] = Vector(3304, 5263, 1537),
    }

    -- both exits of this level go to the same map, only one is the right one
    local rightexit = {
        ["d1_town_03"] = "d1_town_03_02",
    }

    local savefile = "coop_persistence/last_level.json"

    -- the level before this one, only when we really came from there
    local function LastLevel()
        local data = util.JSONToTable(file.Read(savefile, "DATA") or "")
        if data and data.to == map then return data.from end
    end

    local function FindLevel()
        local last = LastLevel()
        local first

        for i, name in ipairs(levels) do
            if name == map then
                if last and levels[i - 1] == last then return i, first ~= nil end
                first = first or i
            end
        end

        return first, false
    end

    local level, secondvisit = FindLevel()
    local nextlevel = level and levels[level + 1]

    if not LastLevel() then file.Delete(savefile) end

    hook.Add("ShutDown", "coop_levels", function()
        if not hg.MapCompleted or not hg.NextMap or hg.NextMap == "" then return end
        file.CreateDir("coop_persistence")
        file.Write(savefile, util.TableToJSON({from = map, to = string.lower(hg.NextMap)}))
    end)

    hook.Add("EntityKeyValue", "coop_levels", function(ent, key, value)
        if ent:GetClass() == "trigger_changelevel" and string.lower(key) == "landmark" then
            ent.landmark = string.lower(value)
        end
    end)

    local function FindExit()
        local best, bestdist
        local start = ents.FindByClass("info_player_start")[1]
        local startpos = secondvisit and secondspawn[map] or IsValid(start) and start:GetPos() or Vector(0, 0, 0)

        for _, ent in ipairs(ents.FindByClass("trigger_changelevel")) do
            if string.lower(ent.map or "") == nextlevel then
                if rightexit[map] and ent.landmark == rightexit[map] then return ent end

                local dist = ent:WorldSpaceCenter():Distance(startpos)
                if not best or dist > bestdist then
                    best, bestdist = ent, dist
                end
            end
        end

        return best
    end

    local function FixExit()
        if not nextlevel then return end

        local exit = FindExit()
        if not IsValid(exit) then
            print("[COOP] No exit to " .. nextlevel .. " found, using the old way")
            return
        end

        for _, ent in ipairs(ents.FindByClass("coop_mapend")) do
            ent:Remove()
        end

        local min, max = exit:WorldSpaceAABB()
        local new = ents.Create("coop_mapend")
        new:SetPos((min + max) / 2)
        new.min = min
        new.max = max
        new.map = nextlevel
        new:Spawn()
        new:Activate()

        print("[COOP] Next level is: " .. nextlevel)
    end

    -- some levels end from the map itself and not from touching the exit
    local function FinishLevel()
        if hg.MapCompleted then return end

        for _, ply in player.Iterator() do
            if ply:Alive() then
                if IsValid(ply:GetVehicle()) then ply:ExitVehicle() end
                if hg.CoopPersistence then hg.CoopPersistence.SavePlayerData(ply) end
                ply:KillSilent()
            end
        end

        hg.MapCompleted = true
        hg.NextMap = nextlevel
    end
--//

--\\ doors and invisible walls
    -- these close behind the first player and lock everybody else out
    local doors = {
        ["d1_trainstation_01"] = {
            ["train_door_2_counter"] = {"add"},
            ["razortrain_gate_cop_2"] = {"setpolicegoal"},
            ["cage_playerclip"] = {"enable"},
            ["cage_door_counter"] = {"add"},
            ["logic_kill_citizens"] = {"trigger"},
            ["storage_room_door"] = {"close", "lock"},
            ["barney_room_blocker_2"] = {"enable"},
            ["barney_hallway_clip"] = {"enable"},
        },
        ["d1_trainstation_04"] = {["door_inside_secret"] = {"close", "lock"}},
        ["d1_trainstation_05"] = {["brush_soda_clip_player"] = {"enable"}, ["brush_soda_clip_player_2"] = {"enable"}},
        ["d1_canals_01"] = {["boxcar_closedoor"] = {"beginsequence"}, ["brush_boxcar_door_pclip"] = {"enable"}},
        ["d1_canals_08"] = {["relay_locks_closegates"] = {"trigger"}},
        ["d1_eli_01"] = {["inner_door"] = {"close"}, ["lab_exit_door_raven"] = {"close"}, ["lab_exit_door_raven2"] = {"close"}},
        ["d1_eli_02"] = {["inner_door"] = {"close"}, ["lab_exit_door_raven"] = {"close"}, ["lab_exit_door_raven2"] = {"close"}},
        ["d1_town_02"] = {["buildingd_roofhatch"] = {"close"}},
        ["d1_town_05"] = {["citizen_warehouse_door_1"] = {"close", "lock"}},
        ["d2_coast_11"] = {["antlion_cage_door"] = {"close"}},
        ["d2_prison_04"] = {["closet_door_relay"] = {"trigger"}},
        ["d2_prison_06"] = {["door_controlroom_1"] = {"close", "lock"}, ["door_room1_gate"] = {"close"}},
        ["d2_prison_07"] = {["door_controlroom_1"] = {"close", "lock"}, ["door_room1_gate"] = {"close"}},
        ["d3_c17_01"] = {["doors_elevator_1"] = {"close"}, ["doors_elevator_2"] = {"close"}},
        ["d3_c17_07"] = {["alyx_briefingroom_exitdoor"] = {"close", "lock"}},
        ["d3_c17_10b"] = {["s_room_panelswitch"] = {"lock"}},
    }

    -- invisible walls that are only in the way
    local walls = {
        ["d2_prison_03"] = {"playerclip_shower_dropdown"},
        ["d2_prison_08"] = {"NClip_sec_tp_door_1", "PClip_sec_tp_door_1"},
        ["d3_c17_03"] = {"pclip_gate1"},
        ["d3_c17_04"] = {"pclip_gate1"},
        ["d3_c17_05"] = {"pclip_gate1"},
        ["d3_c17_06a"] = {"pclip_gate1"},
        ["d3_c17_06b"] = {"pclip_gate1"},
        ["d3_c17_11"] = {"pclip_gate1"},
        ["d3_c17_12"] = {"pclip_gate1"},
    }

    local mydoors = doors[map] or {}
    local barneydoor, lobbydoor = false, false

    hook.Add("AcceptInput", "coop_levels", function(ent, input)
        if not level or not IsValid(ent) then return end

        input = string.lower(input)

        if input == "changelevel" and nextlevel and ent:GetClass() == "trigger_changelevel" and InCoop() then
            if string.lower(ent.map or "") == nextlevel then timer.Simple(0, FinishLevel) end
            return true
        end

        local name = string.lower(ent:GetName())
        if name == "" then return end

        -- barneys door only stays open after the gate behind you closed
        if map == "d1_trainstation_01" then
            if name == "razor_train_gate_2" and input == "close" then barneydoor = true end
            if name == "barney_door_1" and input == "close" and barneydoor and InCoop() then return true end
        end

        -- this one opens once, everything after that would close it
        if map == "d3_c17_10b" and name == "lobby_combinedoor" and input == "setanimation" and InCoop() then
            if lobbydoor then return true end
            lobbydoor = true
        end

        local blocked = mydoors[name]
        if blocked and table.HasValue(blocked, input) and InCoop() then return true end
    end)
--//

--\\ story npcs cant die, the level cant be finished without them
    local storyclasses = {
        ["npc_alyx"] = true,
        ["npc_barney"] = true,
        ["npc_odessa"] = true,
        ["npc_kleiner"] = true,
        ["npc_dog"] = true,
        ["npc_eli"] = true,
        ["npc_mossman"] = true,
        ["npc_monk"] = true,
    }

    local storynames = {
        ["d1_town_05"] = {
            ["warehouse_citizen_jacobs"] = true,
            ["warehouse_citizen"] = true,
            ["warehouse_citizen_leon"] = true,
            ["warehouse_nurse"] = true,
            ["winston"] = true,
        },
    }

    local mynames = storynames[map] or {}

    hook.Add("EntityTakeDamage", "coop_levels", function(ent)
        if not level or not ent:IsNPC() then return end
        if not storyclasses[ent:GetClass()] and not mynames[string.lower(ent:GetName())] then return end
        if InCoop() then return true end
    end)
--//

hook.Add("PreCleanupMap", "coop_levels", function()
    -- the bridge is already open when you come back
    if map == "d2_coast_07" and secondvisit and InCoop() then
        game.SetGlobalState("bridge_gate_open", GLOBAL_ON)
    end
end)

hook.Add("PostCleanupMap", "coop_levels", function()
    if not level or not InCoop() then return end

    barneydoor, lobbydoor = false, false

    if secondvisit and secondspawn[map] then
        zb.Points.HMCD_COOP_SPAWN.Points = {{pos = secondspawn[map]}}

        if map == "d2_coast_07" then
            for _, car in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
                car:SetPos(Vector(1228, 6228, 1532))
                car:SetAngles(Angle(0, -90, 0))
            end
        end
    end

    timer.Simple(0, function()
        for _, name in ipairs(walls[map] or {}) do
            for _, ent in ipairs(ents.FindByName(name)) do ent:Remove() end
        end

        FixExit()
    end)
end)
