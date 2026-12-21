local scout = {name = "Wisp", health = 52, power = 7, interval = 1, speed = 112, reach = 90}
local guard = {name = "Sentry", health = 80, power = 8, interval = 1.2, speed = 75, reach = 210, armor = 2}
local boss = {name = "Cinder", health = 215, power = 12, interval = 1.2, speed = 95, reach = 155, armor = 2, boss = true}

local frost = {name = "Frost", health = 90, power = 9, interval = 1, speed = 90, reach = 270}
local eclipse = {name = "Eclipse", health = 310, power = 14, interval = 1, speed = 92, reach = 170, armor = 2, boss = true}

local heroes = {
    {name = "Nova", health = 105, power = 15, interval = 0.55, speed = 0, reach = 415,
        tint = "62f5dc", skill = "Pulse", description = "Double damage to all foes", burstScale = 2},
    {name = "Flint", health = 145, power = 21, interval = 0.8, speed = 0, reach = 360,
        tint = "ffb875", skill = "Forge", description = "Strike all and heal 10 HP", burstScale = 1.25, heal = 10, armor = 2},
    {name = "Lyra", health = 84, power = 11, interval = 0.38, speed = 0, reach = 480,
        tint = "cbb1ff", skill = "Flare", description = "Rapid burst every 3 seconds", burstScale = 2.5, burstDelay = 3},
}

return {
    heroes = heroes,
    hero = heroes[1],
    tiers = {
        {name = "Common", weight = 70, multiplier = 1},
        {name = "Rare", weight = 25, multiplier = 1.12},
        {name = "Epic", weight = 5, multiplier = 1.25},
    },
    stages = {
        {name = "Dusk Pass", waves = {{scout}, {scout, guard}}},
        {name = "Ember Peak", waves = {{guard, scout}, {boss}}},
        {name = "Polar Rift", waves = {{frost, scout}, {guard, frost}, {eclipse}}},
    },
}
