local Waves = {}
Waves.__index = Waves

function Waves.new(stages)
    assert(#stages > 0, "Expected stages")
    for _, stage in stages do
        assert(#stage.waves > 0, "Expected waves")
        for _, wave in stage.waves do
            assert(#wave > 0, "Empty wave")
        end
    end
    return setmetatable({stages = stages, stage = 1, wave = 1, done = false}, Waves)
end

function Waves:current()
    if self.done then return nil end
    return self.stages[self.stage].waves[self.wave]
end

function Waves:advance()
    if self.done then return nil end
    if self.wave < #self.stages[self.stage].waves then
        self.wave += 1
    elseif self.stage < #self.stages then
        self.stage += 1
        self.wave = 1
    else
        self.done = true
    end
    return self:current()
end

return Waves
