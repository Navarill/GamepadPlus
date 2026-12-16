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

GPP.name	= "GamepadPlus"
GPP.title	= "Gamepad Plus"
GPP.author	= "Navarill"
GPP.version	= "4.0.0"

local isInitialized = false

-- Default settings
GPP.defaults = {
	accountwide = true,
	invtooltip = true,
	recipes = true,
	att = false,
	ethl = false,
	eths = false,
	mm = false,
	ttcl = false, -- Tamriel Trade Centre Listings
	ttcs = false, -- Tamriel Trade Centre Sales
}

-- ESO-Hub Gamepad Suppression
local ehpHooked = false

local function ShouldSuppressEsoHub()
    if not IsInGamepadPreferredMode() then
        return false
    end

    return GPP.savedVars ~= nil and (GPP.savedVars.ethl == true or GPP.savedVars.eths == true)
end

local function EnsureEsoHubTooltipHook()
    if ehpHooked then return end

    local ehpTooltip = _G["EHP_Tooltip"]
    if not ehpTooltip then return end

    ehpHooked = true
    ZO_PostHookHandler(ehpTooltip, "OnShow", function(self)
        if ShouldSuppressEsoHub() then
            self:SetHidden(true)
        end
    end)

    if ShouldSuppressEsoHub() and not ehpTooltip:IsHidden() then
        ehpTooltip:SetHidden(true)
    end
end

local function FormatNumber(num, formatType)
	if not num then return "0" end

	if formatType == "currency" and num < 100 then
		return string.format("%.2f", num)
	else
		return ZO_CommaDelimitNumber(math.floor(num))
	end
end

local function FormatCount(num, zeroText, singularText, pluralText)
	local count = math.floor(num or 0)
	if count == 0 then
		return zeroText
	elseif count == 1 then
		return "1 " .. singularText
	else
		return zo_strformat("<<1>> <<2>>", FormatNumber(count), pluralText)
	end
end

local function AppendTtcPriceLines(tooltip, priceInfo, prefix, symbolGold, showListings, showSales)
	if not priceInfo then return end

	-- 1. Listings & Suggested Data
	if showListings then
		-- Suggested Price
		if priceInfo.SuggestedPrice ~= nil and priceInfo.SuggestedPrice > 0 then
			local minSuggest = FormatNumber(priceInfo.SuggestedPrice, "currency")
			local maxSuggest = FormatNumber(priceInfo.SuggestedPrice * 1.25, "currency")
			tooltip:AddLine(zo_strformat("|cf23d8e<<1>>Suggested: <<2>><<3>> - <<4>><<5>>|r", prefix, minSuggest, symbolGold, maxSuggest, symbolGold))
		end

		-- Aggregate Listings (Avg + range)
		if priceInfo.Avg ~= nil and priceInfo.Avg > 0 then
			local avg = FormatNumber(priceInfo.Avg, "currency")
			local minPrice = FormatNumber(priceInfo.Min or 0, "currency")
			local maxPrice = FormatNumber(priceInfo.Max or 0, "currency")
			local countStr = ""

			if priceInfo.EntryCount ~= nil and priceInfo.EntryCount > 0 then
				countStr = zo_strformat(" (<<1>> listings)", FormatNumber(priceInfo.EntryCount))
			end

			tooltip:AddLine(zo_strformat("|cf23d8e<<1>>Listings Avg: <<2>><<3>> (<<4>> - <<5>>)<<6>>|r", prefix, avg, symbolGold, minPrice, maxPrice, countStr))
		end
	end

	-- 2. Actual Sales Data (Compact line)
	if showSales then
		local salesAvg = priceInfo.SalesAvg or (priceInfo.Sales and priceInfo.Sales.Avg)
		local salesCount = priceInfo.SalesCount or (priceInfo.Sales and (priceInfo.Sales.Count or priceInfo.Sales.EntryCount))
		local salesMin = priceInfo.SalesMin or (priceInfo.Sales and priceInfo.Sales.Min)
		local salesMax = priceInfo.SalesMax or (priceInfo.Sales and priceInfo.Sales.Max)

		if salesAvg ~= nil and salesAvg > 0 then
			local sAvgStr = FormatNumber(salesAvg, "currency")
			local sDetails = ""

			if salesMin and salesMax and salesCount then
				sDetails = zo_strformat(" (<<1>> - <<2>>, <<3>> sold)", FormatNumber(salesMin, "currency"), FormatNumber(salesMax, "currency"), FormatNumber(salesCount))
			elseif salesCount then
				sDetails = zo_strformat(" (<<1>> sold)", FormatNumber(salesCount))
			end

			tooltip:AddLine(zo_strformat("|cf23d8e<<1>>Sales Avg: <<2>><<3>><<4>>|r", prefix, sAvgStr, symbolGold, sDetails))
		end
	end
