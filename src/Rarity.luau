--!strict
local Rarity = {}
export type Tier = { name: string, weight: number, multiplier: number }

-- sample is in [0, 1). Pass a seeded RNG result for repeatable rolls.
function Rarity.roll(tiers: {Tier}, sample: number): Tier
    assert(sample >= 0 and sample < 1, "Invalid sample")
    local total = 0
    for _, tier in tiers do
        assert(tier.weight > 0 and tier.multiplier > 0, "Invalid tier")
        total += tier.weight
    end
    assert(total > 0 and total < math.huge, "Invalid weight total")
    local pick = sample * total
    for _, tier in tiers do
        if pick < tier.weight then
            return tier
        end
        pick -= tier.weight
    end
    return tiers[#tiers]
end

return Rarity
