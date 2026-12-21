local scout = {name = "Wisp", health = 52, power = 7, interval = 1, speed = 112, reach = 90}
local guard = {name = "Sentry", health = 80, power = 8, interval = 1.2, speed = 75, reach = 210, armor = 2}
local boss = {name = "Cinder", health = 215, power = 12, interval = 1.2, speed = 95, reach = 155, armor = 2, boss = true}

return {
    hero = {name = "Nova", health = 105, power = 15, interval = 0.55, speed = 0, reach = 415},
    tiers = {
        {name = "Common", weight = 70, multiplier = 1},
        {name = "Rare", weight = 25, multiplier = 1.12},
        {name = "Epic", weight = 5, multiplier = 1.25},
    },
    stages = {
        {name = "Dusk Pass", waves = {{scout}, {scout, guard}}},
        {name = "Ember Peak", waves = {{guard, scout}, {boss}}},
    },
}
