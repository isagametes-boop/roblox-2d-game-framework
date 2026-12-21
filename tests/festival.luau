local Rules = require("../festival/Rules")
local r = Rules.new()
assert(not r:complete() and r:total() == 0)
for seed = 1, 50 do
    math.randomseed(seed)
    r:start(1)
    local dishes = {}
    for _ = 1,3 do
        assert(not dishes[r.recipe.dish])
        dishes[r.recipe.dish] = true
        assert(#r.options == 5)
        for i,item in r.recipe.items do
            local n = table.find(r.options,item)
            assert(r:input(n) == (i == 3 and "served" or "correct"))
            assert(r:input(n) == "locked")
        end
        assert(r:advance())
    end
    assert(r.done and r.score == 3)
end
r:start(1)
for _ = 1,3 do
    assert(r:input(table.find(r.options,r.recipe.extras[1])) == "wrong")
    for _,item in r.recipe.items do r:input(table.find(r.options,item)) end
    r:advance()
end
assert(r.score == 0 and r.best[1] == 3)
r:start(2)
for i = 1,6 do
    assert(r:input(i <= 4 and r.target or 0) == (i<=4 and "perfect" or "miss"))
    assert(r:input(r.target) == "locked")
    r:advance()
end
assert(r.hits == 4 and r.best[2] == 2 and not r:complete())
r:start(3)
assert(r:input(r.sequence[1]%5+1) == "wrong")
r:start(3)
for round = 1,3 do
    assert(#r.sequence == round+2 and not r:advance())
    for i,note in r.sequence do
        assert(r:input(note) == (i == #r.sequence and "melody" or "correct"))
    end
    r:advance()
end
assert(r.done and r:complete() and r:total() == 8)
r:start(2)
for _ = 1,6 do
    assert(r:input(r.target + 0.1) == "hit")
    r:advance()
end
assert(r:total() == 9 and r:complete() and not Rules.new():complete())
print("Festival passed: 50 menu seeds, mistakes, retries, timing, memory, best scores, finale and reset")
