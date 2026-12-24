local QBCore = GetResourceState('qb-core') == 'started' and exports['qb-core']:GetCoreObject() or nil
local zones, models, entities, bones = {}, {}, {}, {}
local entityModels = {}
local types = { {}, {}, {}, {} }
local anything = {}
local theme, aim, aimDistance, zoneId = {}, nil, 0.0, 0
for k, v in pairs(Config.Theme) do theme[k] = v end
local active, focus, allowed = false, false, true
local shown, target = {}, nil

local function export(name, fn)
    exports(name, fn)
    AddEventHandler('__cfx_export_qb-target_' .. name, function(set) set(fn) end)
end

local function exportOx(name, fn)
    exports(name, fn)
    AddEventHandler('__cfx_export_ox_target_' .. name, function(set) set(fn) end)
end

local function list(v)
    if type(v) == 'table' then return v end
    return { v }
end

local function add(store, params)
    local owner = GetInvokingResource()
    for _, o in ipairs(params.options or {}) do
        local copy = {}
        for k, v in pairs(o) do copy[k] = v end
        copy.distance = o.distance or params.distance or Config.MaxDistance
        copy.owner = owner
        store[o.ox and o.name or o.label] = copy
    end
end

local function drop(store, labels)
    if not store then return end
    if labels then
        for _, l in ipairs(list(labels)) do store[l] = nil end
    else
        for l in pairs(store) do store[l] = nil end
    end
end

local function addZone(name, zone, params)
    zone.options, zone.owner = {}, GetInvokingResource()
    add(zone.options, params)
    zones[name] = zone
    return zone
end

export('AddBoxZone', function(name, center, length, width, opts, params)
    return addZone(name, { center = center, length = length, width = width, heading = opts.heading, minZ = opts.minZ, maxZ = opts.maxZ }, params)
end)
export('AddCircleZone', function(name, center, radius, _, params)
    return addZone(name, { center = center, radius = radius }, params)
end)
export('AddPolyZone', function(name, points, opts, params)
    return addZone(name, { points = points, minZ = opts.minZ, maxZ = opts.maxZ }, params)
end)
export('RemoveZone', function(name)
    if type(name) == 'table' then name = name.name end
    if name then zones[name] = nil end
end)

local function keyed(store, keys, params)
    for _, k in ipairs(list(keys)) do
        store[k] = store[k] or {}
        add(store[k], params)
    end
end

local function unkeyed(store, keys, labels)
    for _, k in ipairs(list(keys)) do drop(store[k], labels) end
end

local function entityKey(e)
    if NetworkGetEntityIsNetworked(e) then return 'n' .. NetworkGetNetworkIdFromEntity(e) end
    return 'e' .. e
end

