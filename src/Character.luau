--!strict
local Character = {}
export type Definition = {
    name: string, health: number, power: number, interval: number,
    reach: number, speed: number, armor: number?, boss: boolean?, tint: string?
}

function Character.new(def: Definition, team: string, x: number, multiplier: number?)
    local scale = multiplier or 1
    assert(def.health > 0 and def.power > 0 and def.interval > 0 and scale > 0)
    assert(def.reach >= 0 and def.speed >= 0 and (def.armor or 0) >= 0)
    local hp = math.max(1, math.round(def.health * scale))
    return {
        name = def.name, team = team, x = x, hp = hp, maxHp = hp, tint = def.tint or "62f5dc",
        power = math.max(1, math.round(def.power * scale)), armor = def.armor or 0,
        interval = def.interval, reach = def.reach, speed = def.speed,
        boss = def.boss == true, enraged = false, cooldown = 0, flash = 0,
        shield = 0, windup = 0, specialDelay = 2,
    }
end

export type Actor = typeof(Character.new({} :: Definition, "", 0, 1))

function Character.tick(actor: Actor, dt: number)
    assert(dt >= 0)
    actor.cooldown = math.max(0, actor.cooldown - dt)
    actor.flash = math.max(0, actor.flash - dt)
    actor.shield = math.max(0, actor.shield - dt)
end

return Character
