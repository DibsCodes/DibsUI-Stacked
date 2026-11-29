local addonName, ns = ...

-- DibsUI-Stacked puts DibsUI's player and target bars on the same side of the orb. DibsUI does the
-- drawing; this addon only tells it which arrangement to build, through DibsUI's arrangement hook, and
-- holds the setting in DibsUI-Options' profiles with a page in the DibsUI settings window.
--
-- DibsUI lists this addon in its OptionalDeps, so this loads first: the hook has to be set before DibsUI
-- builds its frames. The contract (DibsUI's Position.lua, version 1):
--   DibsUI_Hooks.GetArrangement() returns barSides ("split", "left", "right") and stackOrder
--   ("targetTop", "playerTop"). DibsUI asks once while loading, then sets DibsUI_Hooks.version and
--   DibsUI_Hooks.applied = { barSides, stackOrder }.

ns.MODULE_KEY = "DibsUI-Stacked"
ns.TITLE = "DibsUI-Stacked"
-- The first DibsUI with the hook, for the message when an older one is installed.
ns.MIN_DIBSUI = "0.3.12"

ns.BarSides = {
	{ key = "left", label = "Both on the left",
		description = "The player and target bars both on the left of the orb: one on its top half, the other turned upside down on its bottom half." },
	{ key = "right", label = "Both on the right",
		description = "The player and target bars both on the right of the orb: one on its top half, the other turned upside down on its bottom half." },
	{ key = "split", label = "Player left, target right",
		description = "DibsUI's usual layout, as if this addon were off." },
}
ns.StackOrders = {
	{ key = "targetTop", label = "Target on top" },
	{ key = "playerTop", label = "Player on top" },
}

local function ByKey(list)
	local byKey = {}
	for _, item in ipairs(list) do
		byKey[item.key] = item
	end
	return byKey
end
ns.BarSidesByKey = ByKey(ns.BarSides)
ns.StackOrdersByKey = ByKey(ns.StackOrders)

local DEFAULTS = {
	barSides = "left",
	stackOrder = "targetTop",
}

local function CleanSettings(settings)
	if type(settings) ~= "table" then
		settings = {}
	end
	if not ns.BarSidesByKey[settings.barSides] then
		settings.barSides = DEFAULTS.barSides
	end
	if not ns.StackOrdersByKey[settings.stackOrder] then
		settings.stackOrder = DEFAULTS.stackOrder
	end
	return settings
end

-- The hook. Until the settings are loaded it asks for DibsUI's usual layout.
DibsUI_Hooks = DibsUI_Hooks or {}
DibsUI_Hooks.GetArrangement = function()
	local db = ns.db
	if not db then
		return "split", "targetTop"
	end
	return db.barSides, db.stackOrder
end

-- Status ---------------------------------------------------------------------------------------------

-- Why the arrangement can't show, or nil when DibsUI took it.
function ns.GetProblem()
	if not C_AddOns.IsAddOnLoaded("DibsUI") then
		return "DibsUI isn't loaded. DibsUI-Stacked arranges DibsUI's bars, so enable DibsUI too."
	end
	if not DibsUI_Hooks.version then
		return ("This version of DibsUI can't stack its bars. Update DibsUI to %s or newer."):format(ns.MIN_DIBSUI)
	end
	return nil
end

-- Whether the setting differs from what's on screen, which a reload brings in.
function ns.IsPending()
	local applied = DibsUI_Hooks.applied
	if not applied or not ns.db then
		return false
	end
	if ns.db.barSides ~= applied.barSides then
		return true
	end
	return ns.db.barSides ~= "split" and ns.db.stackOrder ~= applied.stackOrder
end

StaticPopupDialogs.DIBSUI_STACKED_RELOAD = {
	text = "DibsUI-Stacked needs to reload the UI to move the player and target bars. Reload now?",
	button1 = RELOADUI or "Reload UI",
	button2 = LATER or "Later",
	OnAccept = function()
		ReloadUI()
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
}

function ns.OfferReload()
	if ns.IsPending() and not ns.GetProblem() then
		StaticPopup_Show("DIBSUI_STACKED_RELOAD")
	else
		StaticPopup_Hide("DIBSUI_STACKED_RELOAD")
	end
end

function ns.SetBarSides(sides)
	ns.db.barSides = sides
	ns.OfferReload()
end

function ns.SetStackOrder(order)
	ns.db.stackOrder = order
	ns.OfferReload()
end

-- Loading --------------------------------------------------------------------------------------------

local function LoadSettings()
	local options = DibsUIOptions
	options:RegisterModule({
		key = ns.MODULE_KEY,
		addon = addonName,
		title = ns.TITLE,
		order = 15, -- right after DibsUI's own tabs
		slash = "stacked", -- /dui stacked
		cleanProfile = CleanSettings,
		tabs = { { label = "Stacked Bars", build = ns.BuildPage } },
		-- Each profile has its own arrangement, and the bars only move on a reload.
		onProfileChanged = function(settings)
			ns.db = settings
			ns.OfferReload()
			if ns.SyncPage then
				ns.SyncPage()
			end
		end,
	})
	ns.db = options:GetProfile(ns.MODULE_KEY)
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 == addonName then
			self:UnregisterEvent("ADDON_LOADED")
			LoadSettings()
		end
	elseif event == "PLAYER_LOGIN" then
		-- DibsUI has built its frames by now (Layering.lua).
		ns.FixLayering()
		-- Every addon has loaded by now, so whether DibsUI took the arrangement is known.
		local problem = ns.GetProblem()
		if problem and ns.db.barSides ~= "split" then
			DibsUIOptions:Print("|cffffd100" .. ns.TITLE .. ":|r " .. problem)
		end
	end
end)
