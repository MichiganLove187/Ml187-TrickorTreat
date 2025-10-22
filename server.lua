local QBCore = exports['qb-core']:GetCoreObject()

RegisterServerEvent('halloween:processTrickOrTreat', function(houseId)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local house = Config.Houses[houseId]
    if not house then
        TriggerClientEvent('QBCore:Notify', src, Config.Messages.no_houses, 'error')
        return
    end

    local isTrick = math.random() < Config.TrickChance
    local trickType = nil
    local candies = {}

    if isTrick then

        local trickChance = math.random()
        local currentChance = 0
        
        for trickName, trick in pairs(Config.Tricks) do
            currentChance = currentChance + trick.chance
            if trickChance <= currentChance then
                trickType = trickName
                break
            end
        end
    else

        local candyCount = math.random(1, Config.MaxCandiesPerHouse)
        for i = 1, candyCount do
            local candyChance = math.random()
            local currentChance = 0
            
            for candyName, candy in pairs(Config.Candies) do
                currentChance = currentChance + candy.chance
                if candyChance <= currentChance then
                    Player.Functions.AddItem(candyName, 1)
                    table.insert(candies, candy)
                    break
                end
            end
        end
    end

    
    TriggerClientEvent('halloween:receiveResult', src, {
        houseId = houseId,
        isTrick = isTrick
    }, trickType, candies)
end)

RegisterServerEvent('halloween:stealCash', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local cash = Player.Functions.GetMoney('cash')
    local stealAmount = math.min(Config.Tricks.item_loss.cashLoss, cash)
    
    if stealAmount > 0 then
        Player.Functions.RemoveMoney('cash', stealAmount)
        TriggerClientEvent('QBCore:Notify', src, "Lost $" .. stealAmount .. " cash!", "error")
    end
end)

RegisterServerEvent('halloween:openShop', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    local totalPoints = 0
    local candyCounts = {}
    
    for candyName, candy in pairs(Config.Candies) do
        local item = Player.Functions.GetItemByName(candyName)
        local amount = item and item.amount or 0
        candyCounts[candyName] = amount
        totalPoints = totalPoints + (amount * candy.value)
    end
    
    local menu = {
        {
            header = "🎃 Spooky Sam's Candy Shop 🎃",
            txt = "Total Candy Points: " .. totalPoints,
            isMenuHeader = true
        }
    }
    
    menu[#menu+1] = {
        header = "Your Candies",
        txt = "Regular: " .. (candyCounts["regular_candy"] or 0) .. " | Chocolate: " .. (candyCounts["chocolate_bar"] or 0) .. " | Special: " .. (candyCounts["special_candy"] or 0) .. " | Golden: " .. (candyCounts["golden_candy"] or 0),
        isMenuHeader = true
    }
    
    menu[#menu+1] = {
        header = "--- REWARDS ---",
        txt = "Trade your candy points for rewards!",
        isMenuHeader = true
    }
    
    for k, reward in pairs(Config.Rewards) do
        local canAfford = totalPoints >= reward.cost
        
        local rewardItems = ""
        for i, item in ipairs(reward.items) do
            rewardItems = rewardItems .. item.amount .. "x " .. item.label .. " "
        end
        
        menu[#menu+1] = {
            header = reward.name .. " - " .. reward.cost .. " Points",
            txt = rewardItems .. (canAfford and " - AVAILABLE" or " - NEED MORE POINTS"),
            params = {
                isServer = true,
                event = "halloween:attemptPurchase",
                args = {
                    rewardIndex = k
                }
            },
            disabled = not canAfford
        }
    end
    
    menu[#menu+1] = {
        header = "Close Shop",
        txt = "",
        params = {
            event = "qb-menu:client:closeMenu"
        }
    }
    
    TriggerClientEvent('qb-menu:client:openMenu', src, menu)
end)

RegisterServerEvent('halloween:attemptPurchase', function(data)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local rewardIndex = data.rewardIndex
    local reward = Config.Rewards[rewardIndex]
    
    if not reward then
        TriggerClientEvent('QBCore:Notify', src, "Invalid reward selection!", "error")
        return
    end
    
    local totalPoints = 0
    local candyItems = {}
    
    for candyName, candy in pairs(Config.Candies) do
        local item = Player.Functions.GetItemByName(candyName)
        if item then
            totalPoints = totalPoints + (item.amount * candy.value)
            candyItems[candyName] = item.amount
        end
    end
    
    if totalPoints < reward.cost then
        TriggerClientEvent('QBCore:Notify', src, "Not enough candy points! You need " .. reward.cost .. " but only have " .. totalPoints, "error")
        return
    end
    
    local pointsToRemove = reward.cost
    local removedCandies = {}
    
    local sortedCandies = {}
    for candyName, candy in pairs(Config.Candies) do
        if candyItems[candyName] and candyItems[candyName] > 0 then
            table.insert(sortedCandies, {
                name = candyName, 
                value = candy.value, 
                amount = candyItems[candyName]
            })
        end
    end
    table.sort(sortedCandies, function(a, b) return a.value < b.value end)
    
    for _, candy in ipairs(sortedCandies) do
        if pointsToRemove <= 0 then break end
        
        local candiesToRemove = math.min(candy.amount, math.ceil(pointsToRemove / candy.value))
        if candiesToRemove > 0 then
            local removed = Player.Functions.RemoveItem(candy.name, candiesToRemove)
            if removed then
                pointsToRemove = pointsToRemove - (candiesToRemove * candy.value)
                table.insert(removedCandies, candiesToRemove .. "x " .. Config.Candies[candy.name].name)
                TriggerClientEvent('QBCore:Notify', src, "Used " .. candiesToRemove .. "x " .. Config.Candies[candy.name].name, "primary")
            end
        end
    end
    
    if pointsToRemove > 0 then
        TriggerClientEvent('QBCore:Notify', src, "Failed to process transaction. Please try again.", "error")
        return
    end
    
    local success = true
    for _, item in ipairs(reward.items) do
        local added = Player.Functions.AddItem(item.name, item.amount)
        if not added then
            success = false
            TriggerClientEvent('QBCore:Notify', src, "Failed to give " .. item.label, "error")
        else
            TriggerClientEvent('QBCore:Notify', src, "Received " .. item.amount .. "x " .. item.label, "success")
        end
    end
    
    if success then
        TriggerClientEvent('QBCore:Notify', src, "Successfully purchased " .. reward.name .. "!", "success")
        
        SetTimeout(500, function()
            TriggerEvent('halloween:openShop', src)
        end)
    else
        TriggerClientEvent('QBCore:Notify', src, "There was an issue with your purchase.", "error")
    end
end)

QBCore.Commands.Add("checkcandy", "Check your candy points", {}, false, function(source, args)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    
    local totalPoints = 0
    local candyCounts = {}
    
    for candyName, candy in pairs(Config.Candies) do
        local item = Player.Functions.GetItemByName(candyName)
        local amount = item and item.amount or 0
        candyCounts[candyName] = amount
        totalPoints = totalPoints + (amount * candy.value)
    end
    
    TriggerClientEvent('QBCore:Notify', src, "Total Points: " .. totalPoints, "primary")
    TriggerClientEvent('QBCore:Notify', src, "Regular: " .. (candyCounts["regular_candy"] or 0) .. " | Chocolate: " .. (candyCounts["chocolate_bar"] or 0) .. " | Special: " .. (candyCounts["special_candy"] or 0) .. " | Golden: " .. (candyCounts["golden_candy"] or 0), "primary")
end)