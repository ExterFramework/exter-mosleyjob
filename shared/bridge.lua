Bridge = Bridge or {}

local function isStarted(resource)
    return resource and GetResourceState(resource) == 'started'
end

function Bridge.ResolveFramework()
    if type(Config.Framework) == 'string' and Config.Framework ~= 'auto' then
        return string.lower(Config.Framework)
    end

    if isStarted('qbx_core') then return 'qbox' end
    if isStarted('qb-core') then return 'qbcore' end
    if isStarted('es_extended') then return 'esx' end

    return 'standalone'
end

function Bridge.ResolveInventory()
    if type(Config.Inventory) == 'string' and Config.Inventory ~= 'auto' then
        return string.lower(Config.Inventory)
    end

    local order = {
        'ox_inventory',
        'qb-inventory',
        'qs-inventory',
        'esx_inventoryhud',
        'esx_inventory',
    }

    for _, res in ipairs(order) do
        if isStarted(res) then
            return string.lower(res)
        end
    end

    return 'framework'
end

function Bridge.ResolveFuelSystem()
    if type(Config.FuelSystem) == 'string' and Config.FuelSystem ~= 'auto' then
        return string.lower(Config.FuelSystem)
    end

    local order = {
        'ox_fuel',
        'cdn-fuel',
        'legacyfuel',
        'qb-fuel',
    }

    for _, res in ipairs(order) do
        if isStarted(res) then
            return string.lower(res)
        end
    end

    return 'none'
end