end

local function AddInventoryPreInfo(tooltip, bagId, slotIndex)
    if not GPP or not GPP.savedVars then return end

    local itemLink = GetItemLink(bagId, slotIndex, LINK_STYLE_DEFAULT)
    if not itemLink or itemLink == "" then return end
	
	local itemType, specializedItemType = GetItemLinkItemType(itemLink)
	local symbolGold = "|t16:16:EsoUI/Art/currency/currency_gold.dds|t"

	-- Recipes
	if GPP.savedVars.recipes and itemType == ITEMTYPE_RECIPE then
		if(IsItemLinkRecipeKnown(itemLink)) then
			tooltip:AddLine(GetString(SI_RECIPE_ALREADY_KNOWN))
		else
			tooltip:AddLine(zo_strformat("|c7cfc00<<1>>|r", GetString(SI_USE_TO_LEARN_RECIPE)))
		end
	end

	-- Arkadius' Trade Tools
	if GPP.savedVars.att and ArkadiusTradeTools and ArkadiusTradeTools.Modules and ArkadiusTradeTools.Modules.Sales then
		local avgPrice = ArkadiusTradeTools.Modules.Sales:GetAveragePricePerItem(itemLink, nil, nil)

		if avgPrice ~= nil and avgPrice ~= 0 then
			tooltip:AddLine(zo_strformat("|cf58585ATT average price: <<1>><<2>> |r", FormatNumber(avgPrice, "currency"), symbolGold))
		end
	end

	-- ESO Trading Hub
	if (GPP.savedVars.ethl or GPP.savedVars.eths) and LibEsoHubPrices and LibEsoHubPrices.GetItemPriceData then
		local priceData = LibEsoHubPrices.GetItemPriceData(itemLink)
		
			if priceData ~= nil then

			-- Listing Prices
			if GPP.savedVars.ethl and priceData.averageListing ~= nil then
				local suggestedListingPriceMin	= priceData.suggestedListingPriceMin
				local suggestedListingPriceMax	= priceData.suggestedListingPriceMax
				local averageListing			= priceData.averageListing
				local numberOfListings			= priceData.numberOfListings
				local listingPriceMax			= priceData.listingPriceMax
				local listingPriceMin			= priceData.listingPriceMin

				tooltip:AddLine(zo_strformat("|cffff99ESO-Hub.com Listings Data|r"))

				if suggestedListingPriceMin ~= nil and suggestedListingPriceMax ~= nil then
					tooltip:AddLine(zo_strformat("Suggested price: <<1>><<2>> - <<3>><<4>>", FormatNumber(suggestedListingPriceMin, "currency"), symbolGold, FormatNumber(suggestedListingPriceMax, "currency"), symbolGold))
				end

				tooltip:AddLine(zo_strformat("Average price: <<1>><<2>>", FormatNumber(averageListing, "currency"), symbolGold))

				if listingPriceMax ~= nil and listingPriceMin ~= nil and numberOfListings ~= nil then
					tooltip:AddLine(zo_strformat("<<1>><<2>> - <<3>><<4>> in <<5>>", FormatNumber(listingPriceMin, "currency"), symbolGold, FormatNumber(listingPriceMax, "currency"), symbolGold, FormatCount(numberOfListings, "no listings", "listing", "listings")))
				end
			end

			-- Sales Prices
			if GPP.savedVars.eths and priceData.averageSales ~= nil then
				local suggestedSalesPriceMin	= priceData.suggestedSalesPriceMin
				local suggestedSalesPriceMax	= priceData.suggestedSalesPriceMax
				local averageSales				= priceData.averageSales
				local numberOfSales				= priceData.numberOfSales
				local salesPriceMax				= priceData.salesPriceMax
				local salesPriceMin				= priceData.salesPriceMin

				tooltip:AddLine(zo_strformat("|cffff99ESO-Hub.com Sales Data (Last 14 days)|r"))

				if suggestedSalesPriceMin ~= nil and suggestedSalesPriceMax ~= nil then
					tooltip:AddLine(zo_strformat("Suggested price: <<1>><<2>> - <<3>><<4>>", FormatNumber(suggestedSalesPriceMin, "currency"), symbolGold, FormatNumber(suggestedSalesPriceMax, "currency"), symbolGold))
				end

				tooltip:AddLine(zo_strformat("Average price: <<1>><<2>>", FormatNumber(averageSales, "currency"), symbolGold))

				if salesPriceMin ~= nil and salesPriceMax ~= nil and numberOfSales ~= nil then
					tooltip:AddLine(zo_strformat("<<1>><<2>> - <<3>><<4>> in <<5>>", FormatNumber(salesPriceMin, "currency"), symbolGold, FormatNumber(salesPriceMax, "currency"), symbolGold, FormatCount(numberOfSales, "no sales", "sale", "sales")))
				end
			end
		end
	end

	-- Master Merchant
	if GPP.savedVars.mm and (MasterMerchant and MasterMerchant.isInitialized == true) and (LibGuildStore and LibGuildStore.guildStoreReady == true) then
		local priceData = MasterMerchant:itemStats(itemLink, false)

		if priceData ~= nil then
			local avgPrice = priceData.avgPrice
			local numSales = priceData.numSales
			local numDays = priceData.numDays
			local numItems = priceData.numItems

			if 	avgPrice ~= nil and numSales ~= nil and numDays ~= nil and numItems ~= nil then
				tooltip:AddLine(zo_strformat("|c7171d1MM price (<<1>>/<<2>>, <<3>>): <<4>><<5>> |r", FormatCount(numSales, "no sales", "sale", "sales"), FormatCount(numItems, "no items", "item", "items"), FormatCount(numDays, "no days", "day", "days"), FormatNumber(avgPrice, "currency"), symbolGold))
			end

			-- Crafting Cost
			local craftCost, craftCostEach = MasterMerchant:itemCraftPrice(itemLink)

			if craftCost ~= nil and craftCostEach ~= nil then
				if (itemType == ITEMTYPE_POTION) or (itemType == ITEMTYPE_POISON) then
					tooltip:AddLine(zo_strformat("|c7171d1MM Craft cost: <<1>> (<<2>> each)<<3>> |r", FormatNumber(craftCost, "currency"), FormatNumber(craftCostEach, "currency"), symbolGold))

				elseif ((itemType == ITEMTYPE_DRINK) or (itemType == ITEMTYPE_FOOD) or
						(itemType == ITEMTYPE_RECIPE and
								(specializedItemType == SPECIALIZED_ITEMTYPE_RECIPE_PROVISIONING_STANDARD_FOOD or
										specializedItemType == SPECIALIZED_ITEMTYPE_RECIPE_PROVISIONING_STANDARD_DRINK))) then
					tooltip:AddLine(zo_strformat("|c7171d1MM Craft cost: <<1>> (<<2>> each)<<3>> |r", FormatNumber(craftCost, "currency"), FormatNumber(craftCostEach, "currency"), symbolGold))

				else
					tooltip:AddLine(zo_strformat("|c7171d1MM Craft cost: <<1>><<2>> |r", FormatNumber(craftCost, "currency"), symbolGold))
				end
			end

			-- Product Price
			if GPP.savedVars.recipes and itemType == ITEMTYPE_RECIPE then
				local resultItemLink = GetItemLinkRecipeResultItemLink(itemLink, LINK_STYLE_DEFAULT)
				if resultItemLink and resultItemLink ~= "" then
					local productPriceData = MasterMerchant:itemStats(resultItemLink, false)

					if productPriceData ~= nil then
						local productAvgPrice = productPriceData.avgPrice
						local productNumSales = productPriceData.numSales
						local productNumDays = productPriceData.numDays
						local productNumItems = productPriceData.numItems

						if productAvgPrice ~= nil and productNumSales ~= nil and productNumDays ~= nil and productNumItems ~= nil then
							tooltip:AddLine(zo_strformat("|c7171d1MM Product price (<<1>>/<<2>>, <<3>>): <<4>><<5>> |r", FormatCount(productNumSales, "no sales", "sale", "sales"), FormatCount(productNumItems, "no items", "item", "items"), FormatCount(productNumDays, "no days", "day", "days"), FormatNumber(productAvgPrice, "currency"), symbolGold))
						end
					end
				end
			end
		end
	end

	-- Tamriel Trade Centre
	local showTtcl = GPP.savedVars.ttcl
	local showTtcs = GPP.savedVars.ttcs

	if (showTtcl or showTtcs) and TamrielTradeCentre and TamrielTradeCentrePrice and TamrielTradeCentre_ItemInfo then
		-- Base Item
		local itemInfo = TamrielTradeCentre_ItemInfo:New(itemLink)
		if itemInfo then
			local priceInfo = TamrielTradeCentrePrice:GetPriceInfo(itemInfo)
			if priceInfo then
				AppendTtcPriceLines(tooltip, priceInfo, "TTC ", symbolGold, showTtcl, showTtcs)
			end
		end

		-- Recipe Result Product
		if GPP.savedVars.recipes and itemType == ITEMTYPE_RECIPE then
			local resultItemLink = GetItemLinkRecipeResultItemLink(itemLink, LINK_STYLE_DEFAULT)
			if resultItemLink and resultItemLink ~= "" then
				local resultItemInfo = TamrielTradeCentre_ItemInfo:New(resultItemLink)
				if resultItemInfo then
					local productPriceInfo = TamrielTradeCentrePrice:GetPriceInfo(resultItemInfo)
					if productPriceInfo then
						AppendTtcPriceLines(tooltip, productPriceInfo, "TTC Product ", symbolGold, showTtcl, showTtcs)
					end
				end
			end
		end
	end
