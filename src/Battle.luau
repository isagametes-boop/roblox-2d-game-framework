local Character = if script then require(script.Parent.Character) else require("./Character")
local Combat = if script then require(script.Parent.Combat) else require("./Combat")
local Enemy = if script then require(script.Parent.Enemy) else require("./Enemy")
local Waves = if script then require(script.Parent.Waves) else require("./Waves")

local Battle = {}
Battle.__index = Battle

local function spawnWave(self)
    for i, def in self.progress:current() do
        self.enemies[i] = Enemy.new(def, 710 + (i - 1) * 120)
    end
end

function Battle.new(heroDef, tier, stages, options)
    options = options or {}
    local self = setmetatable({
        hero = Character.new(heroDef, "hero", 110, tier.multiplier),
        tier = tier.name, progress = Waves.new(stages), enemies = {},
        status = "playing", recharge = 0, guardCooldown = 0, elapsed = 0,
        intermissions = options.intermissions == true,
        skill = heroDef.skill or "Burst", burstDelay = heroDef.burstDelay or 4,
        burstScale = heroDef.burstScale or 2, heal = heroDef.heal or 0,
        stats = {seconds = 0, kills = 0, damage = 0, taken = 0, bursts = 0, guards = 0},
        onHit = options.onHit,
    }, Battle)
    spawnWave(self)
    return self
end

local function recordHit(self, source, target, damage)
    if damage <= 0 then return end
    if target == self.hero then
        self.stats.taken += damage
    else
        self.stats.damage += damage
    end
    if self.onHit then self.onHit(source, target, damage) end
end

-- Active skill bypasses basic attack range and cooldown.
function Battle:burst()
    if self.status ~= "playing" or self.recharge > 0 then return false end
    self.recharge = self.burstDelay
    self.stats.bursts += 1
    self.hero.hp = math.min(self.hero.maxHp, self.hero.hp + self.heal)
    for _, enemy in self.enemies do
        recordHit(self, self.hero, enemy, Combat.damage(enemy, self.hero.power * self.burstScale))
    end
    return true
end

function Battle:guard()
    if self.status ~= "playing" or self.guardCooldown > 0 then return false end
    self.hero.shield = 1.5
    self.guardCooldown = 5
    self.stats.guards += 1
    return true
end

-- Optional camp between stages. A reward can be selected exactly once.
function Battle:choose(reward)
    if self.status ~= "camp" then return false end
    local hero = self.hero
    if reward == "power" then
        hero.power += math.ceil(hero.power * 0.2)
    elseif reward == "armor" then
        hero.armor += 3
    elseif reward == "heal" then
        hero.maxHp += 20
        hero.hp = math.min(hero.maxHp, hero.hp + 65)
    else
        return false
    end
    self.recharge, self.guardCooldown, hero.cooldown, hero.shield = 0, 0, 0, 0
    self.status = "playing"
    spawnWave(self)
    return true
end

local function tick(self, dt)
    self.stats.seconds += dt
    local hero = self.hero
    Character.tick(hero, dt)
    self.recharge = if self.recharge <= dt + 1e-9 then 0 else self.recharge - dt
    self.guardCooldown = if self.guardCooldown <= dt + 1e-9 then 0 else self.guardCooldown - dt
    local nearest
    for _, enemy in self.enemies do
        if enemy.hp > 0 and (not nearest or enemy.x < nearest.x) then
            nearest = enemy
        end
    end
    if nearest then recordHit(self, hero, nearest, Combat.attack(hero, nearest)) end

    for i = #self.enemies, 1, -1 do
        local enemy = self.enemies[i]
        recordHit(self, enemy, hero, Enemy.step(enemy, hero, dt))
        if enemy.hp <= 0 then
            self.stats.kills += 1
            table.remove(self.enemies, i)
        end
    end
    if hero.hp <= 0 then
        self.status = "lost"
    elseif #self.enemies == 0 then
        local previous = self.progress.stage
        if not self.progress:advance() then
            self.status = "won"
        elseif self.intermissions and self.progress.stage ~= previous then
            self.status = "camp"
            self.elapsed = 0
        else
            spawnWave(self)
        end
    end
end

-- Fixed simulation rate with a bounded catch-up after stalls.
function Battle:step(dt)
    assert(dt >= 0)
    if self.status ~= "playing" then return end
    self.elapsed += math.min(dt, 0.25)
    while self.elapsed >= 1/60 and self.status == "playing" do
        self.elapsed -= 1/60
        tick(self, 1/60)
    end
end

return Battle
