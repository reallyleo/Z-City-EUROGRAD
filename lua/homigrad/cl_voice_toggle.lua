-- press the voice key once to talk and again to stop, instead of holding it
local hg_voicetoggle = CreateClientConVar("hg_voicetoggle", "0", true, false, "Press the voice key once to talk and again to stop", 0, 1)
local talking = false

local function set_talking(on)
	talking = on
	permissions.EnableVoiceChat(on) -- gmod asks the player for permission the first time
end

hook.Add("PlayerBindPress", "hg_voicetoggle", function(ply, bind, pressed, code)
	if !hg_voicetoggle:GetBool() or !string.find(string.lower(bind), "+voicerecord", 1, true) then return end
	if pressed == false then return true end

	set_talking(!talking)

	-- letting go of the key can turn the voice off again
	if talking then
		hook.Add("Think", "hg_voicetoggle", function()
			if input.IsButtonDown(code) then return end
			hook.Remove("Think", "hg_voicetoggle")

			timer.Simple(0.05, function()
				if talking then permissions.EnableVoiceChat(true) end
			end)
		end)
	end

	return true
end)

-- turned the setting off while talking
cvars.AddChangeCallback("hg_voicetoggle", function(_, _, new)
	if talking and !tobool(new) then set_talking(false) end
end, "hg_voicetoggle")