end

-- Hook LayoutBagItem so pricing lines are added at the TOP of the card
local function InventoryHook(tooltipControl, method)
    if not (tooltipControl and tooltipControl[method]) then return end

    local origMethod = tooltipControl[method]
    tooltipControl[method] = function(control, bagId, slotIndex, ...)
        -- 1. Add your pricing at the top
        AddInventoryPreInfo(control, bagId, slotIndex)

        -- 2. Let ESO and external post-hooks run, suppressing ESO-Hub synchronously if active
        local suppressEsoHub = ShouldSuppressEsoHub()
        local ehpSv = nil
        local origListings, origSales
        if suppressEsoHub and LibEsoHubPrices and LibEsoHubPrices.internal and LibEsoHubPrices.internal.sv then
            ehpSv = LibEsoHubPrices.internal.sv
            origListings = ehpSv.showListingsTooltip
            origSales = ehpSv.showSalesTooltip
            ehpSv.showListingsTooltip = false
            ehpSv.showSalesTooltip = false
        end

        local ok, ret = pcall(origMethod, control, bagId, slotIndex, ...)

        if ehpSv then
            ehpSv.showListingsTooltip = origListings
            ehpSv.showSalesTooltip = origSales
        end

        if not ok then
            error(ret)
        end

        -- 3. If ESO-Hub injected its custom EHP_Tooltip control, hide it only when GPP handles ESO-Hub in Gamepad mode
        if suppressEsoHub then
            EnsureEsoHubTooltipHook()
            local ehpControl = _G["EHP_Tooltip"]
            if ehpControl then
                if not ehpControl:IsHidden() then
                    ehpControl:SetHidden(true)
                end
            elseif not ehpHooked then
                zo_callLater(EnsureEsoHubTooltipHook, 10)
            end
        end

        return ret
    end
