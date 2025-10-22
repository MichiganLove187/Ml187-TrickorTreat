local QBCore = exports['qb-core']:GetCoreObject()
local inCooldown = false
local activeClowns = {}
local houseNPCs = {}
local candyShopNPC = nil

CreateThread(function()
    if not Config.HalloweenSeason then return end
    
    local shopBlip = AddBlipForCoord(Config.CandyShop.npcLocation.x, Config.CandyShop.npcLocation.y, Config.CandyShop.npcLocation.z)
    SetBlipSprite(shopBlip, 484)
    SetBlipDisplay(shopBlip, 4)
    SetBlipScale(shopBlip, 0.8)
    SetBlipColour(shopBlip, 27)
    SetBlipAsShortRange(shopBlip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Halloween Candy Shop")
    EndTextCommandSetBlipName(shopBlip)

    for k, house in pairs(Config.Houses) do
        local houseBlip = AddBlipForCoord(house.doorLocation.x, house.doorLocation.y, house.doorLocation.z)
        SetBlipSprite(houseBlip, 476)
        SetBlipDisplay(houseBlip, 4)
        SetBlipScale(houseBlip, 0.6)
        SetBlipColour(houseBlip, 27)
        SetBlipAsShortRange(houseBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Trick or Treat House")
        EndTextCommandSetBlipName(houseBlip)
    end
end)

CreateThread(function()
    RequestModel(GetHashKey(Config.CandyShop.npcModel))
    while not HasModelLoaded(GetHashKey(Config.CandyShop.npcModel)) do
        Wait(1)
    end
    
    candyShopNPC = CreatePed(4, GetHashKey(Config.CandyShop.npcModel), Config.CandyShop.npcLocation.x, Config.CandyShop.npcLocation.y, Config.CandyShop.npcLocation.z - 1.0, Config.CandyShop.npcLocation.w, false, true)
    FreezeEntityPosition(candyShopNPC, true)
    SetEntityInvincible(candyShopNPC, true)
    SetBlockingOfNonTemporaryEvents(candyShopNPC, true)
    
    exports['qb-target']:AddTargetEntity(candyShopNPC, {
        options = {
            {
                type = "client",
                event = "halloween:openShop",
                icon = "fas fa-candy-cane",
                label = "Trade Candy for Rewards"
            }
        },
        distance = 2.5
    })
end)

CreateThread(function()
    for k, house in pairs(Config.Houses) do
        exports['qb-target']:AddBoxZone("halloween_house_"..k, vector3(house.doorLocation.x, house.doorLocation.y, house.doorLocation.z), 1.5, 1.5, {
            name = "halloween_house_"..k,
            heading = house.doorLocation.w,
            debugPoly = false,
            minZ = house.doorLocation.z - 1,
            maxZ = house.doorLocation.z + 2,
        }, {
            options = {
                {
                    type = "client",
                    event = "halloween:trickOrTreat",
                    icon = "fas fa-door-closed",
                    label = "Trick or Treat!",
                    houseId = k
                }
            },
            distance = 2.5
        })
    end
end)

RegisterNetEvent('halloween:trickOrTreat', function(data)
    local houseId = data.houseId
    local house = Config.Houses[houseId]
    
    if not house then return end
    if inCooldown then
        QBCore.Functions.Notify(Config.Messages.cooldown, "error")
        return
    end
    
    QBCore.Functions.Progressbar("knock_door", Config.Messages.knock_door, 3000, false, true, {
        disableMovement = true,
        disableCarMovement = true,
        disableMouse = false,
        disableCombat = true,
    }, {
        animDict = "timetable@jimmy@doorknock@",
        anim = "knockdoor_idle",
        flags = 16,
    }, {}, {}, function()
        TriggerServerEvent('halloween:processTrickOrTreat', houseId)
    end, function()
        QBCore.Functions.Notify("Cancelled", "error")
    end)
end)

RegisterNetEvent('halloween:receiveResult', function(result, trickType, candies)
    local houseId = result.houseId
    local house = Config.Houses[houseId]
    
    SpawnHouseNPC(houseId)
    
    if result.isTrick then
        QBCore.Functions.Notify(Config.Messages.tricked, "error")
        HandleTrick(trickType, house.npcSpawn)
    else
        QBCore.Functions.Notify("You received " .. #candies .. " pieces of candy!", "success")
        for k, candy in pairs(candies) do
            QBCore.Functions.Notify("+1 " .. candy.name, "success")
        end
    end
    
    inCooldown = true
    SetTimeout(Config.Cooldown, function()
        inCooldown = false
    end)
    
    SetTimeout(10000, function()
        if houseNPCs[houseId] then
            DeleteEntity(houseNPCs[houseId])
            houseNPCs[houseId] = nil
        end
    end)
end)

function SpawnHouseNPC(houseId)
    local house = Config.Houses[houseId]
    if not house then return end
    
    RequestModel(GetHashKey(house.model))
    while not HasModelLoaded(GetHashKey(house.model)) do
        Wait(1)
    end
    
    houseNPCs[houseId] = CreatePed(4, GetHashKey(house.model), house.npcSpawn.x, house.npcSpawn.y, house.npcSpawn.z - 1.0, house.npcSpawn.w, false, true)
    FreezeEntityPosition(houseNPCs[houseId], true)
    SetEntityInvincible(houseNPCs[houseId], true)
    SetBlockingOfNonTemporaryEvents(houseNPCs[houseId], true)
    
    TaskStartScenarioInPlace(houseNPCs[houseId], "WORLD_HUMAN_STAND_MOBILE", 0, true)
end

function HandleTrick(trickType, location)
    if trickType == "clown_attack" then
        TriggerClownAttack(location)
    elseif trickType == "jumpscare_ghost" then
        TriggerGhostJumpScare()
    elseif trickType == "jumpscare_scream" then
        TriggerScreamJumpScare()
    elseif trickType == "sudden_clown" then
        TriggerSuddenClown()
    elseif trickType == "bad_candy" then
        local trick = Config.Tricks.bad_candy
        local playerPed = PlayerPedId()
        SetEntityHealth(playerPed, GetEntityHealth(playerPed) - trick.healthLoss)
        QBCore.Functions.Notify(trick.message, "error")
    elseif trickType == "spooky_effect" then
        local trick = Config.Tricks.spooky_effect
        AnimpostfxPlay(trick.effect, 0, true)
        SetTimeout(trick.duration, function()
            AnimpostfxStop(trick.effect)
        end)
    elseif trickType == "police_report" then
        local trick = Config.Tricks.police_report
        SetPlayerWantedLevel(PlayerId(), trick.wantedLevel, false)
        SetPlayerWantedLevelNow(PlayerId(), false)
        QBCore.Functions.Notify("The homeowner called the police on you!", "error")
    elseif trickType == "item_loss" then
        local trick = Config.Tricks.item_loss
        TriggerServerEvent('halloween:stealCash')
        QBCore.Functions.Notify(trick.message, "error")
    end
end

function TriggerGhostJumpScare()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local behindPlayer = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, -1.0, 0.0)
    
    RequestModel(GetHashKey(Config.Tricks.jumpscare_ghost.model))
    while not HasModelLoaded(GetHashKey(Config.Tricks.jumpscare_ghost.model)) do
        Wait(1)
    end
    
    local ghost = CreatePed(4, GetHashKey(Config.Tricks.jumpscare_ghost.model), behindPlayer.x, behindPlayer.y, behindPlayer.z, 0.0, true, true)
    
    SetEntityAlpha(ghost, 150, false)
    SetPedDiesWhenInjured(ghost, false)
    SetEntityInvincible(ghost, true)
    
    AnimpostfxPlay(Config.Tricks.jumpscare_ghost.screenEffect, 0, true)
    
    TaskTurnPedToFaceEntity(ghost, playerPed, 1000)
    
    PlaySoundFrontend(-1, "Bed", "WastedSounds", true)
    
    QBCore.Functions.Notify("A ghost appears behind you!", "error")
    
    SetTimeout(3000, function()
        if DoesEntityExist(ghost) then
            DeleteEntity(ghost)
        end
        AnimpostfxStop(Config.Tricks.jumpscare_ghost.screenEffect)
    end)
end

function TriggerScreamJumpScare()
    AnimpostfxPlay(Config.Tricks.jumpscare_scream.screenEffect, 0, true)
    
    if Config.Tricks.jumpscare_scream.flashEffect then
        StartScreenEffect("DeathFailOut", 0, true)
    end
    
    PlaySoundFrontend(-1, "Scream", "TREVOR_BUNKER_SCRAWL_SOUNDS", true)
    
    ShakeGameplayCam("LARGE_EXPLOSION_SHAKE", 1.0)
    
    QBCore.Functions.Notify("A blood-curdling scream echoes around you!", "error")
    
    SetTimeout(4000, function()
        AnimpostfxStop(Config.Tricks.jumpscare_scream.screenEffect)
        StopScreenEffect("DeathFailOut")
        StopGameplayCamShaking(true)
    end)
end

function TriggerSuddenClown()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local inFront = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, 1.5, 0.0)
    
    RequestModel(GetHashKey(Config.Tricks.sudden_clown.model))
    while not HasModelLoaded(GetHashKey(Config.Tricks.sudden_clown.model)) do
        Wait(1)
    end
    
    local clown = CreatePed(4, GetHashKey(Config.Tricks.sudden_clown.model), inFront.x, inFront.y, inFront.z, 0.0, true, true)
    
    FreezeEntityPosition(clown, true)
    SetEntityInvincible(clown, true)
    
    PlaySoundFrontend(-1, "Honk", "DLC_Apartment_Yacht_Stream", true)
    
    TaskTurnPedToFaceEntity(clown, playerPed, 1000)
    
    TaskStartScenarioInPlace(clown, "WORLD_HUMAN_STAND_MOBILE", 0, true)
    
    StartScreenEffect("DeathFailOut", 0, true)
    
    QBCore.Functions.Notify("A clown appears right in front of you!", "error")
    
    SetTimeout(2500, function()
        if DoesEntityExist(clown) then
            DeleteEntity(clown)
        end
        StopScreenEffect("DeathFailOut")
    end)
end

function TriggerClownAttack(location)
    local playerPed = PlayerPedId()
    
    StartScreenEffect("DeathFailOut", 0, true)
    ShakeGameplayCam("LARGE_EXPLOSION_SHAKE", 1.0)
    
    PlaySoundFrontend(-1, "Honk", "DLC_Apartment_Yacht_Stream", true)
    
    SetTimeout(2000, function()
        StopScreenEffect("DeathFailOut")
        
        for k, clown in pairs(Config.Tricks.clown_attack.clowns) do
            RequestModel(GetHashKey(clown.model))
            while not HasModelLoaded(GetHashKey(clown.model)) do
                Wait(1)
            end
            
            local clownPed = CreatePed(4, GetHashKey(clown.model), location.x + math.random(-5, 5), location.y + math.random(-5, 5), location.z, 0.0, true, true)
            table.insert(activeClowns, clownPed)
            
            GiveWeaponToPed(clownPed, GetHashKey(clown.weapon), 999, false, true)
            SetPedCombatAttributes(clownPed, 46, true)
            SetPedFleeAttributes(clownPed, 0, 0)
            SetPedAsEnemy(clownPed, true)
            TaskCombatPed(clownPed, playerPed, 0, 16)
            
            SetTimeout(120000, function()
                if DoesEntityExist(clownPed) then
                    DeleteEntity(clownPed)
                end
            end)
        end
        
        QBCore.Functions.Notify("Killer clowns are attacking! Run!", "error")
    end)
end

RegisterNetEvent('halloween:openShop', function()
    TriggerServerEvent('halloween:openShop')
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
       
        if candyShopNPC then
            DeleteEntity(candyShopNPC)
        end
        
        for k, npc in pairs(houseNPCs) do
            if DoesEntityExist(npc) then
                DeleteEntity(npc)
            end
        end
        
        for k, clown in pairs(activeClowns) do
            if DoesEntityExist(clown) then
                DeleteEntity(clown)
            end
        end
        
        for k, house in pairs(Config.Houses) do
            exports['qb-target']:RemoveZone("halloween_house_"..k)
        end
    end
end)