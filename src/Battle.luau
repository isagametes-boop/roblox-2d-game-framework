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

function Battle.new(heroDef, tier, stages)
    local self = setmetatable({
        hero = Character.new(heroDef, "hero", 110, tier.multiplier),
        tier = tier.name, progress = Waves.new(stages), enemies = {},
        status = "playing", recharge = 0, guardCooldown = 0, elapsed = 0,
    }, Battle)
    spawnWave(self)
    return self
end

-- Active skill bypasses basic attack range and cooldown.
function Battle:burst()
    if self.status ~= "playing" or self.recharge > 0 then return false end
    self.recharge = 4
    for _, enemy in self.enemies do
        Combat.damage(enemy, self.hero.power * 2)
    end
    return true
end

function Battle:guard()
    if self.status ~= "playing" or self.guardCooldown > 0 then return false end
    self.hero.shield = 1.5
    self.guardCooldown = 5
    return true
end

local function tick(self, dt)
    local hero = self.hero
    Character.tick(hero, dt)
    self.recharge = math.max(0, self.recharge - dt)
    self.guardCooldown = math.max(0, self.guardCooldown - dt)
    local nearest
    for _, enemy in self.enemies do
        if enemy.hp > 0 and (not nearest or enemy.x < nearest.x) then
            nearest = enemy
        end
    end
    if nearest then Combat.attack(hero, nearest) end

    for i = #self.enemies, 1, -1 do
        local enemy = self.enemies[i]
        Enemy.step(enemy, hero, dt)
        if enemy.hp <= 0 then table.remove(self.enemies, i) end
    end
    if hero.hp <= 0 then
        self.status = "lost"
    elseif #self.enemies == 0 then
        if self.progress:advance() then
            spawnWave(self)
        else
            self.status = "won"
        end
    end
end

-- Fixed simulation rate with a bounded catch-up after stalls.
function Battle:step(dt)
    assert(dt >= 0)
    self.elapsed += math.min(dt, 0.25)
    while self.elapsed >= 1/60 and self.status == "playing" do
        self.elapsed -= 1/60
        tick(self, 1/60)
    end
end

return Battle
