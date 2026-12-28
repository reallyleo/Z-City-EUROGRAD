-- drop kick: run, jump and ragdoll in mid air into a door, your body slams it and it swings open
-- the door never gets removed or turned into a prop, it opens like normal so the map dont bug out

local minspeed = 180 -- how fast you gotta be going when you ragdoll
local kicktime = 1.5 -- how long the kick lasts
local hardhit = 130 -- how hard your body gotta hit the door

local legs = {8, 9, 11, 12}

local kicks = {}

hook.Add("Fake", "hg_dropkick", function(ply, ragdoll)
	if !ply:IsPlayer() or ply:InVehicle() or ply:OnGround() or ply:WaterLevel() > 1 then return end
	if ply:GetMoveType() != MOVETYPE_WALK then return end
	if ply:GetVelocity():Length2D() < minspeed then return end

	ragdoll.dropkick = CurTime() + kicktime
	kicks[ragdoll] = ply
end)

local function closed(door)
	if door:GetClass() == "prop_door_rotating" then
		local state = door:GetInternalVariable("m_eDoorState")

		return state == 0 or state == 4
	end

	return door:GetInternalVariable("m_toggle_state") == 1
end

-- nailed, taped or wedged by someone
local function sealed(door)
	if door.LockedDoorNail or door.LockedDoor then return true end

	for _, jam in ipairs(ents.FindByClass("ent_hg_jam")) do
		if jam.Blocking and table.HasValue(jam.Doors or {}, door) then return true end
	end

	return false
end

local function unseal(door)
	for _, jam in ipairs(ents.FindByClass("ent_hg_jam")) do
		if jam.Blocking and table.HasValue(jam.Doors or {}, door) then jam:UnBlock() end
	end

	door.LockedDoorNail = nil
	door.LockedDoorMap = nil
	door.LockedDoor = nil
	door.CadedByBuilder = nil
end

local function swing(door, ply, from)
	if door:GetClass() == "prop_door_rotating" then
		door:Fire("openawayfrom", "!caller", 0, ply, from)
	else
		door:SetSaveValue("m_hActivator", ply) -- so it knows which side you came from
		door:Fire("open", "", 0, ply, from)
	end
end

-- opens the door away from whoever kicked it, returns true if it did open
-- speed is how fast you hit it
function hg.KickDoorOpen(door, ply, from, metal, speed)
	if !IsValid(door) or door:GetNoDraw() then return false end

	-- double doors, the main one opens the other one too
	local master = door:GetInternalVariable("m_hMaster")
	if IsValid(master) and hgIsDoor(master) then door = master end

	if !closed(door) then return false end

	door:EmitSound(metal and "physics/metal/metal_box_impact_hard" .. math.random(3) .. ".wav" or "physics/wood/wood_crate_impact_hard" .. math.random(4) .. ".wav", 80, math.random(90, 105))

	-- sealed doors take 2 kicks, same health as the normal leg kick
	if sealed(door) then
		door.HP = (door.HP or 200) - 100
		if door.HP > 0 then return false end

		door.HP = nil
		unseal(door)
	end

	door:Fire("unlock", "", 0, ply, from)

	door:FastOpenDoor(ply, 5, true)
	door:SetSaveValue("Speed", door.oldspeed * math.Clamp((speed or 0) / 25, 7.5, 15)) -- same speeds as the leg kick

	-- both halves of a double door gotta be fast or else you bounce off the slow one
	local doors = {door}
	for _, other in ipairs(ents.FindByClass(door:GetClass())) do
		if other != door and other:GetInternalVariable("m_hMaster") == door then
			other.oldspeed = other.oldspeed or other:GetInternalVariable("Speed")
			other:SetSaveValue("Speed", door:GetInternalVariable("Speed"))
			doors[#doors + 1] = other
		end
	end

	-- back to normal speed after, or else it slams forever
	timer.Create("hg_dropkick_door" .. door:EntIndex(), 2, 1, function()
		for _, v in ipairs(doors) do
			if IsValid(v) and v.oldspeed then v:SetSaveValue("Speed", v.oldspeed) end
		end
	end)

	-- your body is still on the door, so let it go through you for a bit or else it gets blocked and shuts again
	for _, v in ipairs(doors) do
		v.dropkickgroup = v.dropkickgroup or v:GetCollisionGroup()
		v:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	end

	swing(door, ply, from)

	timer.Create("hg_dropkick_solid" .. door:EntIndex(), 0.3, 1, function()
		for _, v in ipairs(doors) do
			if IsValid(v) and v.dropkickgroup then
				v:SetCollisionGroup(v.dropkickgroup)
				v.dropkickgroup = nil
			end
		end

		-- still got stuck on something, push it again
		if IsValid(door) and IsValid(ply) and IsValid(from) and closed(door) then swing(door, ply, from) end
	end)

	return true
end

-- the actual hit, so the door stays shut until your body is on it
hook.Add("Ragdoll Collide", "hg_dropkick", function(ragdoll, data)
	local ply = kicks[ragdoll]
	if !ply or !ragdoll.dropkick then return end

	local ent = data.HitEntity
	if !IsValid(ent) then return end

	local glass = ent:GetClass() == "func_breakable_surf"
	if !glass and !hgIsDoor(ent) then return end

	local vel = data.OurOldVelocity
	local speed = math.abs(vel:Dot(data.HitNormal))
	if speed < hardhit then return end

	local surf = util.GetSurfaceData(data.TheirSurfaceProps or 0)
	local metal = surf and (surf.material == MAT_METAL or surf.material == MAT_GRATE)

	ragdoll.dropkick = nil -- one door per kick
	kicks[ragdoll] = nil

	-- cant mess with doors inside of a collision
	timer.Simple(0, function()
		if !IsValid(ent) or !IsValid(ply) or !IsValid(ragdoll) then return end

		if glass then
			ent:Fire("Break")
		elseif !hg.KickDoorOpen(ent, ply, ragdoll, metal, speed) then
			return
		end

		-- keep going through it instead of just dropping
		for i = 0, ragdoll:GetPhysicsObjectCount() - 1 do
			local phys = ragdoll:GetPhysicsObjectNum(i)
			if IsValid(phys) then phys:SetVelocity(vel * 0.7) end
		end
	end)
end)

hook.Add("Think", "hg_dropkick", function()
	for ragdoll, ply in pairs(kicks) do
		if !IsValid(ragdoll) or !IsValid(ply) or !ply:Alive() or ply.FakeRagdoll != ragdoll or !ragdoll.dropkick or ragdoll.dropkick < CurTime() then
			if IsValid(ragdoll) then ragdoll.dropkick = nil end
			kicks[ragdoll] = nil

			continue
		end

		local org = ply.organism
		if !org or !org.canmove then continue end

		local vel = ragdoll:GetVelocity()
		if vel:Length() < 120 then continue end

		-- legs first
		local ang = vel:Angle()
		ang:RotateAroundAxis(ang:Forward(), -90)
		for _, bone in ipairs(legs) do
			hg.ShadowControl(ragdoll, bone, 0.001, ang, 200, 20)
		end
	end
end)
