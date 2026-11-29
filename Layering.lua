local _, ns = ...

-- Keeps the buffs DibsUI lets you place yourself in front of the orb, and their drag handles usable.
--
-- Stacked, the side of the orb across from the bars is empty, so the target's buffs sit on the orb by
-- default. DibsUI draws them under it, and while the frames are unlocked its own "drag to move" handle,
-- which spans the orb and the area round it, sits over the buffs' handles and takes their drags.
--
-- DibsUI keeps these frames to itself, so they're found by the labels on their drag handles: each
-- buff group's handle covers that group's frame exactly. Levels are only ever raised, so once DibsUI
-- does this itself, nothing here changes anything.

-- The labels DibsUI gives the drag handles of the buff groups you place yourself.
local PLACED_GROUPS = {
	["Player long buffs"] = true,
	["Player short buffs"] = true,
	["Player debuffs"] = true,
	["Target buffs"] = true,
	["Focus buffs"] = true,
}
local FOCUS_HANDLE = "DibsUI focus: drag to move"

-- Both in DibsUI's own terms: the orb is level 30 with its ring and texts a few above, in the LOW
-- strata, and the frame's drag handle is a level or two up in the MEDIUM strata.
local AURA_LEVEL = 40
local HANDLE_LEVEL = 20

local function GetLabel(frame)
	for _, region in ipairs({ frame:GetRegions() }) do
		if region:GetObjectType() == "FontString" then
			local text = region:GetText()
			if type(text) == "string" and text ~= "" then
				return text
			end
		end
	end
end

local function Raise(frame, level)
	if frame:GetFrameLevel() < level then
		frame:SetFrameLevel(level)
	end
end

-- Run once DibsUI has built its frames. Returns how many handles it found, for checking.
function ns.FixLayering()
	if not C_AddOns.IsAddOnLoaded("DibsUI") then
		return 0
	end
	local found = 0
	local frame = EnumerateFrames()
	while frame do
		if not frame:IsForbidden() and frame:GetFrameStrata() == "MEDIUM" then
			local label = GetLabel(frame)
			if label and PLACED_GROUPS[label] then
				Raise(frame, HANDLE_LEVEL)
				local _, holder = frame:GetPoint(1)
				if type(holder) == "table" and holder ~= UIParent and holder.SetFrameLevel then
					Raise(holder, AURA_LEVEL)
				end
				found = found + 1
			elseif label == FOCUS_HANDLE then
				Raise(frame, HANDLE_LEVEL)
				found = found + 1
			end
		end
		frame = EnumerateFrames(frame)
	end
	return found
end
