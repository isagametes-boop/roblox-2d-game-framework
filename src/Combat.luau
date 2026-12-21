local Combat = {}

-- Returns actual HP removed. Armor cannot reduce a hit below one.
function Combat.damage(target, amount)
    assert(amount > 0)
    if target.hp <= 0 or target.shield > 0 then return 0 end
    local hit = math.min(target.hp, math.max(1, math.round(amount) - target.armor))
    target.hp -= hit
    target.flash = 0.1
    return hit
end

function Combat.attack(source, target)
    if source.hp <= 0 or target.hp <= 0 or source.team == target.team
        or source.cooldown > 0 or math.abs(source.x - target.x) > source.reach then
        return 0
    end
    source.cooldown = source.interval
    return Combat.damage(target, source.power)
end

return Combat
