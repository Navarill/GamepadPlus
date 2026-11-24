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
	if not LibHarvensAddonSettings then return end

	local settings
	settings = LibHarvensAddonSettings:AddAddon(GPP.title, {
		allowDefaults = true,
		allowRefresh = true,
		defaultsFunction = function()
			if GPP.accountSavedVars then
				GPP.accountSavedVars.accountwide = GPP.defaults.accountwide
			end
			if GPP.characterSavedVars then
				GPP.characterSavedVars.accountwide = GPP.defaults.accountwide
			end

			if GPP.defaults.accountwide then
				GPP.savedVars = GPP.accountSavedVars or GPP.characterSavedVars or GPP.defaults
			else
				GPP.savedVars = GPP.characterSavedVars or GPP.accountSavedVars or GPP.defaults
			end

			if GPP.savedVars and GPP.savedVars ~= GPP.defaults then
				for key, value in pairs(GPP.defaults) do
					GPP.savedVars[key] = value
				end
			end

			if GPP.SyncEsoHubForGamepadMode then
				GPP.SyncEsoHubForGamepadMode()
			end
		end,
	})
	if not settings then return end

	settings.author = GPP.author
	settings.version = GPP.version

	local optionsTable = {}

	-- Account-wide settings
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_CHECKBOX,
			label = "Account Wide",
			tooltip = "Use the same settings for all characters on the account.",
			getFunction = function()
				if GPP.characterSavedVars then
					return GPP.characterSavedVars.accountwide
				end
				if GPP.accountSavedVars then
					return GPP.accountSavedVars.accountwide
				end
				return GPP.defaults.accountwide
			end,
			setFunction = function(value)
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
				if settings.selected then
					settings:UpdateControls()
				end
			end,
			default = GPP.defaults.accountwide,
		}
	)

	-- Section: Tooltip Options
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_SECTION,
			label = "Tooltip Options",
			subMenu = false,
		}
	)

	-- Checkbox for Inventory Tooltip
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_CHECKBOX,
			label = "Equipped Inventory Tooltip",
			tooltip = "Show equipped inventory tooltip info",
			getFunction = function()
				if GPP.savedVars then
					return GPP.savedVars.invtooltip
				end
				return GPP.defaults.invtooltip
			end,
			setFunction = function(value)
				if GPP.savedVars then
					GPP.savedVars.invtooltip = value
				end
			end,
			default = GPP.defaults.invtooltip,
		}
	)

	-- Checkbox Recipes
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_CHECKBOX,
			label = "Recipes",
			tooltip = "Show recipe pricing info",
			getFunction = function()
				if GPP.savedVars then
					return GPP.savedVars.recipes
				end
				return GPP.defaults.recipes
			end,
			setFunction = function(value)
				if GPP.savedVars then
					GPP.savedVars.recipes = value
				end
			end,
			default = GPP.defaults.recipes,
		}
	)

	-- Section: Pricing Sources
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_SECTION,
			label = "Pricing Sources",
			subMenu = false,
		}
	)

	-- Checkbox for Arkadius' Trade Tools
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_CHECKBOX,
			label = "Arkadius' Trade Tools",
			tooltip = "Show pricing info from Arkadius' Trade Tools",
			getFunction = function()
				if GPP.savedVars then
					return GPP.savedVars.att
				end
				return GPP.defaults.att
			end,
			setFunction = function(value)
				if GPP.savedVars then
					GPP.savedVars.att = value
				end
			end,
			default = GPP.defaults.att,
		}
	)

	-- Checkbox for ESO Trading Hub Listing Prices
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_CHECKBOX,
			label = "ESO Trading Hub (Listings)",
			tooltip = "Show listing prices from ESO Trading Hub",
			getFunction = function()
				if GPP.savedVars then
					return GPP.savedVars.ethl
				end
				return GPP.defaults.ethl
			end,
			setFunction = function(value)
				if GPP.savedVars then
					GPP.savedVars.ethl = value
				end
				if GPP.SyncEsoHubForGamepadMode then
					GPP.SyncEsoHubForGamepadMode()
				end
			end,
			default = GPP.defaults.ethl,
		}
	)

	-- Checkbox for ESO Trading Hub Sales Prices
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_CHECKBOX,
			label = "ESO Trading Hub (Sales)",
			tooltip = "Show sales prices from ESO Trading Hub",
			getFunction = function()
				if GPP.savedVars then
					return GPP.savedVars.eths
				end
				return GPP.defaults.eths
			end,
			setFunction = function(value)
				if GPP.savedVars then
					GPP.savedVars.eths = value
				end
				if GPP.SyncEsoHubForGamepadMode then
					GPP.SyncEsoHubForGamepadMode()
				end
			end,
			default = GPP.defaults.eths,
		}
	)

	-- Checkbox for Master Merchant
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_CHECKBOX,
			label = "Master Merchant",
			tooltip = "Show pricing info from Master Merchant",
			getFunction = function()
				if GPP.savedVars then
					return GPP.savedVars.mm
				end
				return GPP.defaults.mm
			end,
			setFunction = function(value)
				if GPP.savedVars then
					GPP.savedVars.mm = value
				end
			end,
			default = GPP.defaults.mm,
		}
	)

	-- Checkbox for Tamriel Trade Centre Listings
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_CHECKBOX,
			label = "Tamriel Trade Centre (Listings)",
			tooltip = "Show current listing prices from Tamriel Trade Centre",
			getFunction = function()
				if GPP.savedVars then
					return GPP.savedVars.ttcl
				end
				return GPP.defaults.ttcl
			end,
			setFunction = function(value)
				if GPP.savedVars then
					GPP.savedVars.ttcl = value
				end
			end,
			default = GPP.defaults.ttcl,
		}
	)

	-- Checkbox for Tamriel Trade Centre Sales
	table.insert(
		optionsTable,
		{
			type = LibHarvensAddonSettings.ST_CHECKBOX,
			label = "Tamriel Trade Centre (Sales)",
			tooltip = "Show actual sales history from Tamriel Trade Centre",
			getFunction = function()
				if GPP.savedVars then
					return GPP.savedVars.ttcs
				end
				return GPP.defaults.ttcs
			end,
			setFunction = function(value)
				if GPP.savedVars then
					GPP.savedVars.ttcs = value
				end
			end,
			default = GPP.defaults.ttcs,
		}
	)

	settings:AddSettings(optionsTable)
end