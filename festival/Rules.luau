-- One passport per play session. Each booth awards up to three stars.
local Rules = {}
Rules.__index = Rules

Rules.booths = {
    {title = "ครัวไทย", action = "เปิดร้าน", tint = "ffbc63", desc = "จัดของตามออร์เดอร์"},
    {title = "มวยไทย", action = "ขึ้นเวที", tint = "ff837b", desc = "ตีเป้าให้ตรงจังหวะ"},
    {title = "ระนาดเอก", action = "ขึ้นแสดง", tint = "59dfc5", desc = "จำเสียงแล้วตีตาม"},
}
Rules.orders = {
    {dish = "ต้มยำกุ้ง", items = {"กุ้ง", "ตะไคร้", "ข่า"}, extras = {"มะม่วง", "ข้าวเหนียว"}},
    {dish = "ส้มตำไทย", items = {"มะละกอ", "ถั่วฝักยาว", "มะนาว"}, extras = {"กะทิ", "ข่า"}},
    {dish = "ข้าวเหนียวมะม่วง", items = {"มะม่วง", "กะทิ", "ข้าวเหนียว"}, extras = {"กุ้ง", "ตะไคร้"}},
}

local function shuffle(list, random)
    for i = #list, 2, -1 do
        local j = random(i)
        list[i], list[j] = list[j], list[i]
    end
    return list
end

function Rules.new(random)
    return setmetatable({best = {0, 0, 0}, random = random or math.random}, Rules)
end

function Rules:total()
    return self.best[1] + self.best[2] + self.best[3]
end

function Rules:complete()
    return math.min(self.best[1], self.best[2], self.best[3]) > 0
end

function Rules:start(index)
    assert(Rules.booths[index])
    self.index, self.score, self.round, self.done, self.resolved = index, 0, 1, false, false
    self.combo, self.hits, self.sequence = 0, 0, {}
    self.order = shuffle({1, 2, 3}, self.random)
    self:prepare()
end

function Rules:prepare()
    self.cursor, self.selected, self.mistakes = 1, {}, 0
    if self.index == 1 then
        self.recipe = Rules.orders[self.order[self.round]]
        self.options = table.clone(self.recipe.items)
        for _, extra in self.recipe.extras do table.insert(self.options, extra) end
        shuffle(self.options, self.random)
    elseif self.index == 2 then
        self.target = 0.25 + self.random(50)/100
        self.speed = 0.5 + 0.055 * self.round
    else
        for _ = 1, self.round == 1 and 3 or 1 do
            table.insert(self.sequence, self.random(5))
        end
    end
end

-- Return a feedback code. The UI controls when to advance to the next round.
function Rules:input(value)
    if self.done or self.resolved then return "locked" end
    if self.index == 1 then
        local name = self.options[value]
        if not name or self.selected[name] then return "locked" end
        self.selected[name] = true
        if not table.find(self.recipe.items, name) then
            self.mistakes += 1
            return "wrong"
        end
        self.cursor += 1
        if self.cursor <= 3 then return "correct" end
        self.resolved = true
        if self.mistakes == 0 then self.score += 1 end
        return "served"
    elseif self.index == 2 then
        self.resolved = true
        local distance = math.abs(self.target - value)
        if distance > 0.115 then
            self.combo = 0
            return "miss"
        end
        self.hits += 1
        self.combo += 1
        self.score = math.floor(self.hits/2)
        return distance <= 0.045 and "perfect" or "hit"
    else
        if self.sequence[self.cursor] ~= value then
            self.resolved = true
            return "wrong"
        end
        self.cursor += 1
        if self.cursor <= #self.sequence then return "correct" end
        self.score += 1
        self.resolved = true
        return "melody"
    end
end

function Rules:advance()
    if not self.resolved then return false end
    self.resolved = false
    if self.round == (self.index == 2 and 6 or 3) then
        self.done = true
        self.best[self.index] = math.max(self.score, self.best[self.index])
    else
        self.round += 1
        self:prepare()
    end
    return true
end

return Rules
