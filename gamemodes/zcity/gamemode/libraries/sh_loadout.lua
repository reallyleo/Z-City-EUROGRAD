-- call this at the end of the file where the mode has its LoadoutItems, LoadoutRoles, LoadoutPoints and LoadoutConVars
-- traitors loadout and the shooter loadout in active threat both use it

-- some guns in the packs are turned off by whoever made them, they still count as a weapon but theres nothing in them
function zb.WeaponExists(class)
	local wep = weapons.GetStored(class)

	return wep != nil and (wep.PrintName != nil or wep.Base != "weapon_base")
end

function zb.SetupLoadout(MODE)
	if(CLIENT)then
		-- if its empty then you never changed it, so the server picks for you
		for _, convar_name in pairs(MODE.LoadoutConVars) do
			CreateClientConVar(convar_name, "", true, true, "Your loadout, edit it in the menu")
		end
	end

	MODE.LoadoutItemsByID = {}

	for _, item in ipairs(MODE.LoadoutItems) do
		MODE.LoadoutItemsByID[item.ID] = item
	end

	function MODE.IsLoadoutItemAvailable(item)
		if(item.Class and zb.WeaponExists(item.Class))then return true end
		if(item.Armor and hg.armor.torso[item.Armor])then return true end

		return !item.Class and !item.Armor
	end

	function MODE.GetLoadoutRoleItems(role, mode)
		local items = {}

		-- skip the stuff this server doesnt have
		for _, id in ipairs(mode == "soe" and role.ItemsSOE or role.Items) do
			if(MODE.IsLoadoutItemAvailable(MODE.LoadoutItemsByID[id]))then
				items[#items + 1] = id
			end
		end

		return items
	end

	function MODE.GetLoadoutCost(items)
		local cost = 0

		for _, id in ipairs(items) do
			cost = cost + MODE.LoadoutItemsByID[id].Cost
		end

		return cost
	end

	-- gives nil if someone is trying to cheat the points
	function MODE.ParseLoadout(str)
		if(!isstring(str) or str == "")then return nil end
		if(str == "none")then return {} end

		local items, taken, slots = {}, {}, {}

		for _, id in ipairs(string.Explode(",", str)) do
			local item = MODE.LoadoutItemsByID[id]

			if(!item or taken[id] or (item.Slot and slots[item.Slot]))then return nil end

			taken[id] = true

			-- maybe he saved it on a server that has more addons
			if(MODE.IsLoadoutItemAvailable(item))then
				items[#items + 1] = id

				if(item.Slot)then
					slots[item.Slot] = true
				end
			end
		end

		if(MODE.GetLoadoutCost(items) > MODE.LoadoutPoints)then return nil end

		return items
	end

	-- the role name if the items are the same, nil if its custom
	function MODE.GetLoadoutRoleName(items, mode)
		for _, role in ipairs(MODE.LoadoutRoles) do
			local role_items = MODE.GetLoadoutRoleItems(role, mode)

			if(#role_items == #items)then
				local same = true

				for _, id in ipairs(role_items) do
					if(!table.HasValue(items, id))then
						same = false

						break
					end
				end

				if(same)then return role.Name end
			end
		end
	end
end

--\\Attachments
-- the gun already knows what mounts it has so this works for any gun, even from other addons
local slots = {"sight", "barrel", "underbarrel", "grip", "magwell"}
local skip = {["holo5fur"] = true, ["holo6fur"] = true, ["grip_akdong"] = true, ["ironsight1"] = true}
local cached = {}

function zb.GetAttachmentSlot(att)
	for _, slot in ipairs(slots) do
		if(hg.attachments[slot] and hg.attachments[slot][att])then return slot end
	end
end

local function fits(available, slot, att)
	for _, info in pairs(available) do
		if(istable(info) and info[1] == att)then return true end
	end

	local mount = hg.attachments[slot][att].mountType
	if(!mount)then return false end

	return istable(available.mountType) and table.HasValue(available.mountType, mount) or available.mountType == mount
end

-- gives {{Slot = "sight", Items = {"holo1", ...}}, ...}
function zb.GetGunAttachments(class)
	if(cached[class])then return cached[class] end

	local wep = weapons.Get(class)
	local result = {}

	if(!wep)then return result end

	for _, slot in ipairs(slots) do
		local available = wep.availableAttachments and wep.availableAttachments[slot]
		if(!available or available.cannotremove)then continue end

		local items = {}

		for att in SortedPairs(hg.attachments[slot]) do
			if(!skip[att] and hg.attachmentsIcons[att] and fits(available, slot, att))then
				items[#items + 1] = att
			end
		end

		if(#items > 0)then
			result[#result + 1] = {Slot = slot, Items = items}
		end
	end

	cached[class] = result

	return result
end

function zb.CanAttach(class, att)
	for _, group in ipairs(zb.GetGunAttachments(class)) do
		if(table.HasValue(group.Items, att))then return true end
	end

	return false
end
--//
