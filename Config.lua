local _, ns = ...

local W = DibsUIOptions.Widgets

-- The "Stacked Bars" page in DibsUI's settings window (registered in Core.lua). The bars are built for
-- their side, so a change only takes effect on a reload, which the page offers. Until then it's only a
-- setting, so the page works in combat too.
function ns.BuildPage(content, _, relayout)
	local card = W.CreateCard(content, "Arrangement")
	local sidesRow = card:Add(W.CreateDropdownRow(card, "Player and target"))
	local orderRow = card:Add(W.CreateDropdownRow(card, "Stacking"))
	local hint = card:Add(W.CreateHint(card, ""), 2)
	local reload = card:Add(W.CreateButton(card, "Reload now", 120), 6, true)
	reload:SetScript("OnClick", function()
		ReloadUI()
	end)

	local function Sync()
		sidesRow.dropdown:GenerateMenu()
		orderRow.dropdown:GenerateMenu()
		orderRow:SetEnabled(ns.db.barSides ~= "split")
		local text = ns.BarSidesByKey[ns.db.barSides].description
		local problem = ns.GetProblem()
		if problem then
			text = text .. "\n\n|cffff6060" .. problem .. "|r"
		elseif ns.IsPending() then
			text = text .. "\n\nReload the UI to see the change."
		end
		reload:SetShown(ns.IsPending() and not problem)
		if hint:GetText() ~= text then
			hint:SetText(text)
			relayout()
		end
	end
	ns.SyncPage = Sync

	W.SetUpChoiceMenu(sidesRow.dropdown, ns.BarSides,
		function() return ns.db.barSides end,
		function(sides)
			ns.SetBarSides(sides)
			Sync()
		end)
	W.SetUpChoiceMenu(orderRow.dropdown, ns.StackOrders,
		function() return ns.db.stackOrder end,
		function(order)
			ns.SetStackOrder(order)
			Sync()
		end)

	return {
		Sync = Sync,
		SetCombatLocked = function() end,
		Layout = W.CreateFlow(content, { card }),
	}
end