end

-- Recursion guard to prevent the freeze when displaying equipped items
local isUpdatingEquipTooltip = false

local function HookCategoryEquipPreview(inventoryObj)
    if not inventoryObj then return end

    ZO_PostHook(inventoryObj, "UpdateCategoryLeftTooltip", function(self)
        if isUpdatingEquipTooltip then return end
        if not (GPP.savedVars and GPP.savedVars.invtooltip) then return end

        if self.selectedEquipSlot then
            isUpdatingEquipTooltip = true
            local bag = (self == COMPANION_EQUIPMENT_GAMEPAD) and BAG_COMPANION_WORN or BAG_WORN
            local ok, err = pcall(GAMEPAD_TOOLTIPS.LayoutBagItem, GAMEPAD_TOOLTIPS, GAMEPAD_LEFT_TOOLTIP, bag, self.selectedEquipSlot)
            isUpdatingEquipTooltip = false
            if not ok then
                error(err)
            end
        end
    end)
end

local function LoadModules()
    if isInitialized then return end

    -- Hook tooltip controls (left, right comparison, and movable tooltips)
    InventoryHook(GAMEPAD_TOOLTIPS:GetTooltip(GAMEPAD_LEFT_TOOLTIP), "LayoutBagItem")
    InventoryHook(GAMEPAD_TOOLTIPS:GetTooltip(GAMEPAD_RIGHT_TOOLTIP), "LayoutBagItem")
    InventoryHook(GAMEPAD_TOOLTIPS:GetTooltip(GAMEPAD_MOVABLE_TOOLTIP), "LayoutBagItem")

    -- Restore the second preview panel when scrolling equipped gear
    HookCategoryEquipPreview(GAMEPAD_INVENTORY)
    HookCategoryEquipPreview(COMPANION_EQUIPMENT_GAMEPAD)

    isInitialized = true
