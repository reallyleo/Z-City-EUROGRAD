local MODE = MODE
MODE.name = "hmcd"
MODE.PrintName = "Homicide"

--\\
MODE.TraitorExpectedAmtBits = 13
--//

--\\Sub Roles
--; TODO
--; Инженер - шахид бомба + иеды

MODE.SubRoles = {
	--=\\Traitor
	--==\\
	--; https://youtu.be/zP7ux8WsYYI?si=S-Uw2EAehGR5WD3D
	-- the traitor items and skills are in sh_loadout.lua
	["traitor_loadout"] = {
		Name = "Custom",
		Objective = "You're geared up and ready. Murder everyone here.",
	},
	--==//
	-- ["traitor_demoman"] = {
		-- Name = "Demoman",
		-- Description = [[Has many explosives.
-- Can rig certain items with bombs
-- (Radio, certain consumables, etc.)]],
		-- Objective = "You're the ultimate chemist who decided to use knowledge to hurt others.",
		-- SpawnFunction = function(ply)
			-- ply:Give("weapon_sogknife")
			-- ply:Give("weapon_adrenaline")
			-- ply:Give("weapon_hg_rgd_tpik")
			-- ply:Give("weapon_hg_pipebomb_tpik")
			-- ply:Give("weapon_hg_smokenade_tpik")
			-- ply:Give("weapon_traitor_ied")
			-- ply:Give("weapon_walkie_talkie")
			
			-- ply.organism.stamina.max = 220
			-- local inv = ply:GetNetVar("Inventory", {})
			-- inv["Weapons"]["hg_flashlight"] = true
			
			-- ply:SetNetVar("Inventory", inv)
		-- end,
	-- },
	["traitor_zombie"] = {
		Name = "Zombie",
		Description = [[Can infect other players silently.
Infected players can be cured by a doctor.
If all players are cured zombie will lose.
Instead of dying will be randomly transported to another infected player's body.
Has no weapons or any tools.
Despite being zombie, still bears appearance of a normal human.]],
		Objective = "You're the zombie. Infect everyone to win. Avoid doctor.",
		SpawnFunction = function(ply)
			-- ply:Give("weapon_sogknife")	
			-- ply:Give("weapon_adrenaline")
			
			-- ply.organism.stamina.max = 220
			-- local inv = ply:GetNetVar("Inventory", {})
			-- inv["Weapons"]["hg_flashlight"] = true
			
			-- ply:SetNetVar("Inventory", inv)
		end,
	},
	--=//
}
--//

--\\Professions
MODE.ProfessionsRoundTypes = {
	["standard"] = true,
	["soe"] = true,
}

-- if you look between the arms and legs you miss the body, so it also takes the closest one next to where you look
function MODE.GetBodyInFront(ply)
	local trace = hg.eyeTrace(ply, 100)
	if(!trace)then return end
	if(IsValid(trace.Entity) and trace.Entity:IsRagdoll())then return trace.Entity end

	local closest, closest_dist

	for _, ent in ipairs(ents.FindInSphere(trace.HitPos, 30)) do
		if(ent:IsRagdoll() and ent != ply.FakeRagdoll)then
			local dist = ent:GetPos():DistToSqr(trace.HitPos)

			if(!closest or dist < closest_dist)then
				closest, closest_dist = ent, dist
			end
		end
	end

	return closest
end

-- you cant cook drinks or something thats already cooked
function MODE.CanCookFood(food)
	return IsValid(food) and food.FoodModels and food.WaterModel and !food.WaterModel[food:GetCurModel()] and !food:GetNWBool("Cooked", false) or false
end

MODE.Professions = {
	["doctor"] = {
		Name = "Doctor",
		SpawnFunction = function(ply)	--; TODO MAKE IT WORK
			--; It's a bad practice to give professions any weapons or tools
		end,
	},
	["paramedic"] = {
		Name = "Paramedic",
		SpawnFunction = function(ply)
		end,
	},
	["huntsman"] = {
		Name = "Huntsman",
		SpawnFunction = function(ply)
			--; It's a bad practice to give professions any weapons or tools
		end,
	},
	["locksmith"] = {
		Name = "Locksmith",
		SpawnFunction = function(ply)
		end,
	},
	["security"] = {
		Name = "Security Guard",
		SpawnFunction = function(ply)
		end,
	},
	["armedsecurity"] = {
		Name = "Armed Security",
		SpawnFunction = function(ply)
		end,
	},
	["courier"] = {
		Name = "Courier",
		SpawnFunction = function(ply)
		end,
	},
	["chemworker"] = {
		Name = "Chem Plant Worker",
		SpawnFunction = function(ply)
		end,
	},
	["engineer"] = {
		Name = "Engineer",
		SpawnFunction = function(ply)
			--; It's a bad practice to give professions any weapons or tools
		end,
	},
	["cook"] = {
		Name = "Cook",
		SpawnFunction = function(ply)
			--; It's a bad practice to give professions any weapons or tools
		end,
	},
	["builder"] = {
		Name = "Builder",
		SpawnFunction = function(ply)
			--; It's a bad practice to give professions any weapons or tools
		end,
	},
	["firefighter"] = {
		Name = "Firefighter",
		SpawnFunction = function(ply)
		end,
	},
	["vet"] = {
		Name = "Vet",
		SpawnFunction = function(ply)
		end,
	},
	["gravedigger"] = {
		Name = "Gravedigger",
		SpawnFunction = function(ply)
		end,
	},
}
--//

