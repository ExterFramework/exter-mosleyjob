local frameworkName = Bridge.ResolveFramework()
local fuelSystem = Bridge.ResolveFuelSystem()

exter = nil

if frameworkName == 'qbcore' and GetResourceState(Config.FrameworkFolder.qbcore) == 'started' then
    exter = exports[Config.FrameworkFolder.qbcore]:GetCoreObject()
elseif frameworkName == 'qbox' and GetResourceState(Config.FrameworkFolder.qbox) == 'started' then
    exter = exports[Config.FrameworkFolder.qbox]:GetCoreObject()
elseif frameworkName == 'esx' and GetResourceState(Config.FrameworkFolder.esx) == 'started' then
    exter = exports[Config.FrameworkFolder.esx]:getSharedObject()
end

function Notify(msg, typ)
    if exter and (frameworkName == 'qbcore' or frameworkName == 'qbox') then
        exter.Functions.Notify(msg, typ or 'primary')
        return
    end

    if exter and frameworkName == 'esx' then
        exter.ShowNotification(msg)
        return
    end

    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end

function TriggerCallback(name, cb, ...)
    if exter and (frameworkName == 'qbcore' or frameworkName == 'qbox') then
        exter.Functions.TriggerCallback(name, cb, ...)
    elseif exter and frameworkName == 'esx' then
        exter.TriggerServerCallback(name, cb, ...)
    else
        cb(nil)
    end
end

function ProgBar(name, label, duration, disableOptions, animOptions, onFinish, onCancel)
    if exter and (frameworkName == 'qbcore' or frameworkName == 'qbox') then
        exter.Functions.Progressbar(name, label, duration, false, true, disableOptions, animOptions, {}, {}, onFinish, onCancel)
        return
    end

    if frameworkName == 'esx' and GetResourceState('esx_progressbar') == 'started' then
        exports.esx_progressbar:Progressbar(name, duration, {
            FreezePlayer = disableOptions.disableMovement,
            animation = {
                type = 'anim',
                dict = animOptions.animDict,
                lib = animOptions.anim
            },
            onFinish = onFinish,
            onCancel = onCancel
        })
        return
    end

    Wait(duration)
    if onFinish then onFinish() end
end

function SpawnJobVehicle(model, coords, cb)
    if exter and (frameworkName == 'qbcore' or frameworkName == 'qbox') then
        exter.Functions.SpawnVehicle(model, cb, coords, true)
        return
    end

    if exter and frameworkName == 'esx' then
        exter.Game.SpawnVehicle(model, coords, coords.w, cb)
        return
    end

    local hash = joaat(model)
    RequestModel(hash)
    while not HasModelLoaded(hash) do Wait(50) end
    local veh = CreateVehicle(hash, coords.x, coords.y, coords.z, coords.w, true, true)
    SetModelAsNoLongerNeeded(hash)
    cb(veh)
end

function GiveVehicleKeys(vehicle)
    local plate = GetVehicleNumberPlateText(vehicle)
    TriggerEvent('vehiclekeys:client:SetOwner', plate)
    TriggerEvent('keys:received', plate)
    TriggerEvent('qb-vehiclekeys:client:AddKeys', plate)
end

function SetVehicleFuel(vehicle)
    local fuel = Config.SpawnFuel or 100.0

    if fuelSystem == 'legacyfuel' and GetResourceState('LegacyFuel') == 'started' then
        exports.LegacyFuel:SetFuel(vehicle, fuel)
    elseif fuelSystem == 'cdn-fuel' and GetResourceState('cdn-fuel') == 'started' then
        exports['cdn-fuel']:SetFuel(vehicle, fuel)
    elseif fuelSystem == 'qb-fuel' and GetResourceState('qb-fuel') == 'started' then
        exports['qb-fuel']:SetFuel(vehicle, fuel)
    elseif fuelSystem == 'ox_fuel' and GetResourceState('ox_fuel') == 'started' then
        Entity(vehicle).state.fuel = fuel
    else
        SetVehicleFuelLevel(vehicle, fuel)
    end
end