end

function GPP.OnAddOnLoaded(eventCode, addOnName)
    if addOnName ~= GPP.name then return end
    EVENT_MANAGER:UnregisterForEvent(GPP.name, eventCode)

    -- Saved Variables
    GPP.accountSavedVars = ZO_SavedVars:NewAccountWide("GamepadPlusSavedVars", 1, nil, GPP.defaults)
    GPP.characterSavedVars = ZO_SavedVars:NewCharacterIdSettings("GamepadPlusSavedVars", 1, nil, GPP.defaults)

    if GPP.characterSavedVars and GPP.characterSavedVars.accountwide then
        GPP.savedVars = GPP.accountSavedVars
    else
        GPP.savedVars = GPP.characterSavedVars or GPP.accountSavedVars or GPP.defaults
    end

    -- Settings menu
    GPP.LoadSettings()

    -- Hook tooltips ONLY after savedVars are guaranteed ready
    LoadModules()

    -- Attach one-time render-time suppression hook for ESO-Hub's tooltip control
    EVENT_MANAGER:RegisterForEvent(GPP.name, EVENT_PLAYER_ACTIVATED, function()
        EnsureEsoHubTooltipHook()
    end)
end

EVENT_MANAGER:RegisterForEvent(GPP.name, EVENT_ADD_ON_LOADED, GPP.OnAddOnLoaded)