--\\
--; Названия перменных чуть чуть конченные получились, нужно будет подумать как улучшить
--; ужас
MODE.FadeScreenTime = 1.5
MODE.DefaultRoundStartTime = 6
MODE.RoleChooseRoundStartTime = 10

MODE.RoleChooseRoundTypes = {
	["standard"] = {
		Professions = {
			["doctor"] = {
				Chance = 1,
			},
			["paramedic"] = {
				Chance = 1,
			},
			["huntsman"] = {
				Chance = 1,
			},
			["locksmith"] = {
				Chance = 1,
			},
			["security"] = {
				Chance = 1,
			},
			["armedsecurity"] = {
				Chance = 0.5,
			},
			["courier"] = {
				Chance = 1,
			},
			["chemworker"] = {
				Chance = 1,
			},
			["engineer"] = {
				Chance = 1,
			},
			["cook"] = {
				Chance = 1,
			},
			["builder"] = {
				Chance = 1,
			},
			["firefighter"] = {
				Chance = 1,
			},
			["vet"] = {
				Chance = 0.5,
			},
			["gravedigger"] = {
				Chance = 1,
			},
		},
	},
	["soe"] = {
		Professions = {
			["doctor"] = {
				Chance = 1,
			},
			["paramedic"] = {
				Chance = 1,
			},
			["huntsman"] = {
				Chance = 1,
			},
			["locksmith"] = {
				Chance = 1,
			},
			["security"] = {
				Chance = 1,
			},
			["armedsecurity"] = {
				Chance = 0.5,
			},
			["courier"] = {
				Chance = 1,
			},
			["chemworker"] = {
				Chance = 1,
			},
			["engineer"] = {
				Chance = 1,
			},
			["cook"] = {
				Chance = 1,
			},
			["builder"] = {
				Chance = 1,
			},
			["firefighter"] = {
				Chance = 1,
			},
			["vet"] = {
				Chance = 0.5,
			},
			["gravedigger"] = {
				Chance = 1,
			},
		},
	},
}
--//

MODE.Roles = {}
MODE.Roles.soe = {
	traitor = {
		name = "Traitor",
		color = Color(190,0,0)
	},

	gunner = {
		name = "Innocent",
		color = Color(158,0,190)
	},

	innocent = {
		name = "Innocent",
		color = Color(0,120,190)
	},
}

MODE.Roles.standard = {
	traitor = {
		objective = "You've been preparing for this for a long time. Kill everyone.",
		name = "Murderer",
		color = Color(190,0,0)
	},

	gunner = {
		name = "Bystander",
		color = Color(158,0,190)
	},

	innocent = {
		name = "Bystander",
		color = Color(0,120,190)
	},
}

MODE.Roles.wildwest = {
	traitor = {
		objective = "You've been preparing for this for a long time. Kill everyone.",
		name = "Murderer",
		color = Color(190,0,0)
	},

	gunner = {
		name = "Bystander",
		color = Color(159,85,0)
	},

	innocent = {
		name = "Bystander",
		color = Color(159,85,0)
	},
}

MODE.Roles.gunfreezone = {
	traitor = {
		name = "Murderer",
		color = Color(190,0,0)
	},

	gunner = {
		name = "Innocent",
		color = Color(0,120,190)
	},

	innocent = {
		name = "Innocent",
		color = Color(0,120,190)
	},
}

MODE.Roles.supermario = {
	traitor = {
		objective = "You're the evil Mario! Jump around and take down everyone.",
		name = "Traitor Mario",
		color = Color(190,0,0)
	},

	gunner = {
		objective = "You're the hero Mario! Use your jumping ability to stop the traitor.",
		name = "Hero Mario",
		color = Color(158,0,190)
	},

	innocent = {
		objective = "You're a bystander Mario, survive and avoid the traitor's traps!",
		name = "Innocent Mario",
		color = Color(0,120,190)
	},
}

function MODE.GetPlayerTraceToOther(ply, aim_vector, dist)
	local trace = hg.eyeTrace(ply, dist, nil, aim_vector)
	
	if(trace)then
		local aim_ent = trace.Entity
		local other_ply = nil
		
		if(IsValid(aim_ent))then
			if(aim_ent:IsPlayer())then
				other_ply = aim_ent
			elseif(aim_ent:IsRagdoll())then
				if(IsValid(aim_ent.ply))then
					other_ply = aim_ent.ply
				end
			end
		end
		
		return aim_ent, other_ply, trace
	else
		return nil
	end
end
