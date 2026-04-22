local function getRandomUpgrades()
    local selected = {}
    local categories = {}

    for category in pairs(Config.UpgradeCategories) do
        categories[#categories + 1] = category
    end

    for i = #categories, 2, -1 do
        local j = math.random(i)
        categories[i], categories[j] = categories[j], categories[i]
    end

    local total = math.random(4, math.min(6, #categories))

    for i = 1, total do
        local category = categories[i]
        local data = Config.UpgradeCategories[category]
        local opts = data.options

        if category == 'neon' then
            selected[data.item] = {
                item = data.item,
                left = true,
                right = true,
                front = true,
                back = true,
                color = opts[math.random(#opts)]
            }
        elseif category == 'color' then
            selected[data.item] = {
                item = data.item,
                primary = opts.primary[math.random(#opts.primary)],
                secondary = opts.secondary[math.random(#opts.secondary)],
                pearlescent = opts.pearlescent[math.random(#opts.pearlescent)],
                wheel = opts.wheel[math.random(#opts.wheel)]
            }
        else
            selected[data.item] = {
                item = data.item,
                value = opts[math.random(#opts)]
            }
        end
    end

    return selected
end

local function randomFrom(list)
    return list[math.random(#list)]
end

RegisterNetEvent('exter-mosleyjob:sv:giveUpgradeItems', function(groupId)
    local src = source
    local player = GetPlayer(src)
    if not player then return end

    local upgrades = getRandomUpgrades()
    local count = 0

    for _, upgrade in pairs(upgrades) do
        if ItemManager(upgrade.item, 1, 'add', player) then
            count = count + 1
        end
    end

    exports['exter-groupsystem']:GroupEvent(groupId, 'exter-mosleyjob:cl:getUpgrades', { upgrades })
    TriggerEvent('exter-mosleyjob:sv:updateStatus', groupId, 0, count)
end)

RegisterNetEvent('exter-mosleyjob:sv:initt', function(groupId)
    local selectedJob = randomFrom(Config.jobs)
    local vehModel = randomFrom(Config.jobVehicles)
    local offerWait = math.random(6000, 15000)

    exports['exter-groupsystem']:GroupEvent(groupId, 'exter-mosleyjob:cl:startJob', { vehModel, selectedJob.ped, selectedJob.veh, offerWait })
end)

RegisterNetEvent('exter-mosleyjob:sv:bridge', function(groupId)
    exports['exter-groupsystem']:GroupEvent(groupId, 'exter-mosleyjob:cl:bridge', {})
end)

RegisterNetEvent('exter-mosleyjob:sv:antibich', function(groupId)
    local src = source
    local player = GetPlayer(src)
    if not player then return end

    local minPay = math.min(Config.Payment.min, Config.Payment.max)
    local maxPay = math.max(Config.Payment.min, Config.Payment.max)
    local pay = math.random(minPay, maxPay)

    AddMoney(player, pay)
    TriggerEvent('exter-contacts:modifyRepS', src, "Mosley's", Config.GainRep)
    Notify(src, ('You got paid $%s'):format(pay), 'success')

    exports['exter-groupsystem']:GroupEvent(groupId, 'exter-mosleyjob:clear', {})
end)

RegisterNetEvent('exter-mosleyjob:sv:assignDV', function(netId, groupId, interactionId)
    exports['exter-groupsystem']:GroupEvent(groupId, 'exter-mosleyjob:cl:assignDV', { netId, interactionId })
end)

RegisterNetEvent('exter-mosleyjob:sv:updateStatus', function(groupId, installed, total, item)
    if item then
        local player = GetPlayer(source)
        ItemManager(item, 1, 'remove', player)
    end

    if installed < total then
        exports['exter-groupsystem']:GroupEvent(groupId, 'exter-mosleyjob:cl:updateStatus', { installed, total })
    else
        exports['exter-groupsystem']:GroupEvent(groupId, 'exter-mosleyjob:cl:returnVeh', { installed, total })
    end
end)

for _, data in pairs(Config.UpgradeCategories) do
    RegisterUseableItem(data.item, function(src)
        local player = GetPlayer(src)
        if not player or not HasItem(player, data.item) then return end
        TriggerClientEvent('exter-mosleyjob:upgradeVehicle', src, data.item)
    end)
end
