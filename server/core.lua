local frameworkName = Bridge.ResolveFramework()
local inventoryName = Bridge.ResolveInventory()

exter = nil

if frameworkName == 'qbcore' and GetResourceState(Config.FrameworkFolder.qbcore) == 'started' then
    exter = exports[Config.FrameworkFolder.qbcore]:GetCoreObject()
elseif frameworkName == 'qbox' and GetResourceState(Config.FrameworkFolder.qbox) == 'started' then
    exter = exports[Config.FrameworkFolder.qbox]:GetCoreObject()
elseif frameworkName == 'esx' and GetResourceState(Config.FrameworkFolder.esx) == 'started' then
    exter = exports[Config.FrameworkFolder.esx]:getSharedObject()
end

function GetPlayer(src)
    if exter and (frameworkName == 'qbcore' or frameworkName == 'qbox') then
        return exter.Functions.GetPlayer(src)
    elseif exter and frameworkName == 'esx' then
        return exter.GetPlayerFromId(src)
    end

    return nil
end

function Notify(src, msg, typ)
    TriggerClientEvent('ox_lib:notify', src, { description = msg, type = typ or 'inform' })
    TriggerClientEvent('chat:addMessage', src, { args = { '[Mosley]', msg } })
end

function RegisterCallback(name, func)
    if exter and (frameworkName == 'qbcore' or frameworkName == 'qbox') then
        exter.Functions.CreateCallback(name, func)
    elseif exter and frameworkName == 'esx' then
        exter.RegisterServerCallback(name, func)
    end
end

function AddMoney(player, amount)
    if not player then return end

    if frameworkName == 'qbcore' or frameworkName == 'qbox' then
        player.Functions.AddMoney('cash', amount, 'mosley-job')
    elseif frameworkName == 'esx' then
        player.addAccountMoney('money', amount)
    end
end

local function withOxInventory(fn, ...)
    if GetResourceState('ox_inventory') ~= 'started' then return nil end
    return fn(...)
end

function HasItem(player, item)
    if not player then return false end

    if inventoryName == 'ox_inventory' then
        local count = withOxInventory(exports.ox_inventory.GetItem, exports.ox_inventory, player.source, item, nil, true)
        return (count or 0) > 0
    end

    if frameworkName == 'qbcore' or frameworkName == 'qbox' then
        return player.Functions.GetItemByName(item) ~= nil
    elseif frameworkName == 'esx' then
        local invItem = player.getInventoryItem(item)
        return invItem and invItem.count and invItem.count > 0
    end

    return false
end

function ItemManager(item, amount, operation, player, info)
    if not player then return false end

    if inventoryName == 'ox_inventory' then
        if operation == 'remove' then
            return withOxInventory(exports.ox_inventory.RemoveItem, exports.ox_inventory, player.source, item, amount) or false
        end
        return withOxInventory(exports.ox_inventory.AddItem, exports.ox_inventory, player.source, item, amount, info) or false
    end

    if frameworkName == 'qbcore' or frameworkName == 'qbox' then
        if operation == 'remove' then
            return player.Functions.RemoveItem(item, amount)
        end
        return player.Functions.AddItem(item, amount, false, info)
    elseif frameworkName == 'esx' then
        if operation == 'remove' then
            player.removeInventoryItem(item, amount)
        else
            player.addInventoryItem(item, amount)
        end
        return true
    end

    return false
end

function RegisterUseableItem(item, cb)
    if exter and (frameworkName == 'qbcore' or frameworkName == 'qbox') then
        exter.Functions.CreateUseableItem(item, cb)
    elseif exter and frameworkName == 'esx' then
        exter.RegisterUsableItem(item, cb)
    end
end
