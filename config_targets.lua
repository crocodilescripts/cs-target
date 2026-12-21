-- Add your own target options here. No other script has to be changed.
-- This file runs on the client. Remove the "--" in front of an example to use it.
-- Same functions as qb-target: AddTargetModel, AddBoxZone, AddCircleZone, AddGlobalVehicle, AddGlobalPed, AddGlobalPlayer...

local target = exports['cs-target']

-- Open another script when you aim at an ATM:
-- target:AddTargetModel({ 'prop_atm_01', 'prop_atm_02' }, {
--     distance = 1.5,
--     options = { { label = 'Use ATM', icon = 'fas fa-credit-card', type = 'command', event = 'atm' } }
-- })

-- Run another script's event on every vehicle, only for one job:
-- target:AddGlobalVehicle({
--     distance = 2.5,
--     options = { { label = 'Repair', icon = 'fas fa-wrench', job = 'mechanic', event = 'myscript:client:repair' } }
-- })

-- A place on the map:
-- target:AddCircleZone('my_shop', vector3(25.7, -1347.3, 29.5), 1.5, {}, {
--     distance = 2.0,
--     options = { { label = 'Open shop', icon = 'fas fa-basket-shopping', type = 'server', event = 'myscript:server:open' } }
-- })
