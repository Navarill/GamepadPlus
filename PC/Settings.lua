--[[
		GamepadPlus
		Gamepad UI enhancement for display of market pricing data
		License: (To Be Determined)
		Based on RockingDice's GamePadBuddy
		https://www.esoui.com/downloads/info1773-GamePadBuddy.html
		https://github.com/rockingdice/GamePadBuddy
]]

GamepadPlus = GamepadPlus or {}
local GPP = GamepadPlus

function GamepadPlus.LoadSettings()
	local LAM = LibAddonMenu2
	if not LAM then return end

	-- Settings panel
	local panelData = {
		type = "panel",
		name = GPP.title,
		displayName = GPP.title,
		author = GPP.author,
		version = GPP.version,
		registerForRefresh = true,
		registerForDefaults = true,
	}

	LAM:RegisterAddonPanel(GPP.name, panelData)

	local optionsTable = {}

	-- Account-wide settings
	table.insert(
		optionsTable,
		{
			type = "checkbox",
			name = "Account Wide",
			tooltip = "Use the same settings for all characters on the account.",
			getFunc = function()
				if GPP.characterSavedVars then
					return GPP.characterSavedVars.accountwide
				end
				if GPP.accountSavedVars then
					return GPP.accountSavedVars.accountwide
				end
				return GPP.defaults.accountwide
			end,
			setFunc = function(value)
				if GPP.accountSavedVars then
					GPP.accountSavedVars.accountwide = value
				end
				if GPP.characterSavedVars then
					GPP.characterSavedVars.accountwide = value
				end
				if value then
					GPP.savedVars = GPP.accountSavedVars or GPP.characterSavedVars or GPP.defaults
				else
					GPP.savedVars = GPP.characterSavedVars or GPP.accountSavedVars or GPP.defaults
				end
				if GPP.SyncEsoHubForGamepadMode then
					GPP.SyncEsoHubForGamepadMode()
				end
			end,
			default = GPP.defaults.accountwide,
			width = "full",
			requiresReload = true,
		}
	)

	-- Divider
	table.insert(
		optionsTable,
		{
			type = "divider",
			width = "full",
		}
	)

	-- Checkbox for Inventory Tooltip
	table.insert(
		optionsTable,
		{
			type = "checkbox",
			name = "Equipped Inventory Tooltip",
			tooltip = "Show equipped inventory tooltip info",
			getFunc = function() return GPP.savedVars.invtooltip end,
			setFunc = function(value) GPP.savedVars.invtooltip = value end,
			width = "full",
			default = GPP.defaults.invtooltip,
		}
	)

	-- Checkbox Recipes
	table.insert(
		optionsTable,
		{
			type = "checkbox",
			name = "Recipes",
			tooltip = "Show recipe pricing info",
			getFunc = function() return GPP.savedVars.recipes end,
			setFunc = function(value) GPP.savedVars.recipes = value end,
			width = "full",
			default = GPP.defaults.recipes,
		}
	)

	-- Divider
	table.insert(
		optionsTable,
		{
			type = "divider",
			width = "full",
		}
	)

	-- Checkbox for Arkadius' Trade Tools
	table.insert(
		optionsTable,
		{
			type = "checkbox",
			name = "Arkadius' Trade Tools",
			tooltip = "Show pricing info from Arkadius' Trade Tools",
			getFunc = function() return GPP.savedVars.att end,
			setFunc = function(value) GPP.savedVars.att = value end,
			width = "full",
			default = GPP.defaults.att,
		}
	)

	-- Checkbox for ESO Trading Hub Listing Prices
	table.insert(
		optionsTable,
		{
			type = "checkbox",
			name = "ESO Trading Hub (Listings)",
			tooltip = "Show listing prices from ESO Trading Hub",
			getFunc = function() return GPP.savedVars.ethl end,
			setFunc = function(value)
				GPP.savedVars.ethl = value
				if GPP.SyncEsoHubForGamepadMode then
					GPP.SyncEsoHubForGamepadMode()
				end
			end,
			width = "full",
			default = GPP.defaults.ethl,
		}
	)

	-- Checkbox for ESO Trading Hub Sales Prices
	table.insert(
		optionsTable,
		{
			type = "checkbox",
			name = "ESO Trading Hub (Sales)",
			tooltip = "Show sales prices from ESO Trading Hub",
			getFunc = function() return GPP.savedVars.eths end,
			setFunc = function(value)
				GPP.savedVars.eths = value
				if GPP.SyncEsoHubForGamepadMode then
					GPP.SyncEsoHubForGamepadMode()
				end
			end,
			width = "full",
			default = GPP.defaults.eths,
		}
	)

	-- Checkbox for Master Merchant
	table.insert(
		optionsTable,
		{
			type = "checkbox",
			name = "Master Merchant",
			tooltip = "Show pricing info from Master Merchant",
			getFunc = function() return GPP.savedVars.mm end,
			setFunc = function(value) GPP.savedVars.mm = value end,
			width = "full",
			default = GPP.defaults.mm,
		}
	)

	-- Checkbox for Tamriel Trade Centre Listings
	table.insert(
		optionsTable,
		{
			type = "checkbox",
			name = "Tamriel Trade Centre (Listings)",
			tooltip = "Show current listing prices from Tamriel Trade Centre",
			getFunc = function() return GPP.savedVars.ttcl end,
			setFunc = function(value) GPP.savedVars.ttcl = value end,
			width = "full",
			default = GPP.defaults.ttcl,
		}
	)

	-- Checkbox for Tamriel Trade Centre Sales
	table.insert(
		optionsTable,
		{
			type = "checkbox",
			name = "Tamriel Trade Centre (Sales)",
			tooltip = "Show actual sales history from Tamriel Trade Centre",
			getFunc = function() return GPP.savedVars.ttcs end,
			setFunc = function(value) GPP.savedVars.ttcs = value end,
			width = "full",
			default = GPP.defaults.ttcs,
		}
	)

	LAM:RegisterOptionControls(GPP.name, optionsTable)
end