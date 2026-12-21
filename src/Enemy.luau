local Character = if script then require(script.Parent.Character) else require("./Character")
local Combat = if script then require(script.Parent.Combat) else require("./Combat")
local Enemy = {}

function Enemy.new(def, x)
    return Character.new(def, "enemy", x)
end

function Enemy.step(actor, hero, dt)
    Character.tick(actor, dt)
    if actor.hp <= 0 or hero.hp <= 0 then return 0 end
    if actor.boss and not actor.enraged and actor.hp <= actor.maxHp / 2 then
        actor.enraged = true
        actor.interval *= 0.6
        actor.cooldown = math.min(actor.cooldown, actor.interval)
    end
    local gap = hero.x - actor.x
    local travel = math.clamp(math.abs(gap) - actor.reach, 0, actor.speed * dt)
    actor.x += math.sign(gap) * travel
    -- The opening meteor ignores range. Charging replaces normal attacks.
    if actor.boss then
        if actor.windup > 0 then
            actor.windup = math.max(0, actor.windup - dt)
            if actor.windup > 0 then return 0 end
            actor.specialDelay = 5
            actor.cooldown = actor.interval
            return Combat.damage(hero, actor.power * 2)
        end
        actor.specialDelay -= dt
        if actor.specialDelay <= 0 then
            actor.windup = 1.2
            return 0
        end
    end
    return Combat.attack(actor, hero)
end

return Enemy