local function entityKeys(v)
    local keys = {}
    for _, e in ipairs(list(v)) do
        if DoesEntityExist(e) then
            keys[#keys + 1] = entityKey(e)
        elseif NetworkDoesNetworkIdExist(e) then
            keys[#keys + 1] = 'n' .. e
        end
    end
    return keys
end

local function modelKeys(v)
    local keys = {}
    for i, m in ipairs(list(v)) do keys[i] = type(m) == 'string' and joaat(m) or m end
    return keys
end

local function addEntities(keys, params)
    keyed(entities, keys, params)
    for _, key in ipairs(keys) do
        local handle = key:sub(1, 1) == 'e' and tonumber(key:sub(2)) or NetworkGetEntityFromNetworkId(tonumber(key:sub(2)))
        if handle and DoesEntityExist(handle) then entityModels[key] = GetEntityModel(handle) end
    end
end

export('AddTargetEntity', function(e, params) addEntities(entityKeys(e), params) end)
export('RemoveTargetEntity', function(e, labels) unkeyed(entities, entityKeys(e), labels) end)
export('AddTargetModel', function(m, params) keyed(models, modelKeys(m), params) end)
export('RemoveTargetModel', function(m, labels) unkeyed(models, modelKeys(m), labels) end)
export('AddTargetBone', function(b, params) keyed(bones, b, params) end)
export('RemoveTargetBone', function(b, labels) unkeyed(bones, b, labels) end)

for i, name in ipairs({ 'Ped', 'Vehicle', 'Object', 'Player' }) do
    export('AddGlobal' .. name, function(params) add(types[i], params) end)
    export('RemoveGlobal' .. name, function(labels) drop(types[i], labels) end)
end

local function oxParams(options)
    if options.label or options.name then options = { options } end
    local out = {}
    for i, o in ipairs(options) do
        local copy = {}
        for k, v in pairs(o) do copy[k] = v end
        copy.ox = true
        out[i] = copy
    end
    return { options = out }
end

local function oxDrop(store, names)
    if not store then return end
    if names then return drop(store, names) end
    local res = GetInvokingResource()
    for key, o in pairs(store) do
        if o.owner == res then store[key] = nil end
    end
end

local function oxZone(zone, data)
    zoneId = zoneId + 1
    zone.name = data.name
    addZone('ox' .. zoneId, zone, oxParams(data.options or {}))
    return zoneId
end

local function netKeys(v)
    local keys = {}
    for i, id in ipairs(list(v)) do keys[i] = 'n' .. id end
    return keys
end

local function findZone(id)
    if type(id) == 'number' then return zones['ox' .. id] and 'ox' .. id end
    for key, z in pairs(zones) do
        if z.name == id or key == id then return key end
    end
end

exportOx('addBoxZone', function(data)
    local c, size = data.coords, data.size or vector3(2.0, 2.0, 2.0)
    return oxZone({ center = c, width = size.x, length = size.y, heading = data.rotation, minZ = c.z - size.z / 2, maxZ = c.z + size.z / 2 }, data)
end)
exportOx('addSphereZone', function(data) return oxZone({ center = data.coords, radius = data.radius or 2.0 }, data) end)
exportOx('addPolyZone', function(data)
    local z, half = data.points[1].z, (data.thickness or 4.0) / 2
    return oxZone({ points = data.points, minZ = z - half, maxZ = z + half }, data)
end)
exportOx('removeZone', function(id)
    local key = findZone(id)
    if key then zones[key] = nil end
end)
exportOx('zoneExists', function(id) return findZone(id) ~= nil end)

exportOx('addModel', function(m, options) keyed(models, modelKeys(m), oxParams(options)) end)
exportOx('removeModel', function(m, names)
    for _, k in ipairs(modelKeys(m)) do oxDrop(models[k], names) end
end)
exportOx('addEntity', function(ids, options) addEntities(netKeys(ids), oxParams(options)) end)
exportOx('removeEntity', function(ids, names)
    for _, k in ipairs(netKeys(ids)) do oxDrop(entities[k], names) end
end)
exportOx('addLocalEntity', function(e, options) addEntities(entityKeys(e), oxParams(options)) end)
exportOx('removeLocalEntity', function(e, names)
    for _, k in ipairs(entityKeys(e)) do oxDrop(entities[k], names) end
end)
for i, name in ipairs({ 'Ped', 'Vehicle', 'Object', 'Player' }) do
    exportOx('addGlobal' .. name, function(options) add(types[i], oxParams(options)) end)
    exportOx('removeGlobal' .. name, function(names) oxDrop(types[i], names) end)
end
exportOx('addGlobalOption', function(options) add(anything, oxParams(options)) end)
exportOx('removeGlobalOption', function(names) oxDrop(anything, names) end)

AddEventHandler('onClientResourceStop', function(res)
    local function clean(store)
        for label, o in pairs(store) do
            if o.owner == res then store[label] = nil end
        end
    end
    for name, z in pairs(zones) do
        if z.owner == res then zones[name] = nil end
    end
    for _, group in ipairs({ models, entities, bones }) do
        for _, store in pairs(group) do clean(store) end
    end
    for _, store in ipairs(types) do clean(store) end
    clean(anything)
end)

local function look()
    local from = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local x, z = math.rad(rot.x), math.rad(rot.z)
    local to = from + vector3(-math.sin(z) * math.cos(x), math.cos(z) * math.cos(x), math.sin(x)) * 30.0
    local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, -1, PlayerPedId(), 4)
    local _, hit, coords, _, entity = GetShapeTestResult(ray)
    return hit == 1, coords, entity
end

local function nearBone(entity, bones_, coords)
    if entity == 0 then return false end
    for _, bone in ipairs(list(bones_)) do
        local i = GetEntityBoneIndexByName(entity, bone)
        if i ~= -1 and #(coords - GetWorldPositionOfEntityBone(entity, i)) <= 1.2 then return true end
    end
    return false
end

local reported = {}

local function safe(o, fn, ...)
    local ok, result = pcall(fn, ...)
    if ok then return result end
    if not reported[o] then
        reported[o] = true
        print(('^1[cs-target]^7 %s: %s'):format(tostring(o.owner or o.label), tostring(result)))
    end
    return false
end

local function interactable(o, entity, distance)
    if not o.canInteract then return true end
    if o.ox then return safe(o, o.canInteract, entity, distance, aim, o.name) end
    return safe(o, o.canInteract, entity, distance, o)
end

local function permitted(o, entity, distance, data)
    if distance > o.distance then return false end
    local function rank(have, want)
        if not want then return true end
        if type(want) ~= 'table' then return have and (want == 'all' or have.name == want) end
        if not have then return false end
        local grade = want[have.name]
        if grade then return (have.grade and have.grade.level or 0) >= grade end
        for _, n in ipairs(want) do
            if n == have.name then return true end
        end
        return false
    end
    if not rank(data.job, o.job) or not rank(data.gang, o.gang) then return false end
    if o.citizenid and data.citizenid ~= o.citizenid and not (type(o.citizenid) == 'table' and o.citizenid[data.citizenid]) then return false end
    if o.item and not (QBCore and QBCore.Functions.HasItem(o.item)) then return false end
    if o.groups and not rank(data.job, o.groups) and not rank(data.gang, o.groups) then return false end
    if o.items and not (QBCore and QBCore.Functions.HasItem(o.items)) then return false end
    if o.bones and not nearBone(entity, o.bones, aim) then return false end
    if not interactable(o, entity, distance) then return false end
    return true
end

local function collect()
    local hit, coords, entity = look()
    local found = {}
    if not hit or not allowed then return found, 0 end
    local distance = #(GetEntityCoords(PlayerPedId()) - coords)
    aim, aimDistance = coords, distance
    local data
    local function take(store)
        for _, o in pairs(store or {}) do
            data = data or (QBCore and QBCore.Functions.GetPlayerData() or {})
            if permitted(o, entity, distance, data) then found[#found + 1] = o end
        end
    end
    local kind = entity ~= 0 and GetEntityType(entity) or 0
    if kind > 0 then
        local key, model = entityKey(entity), GetEntityModel(entity)
        if entityModels[key] and entityModels[key] ~= model then entities[key], entityModels[key] = nil, nil end
        take(entities[key])
        take(models[GetEntityModel(entity)])
        if kind == 1 and IsPedAPlayer(entity) then take(types[4]) else take(types[kind]) end
        if kind == 2 then
            for bone, store in pairs(bones) do
                local i = GetEntityBoneIndexByName(entity, bone)
                if i ~= -1 and #(coords - GetWorldPositionOfEntityBone(entity, i)) <= 1.2 then take(store) end
            end
        end
    else
        entity = 0
    end
    take(anything)
    for _, z in pairs(zones) do
        if InZone(z, coords) then take(z.options) end
    end
    table.sort(found, function(a, b)
        if (a.num or 100) ~= (b.num or 100) then return (a.num or 100) < (b.num or 100) end
        return a.label < b.label
    end)
    return found, entity
end

local function render()
    local rows = {}
    for i, o in ipairs(shown) do rows[i] = { label = o.label, icon = o.icon } end
    SendNUIMessage({ action = 'options', options = rows })
end

local function close()
    if focus then
        SetNuiFocus(false, false)
    end
    active, focus, shown = false, false, {}
    SendNUIMessage({ action = 'close' })
end

local BLOCKED = { 24, 25, 37, 140, 141, 142, 257, 263 }

local function open()
    if active or not allowed or IsPauseMenuActive() or IsNuiFocused() then return end
    active = true
    SendNUIMessage({ action = 'open', text = Locales[Config.Locale], theme = theme })

    CreateThread(function()
        local next, last, me = 0, '', PlayerId()
        while active do
            DisablePlayerFiring(me, true)
            for i = 1, #BLOCKED do DisableControlAction(0, BLOCKED[i], true) end
            if not focus then
                if GetGameTimer() >= next then
                    next = GetGameTimer() + 100
                    shown, target = collect()
                    local now = ''
                    for _, o in ipairs(shown) do now = now .. o.label .. '|' end
                    if now ~= last then
                        last = now
                        render()
                    end
                end
                if #shown > 0 and IsDisabledControlJustPressed(0, 25) then
                    focus = true
                    SetNuiFocus(true, true)
                    SetCursorLocation(0.5, 0.5)
                    SendNUIMessage({ action = 'focus' })
                end
            end
            Wait(0)
        end
    end)
end

RegisterCommand('+cstarget', open, false)
RegisterCommand('-cstarget', function()
    if active and not focus then close() end
end, false)
RegisterKeyMapping('+cstarget', Locales[Config.Locale].key, 'keyboard', Config.OpenKey)

RegisterNUICallback('close', function(_, cb)
    cb('ok')
    close()
end)

RegisterNUICallback('select', function(data, cb)
    cb('ok')
    local o, entity = type(data) == 'table' and shown[data.index], target
    close()
    if not o or not interactable(o, entity, aimDistance) then return end
    if o.ox then
        local info = {}
        for k, v in pairs(o) do
            if k ~= 'canInteract' and k ~= 'onSelect' then info[k] = v end
        end
        info.entity, info.coords, info.distance = entity, aim, aimDistance
        if o.onSelect then
            safe(o, o.onSelect, info)
        elseif o.export then
            safe(o, function() exports[o.owner][o.export](nil, info) end)
        elseif o.event then
            TriggerEvent(o.event, info)
        elseif o.serverEvent then
            info.entity = entity ~= 0 and NetworkGetEntityIsNetworked(entity) and NetworkGetNetworkIdFromEntity(entity) or 0
            TriggerServerEvent(o.serverEvent, info)
        elseif o.command then
            ExecuteCommand(o.command)
        end
        return
    end
    if o.action then return safe(o, o.action, entity) end
    if not o.event then return end
    local args = {}
    for k, v in pairs(o) do
        if k ~= 'canInteract' then args[k] = v end
    end
    args.entity = entity
    if o.type == 'server' then
        TriggerServerEvent(o.event, args)
    elseif o.type == 'command' then
        ExecuteCommand(o.event)
    elseif o.type == 'qbcommand' then
        TriggerServerEvent('QBCore:CallCommand', o.event, args)
    else
        TriggerEvent(o.event, args)
    end
end)

export('AllowTargeting', function(state)
    allowed = state
    if not state and active then close() end
end)
export('IsTargetActive', function() return active end)
exportOx('disableTargeting', function(state)
    allowed = not state
    if state and active then close() end
end)
exportOx('isActive', function() return active end)

exports('SetTheme', function(new)
    for k, v in pairs(new or {}) do theme[k] = v end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and focus then SetNuiFocus(false, false) end
end)
