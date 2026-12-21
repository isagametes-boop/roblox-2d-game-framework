local Character = require("../src/Character")
local Combat = require("../src/Combat")
local Enemy = require("../src/Enemy")
local Sprite = require("../src/Sprite")
local Waves = require("../src/Waves")
local Rarity = require("../src/Rarity")
local Battle = require("../src/Battle")
local config = require("../examples/Config")

local count = 0
local function test(name, fn)
    fn()
    count += 1
    print("PASS", name)
end

test("weighted boundaries and invalid samples", function()
    for sample, index in {[0] = 1, [0.699] = 1, [0.7] = 2, [0.95] = 3} do
        assert(Rarity.roll(config.tiers, sample) == config.tiers[index])
    end
    assert(not pcall(Rarity.roll, {}, 0))
    assert(not pcall(Rarity.roll, config.tiers, 1))
end)

test("actor isolation and scaling", function()
    local a = Character.new(config.hero, "a", 0, 2)
    local b = Character.new(config.hero, "a", 0)
    assert(a.hp == b.hp * 2 and a.power == b.power * 2)
    Combat.damage(a, 10)
    assert(b.hp == config.hero.health)
    assert(Combat.attack(a, b) == 0)
end)

test("range, armor, cooldown, lethal damage and death", function()
    local a = Character.new(config.hero, "a", 0)
    local b = Enemy.new(config.stages[2].waves[1][1], 500)
    assert(Combat.attack(a, b) == 0)
    b.x = a.reach
    assert(Combat.attack(a, b) == a.power - b.armor)
    assert(Combat.attack(a, b) == 0)
    Character.tick(a, a.interval)
    assert(Combat.attack(a, b) > 0)
    assert(Combat.damage(b, 1) == 1)
    local hp = b.hp
    assert(Combat.damage(b, 1000) == hp and Combat.attack(b, a) == 0)
end)

test("boss approaches and enrages once", function()
    local b = Enemy.new(config.stages[2].waves[2][1], 800)
    local hero = Character.new(config.hero, "hero", 0)
    local interval = b.interval
    b.hp = 1
    Enemy.step(b, hero, 1)
    Enemy.step(b, hero, 1)
    assert(b.x == 800 - 2*b.speed and b.interval == interval * 0.6)
end)

test("sprite timing, looping and atlas coordinates", function()
    local s = Sprite.new({frames = {3, 5}, fps = 4})
    assert(s:step(0) == 3 and s:step(0.25) == 5 and s:step(0.75) == 3)
    local x, y = Sprite.offset(5, 4, 16, 32)
    assert(x == 16 and y == 32)
    local once = Sprite.new({frames = {1, 2}, fps = 2, loop = false})
    assert(once:step(3) == 2 and once.finished)
    assert(not pcall(Sprite.new, {frames = {}, fps = 1}))
end)

test("stage rollover and terminal state", function()
    local w = Waves.new(config.stages)
    assert(w:advance() == config.stages[1].waves[2])
    assert(w:advance() == config.stages[2].waves[1])
    w:advance()
    assert(w:advance() == config.stages[3].waves[1])
    w:advance()
    w:advance()
    assert(w:advance() == nil and w.done and w:advance() == nil)
    assert(not pcall(Waves.new, {{waves = {}}}))
end)

local function simulate(tier, active, fps, hero)
    local b = Battle.new(hero or config.hero, tier, config.stages, {intermissions = true})
    for _ = 1, 90 * fps do
        if b.status == "camp" then b:choose(b.progress.stage == 2 and "power" or "heal") end
        if active then
            b:burst()
            for _, enemy in b.enemies do
                if enemy.windup > 0 then b:guard() end
            end
        end
        b:step(1/fps)
        if b.status == "lost" or b.status == "won" then break end
    end
    print(tier.name, active, fps, b.status, b.hero.hp)
    return b
end

test("burst cooldown, all tiers and frame rates", function()
    local b = Battle.new(config.hero, config.tiers[1], config.stages)
    assert(b:burst() and not b:burst())
    for _, tier in config.tiers do
        local slow = simulate(tier, true, 30)
        local fast = simulate(tier, true, 120)
        assert(slow.status == "won" and slow.hero.hp == fast.hero.hp and fast.status == "won")
        assert(not slow:burst())
    end
end)

test("defeat persists without input", function()
    local b = simulate(config.tiers[1], false, 60)
    b:step(1)
    assert(b.status == "lost" and not b:burst())
end)
test("meteor warning, impact, and guard", function()
    local function run(block)
        local b = Battle.new(config.hero, config.tiers[1], {{waves = {config.stages[2].waves[2]}}})
        for _ = 1, 125 do b:step(1/60) end
        assert(b.enemies[1].windup > 0 and b.hero.hp == b.hero.maxHp)
        if block then assert(b:guard() and not b:guard()) end
        for _ = 1, 75 do b:step(1/60) end
        assert(b.enemies[1].windup == 0)
        return b.hero.maxHp - b.hero.hp
    end
    assert(run(false) == 24 and run(true) == 0)
end)

test("guard expires and recharges independently", function()
    local b = Battle.new(config.hero, config.tiers[1], config.stages)
    assert(b:guard() and b:burst())
    for _ = 1, 100 do b:step(1/60) end
    assert(Combat.damage(b.hero, 5) == 5 and not b:guard())
    for _ = 1, 210 do b:step(1/60) end
    assert(b:guard())
    b.status = "lost"
    b.guardCooldown = 0
    assert(not b:guard())
end)

test("all heroes can complete the campaign", function()
    for _, hero in config.heroes do
        local b = simulate(config.tiers[1], true, 60, hero)
        assert(b.status == "won", hero.name)
        assert(b.stats.kills == 11 and b.stats.damage > 0 and b.stats.guards > 0)
    end
end)

test("camp blocks time and permits only one upgrade", function()
    for _, reward in {"power", "heal", "armor"} do
        local b = Battle.new(config.hero, config.tiers[1], config.stages, {intermissions = true})
        for _ = 1, 1800 do
            b:burst()
            b:step(1/60)
            if b.status == "camp" then break end
        end
        local seconds = b.stats.seconds
        assert(b.status == "camp" and not b:burst() and not b:guard())
        b:step(1)
        assert(b.stats.seconds == seconds and not b:choose("invalid"))
        assert(b:choose(reward) and not b:choose(reward))
        assert(b.hero.power == (reward == "power" and 18 or 15))
        assert(b.hero.maxHp == (reward == "heal" and 125 or 105))
        assert(b.hero.armor == (reward == "armor" and 3 or 0))
        assert(b.status == "playing" and #b.enemies == 2)
    end
end)

test("healing, hit callbacks, and actual damage totals", function()
    local sum = 0
    local b = Battle.new(config.heroes[2], config.tiers[1], config.stages, {
        onHit = function(source, target, damage)
            assert(source.team ~= target.team)
            sum += damage
        end,
    })
    b.hero.hp -= 3
    assert(b:burst() and b.hero.hp == b.hero.maxHp)
    for _ = 1, 600 do b:step(1/60) end
    assert(sum > 0 and sum == b.stats.damage + b.stats.taken)
    assert(b.stats.kills >= 1 and b.stats.bursts == 1)
end)

print(count, "tests passed")
