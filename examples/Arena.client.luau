-- Single-player UI example. All coordinates are in a 960 x 540 design space.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local storage = game:GetService("ReplicatedStorage")
local root = storage:WaitForChild("Game2D")
local Battle = require(root:WaitForChild("Battle"))
local Rarity = require(root:WaitForChild("Rarity"))
local Sprite = require(root:WaitForChild("Sprite"))
local Menu = require(storage:WaitForChild("ArenaMenu"))
local config = require(storage:WaitForChild("ArenaConfig"))

local gui = Instance.new("ScreenGui")
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Name = "EmberPass"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local color = Color3.fromHex
local function box(parent, x, y, w, h, hex, class)
    local item = Instance.new(class or "Frame")
    item.BorderSizePixel = 0
    item.BackgroundColor3 = color(hex)
    item.Position = UDim2.fromOffset(x, y)
    item.Size = UDim2.fromOffset(w, h)
    item.Parent = parent
    return item
end

local function label(parent, x, y, w, h, text, size, hex)
    local item = box(parent, x, y, w, h, "ffffff", "TextLabel")
    item.BackgroundTransparency = 1
    item.Font = Enum.Font.GothamBold
    item.TextSize = size
    item.TextColor3 = color(hex)
    item.Text = text
    return item
end

local backdrop = box(gui, 0, 0, 0, 0, "0b0d22")
backdrop.Size = UDim2.fromScale(1, 1)
local arena = box(backdrop, 0, 0, 960, 540, "151739")
arena.AnchorPoint = Vector2.new(0.5, 0.5)
arena.Position = UDim2.fromScale(0.5, 0.5)
arena.ClipsDescendants = true
local scale = Instance.new("UIScale", arena)
local function resize()
    local size = backdrop.AbsoluteSize
    scale.Scale = math.max(0.01, math.min(size.X / 960, size.Y / 540))
end
backdrop:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()

-- Stepped silhouettes and an eclipsed sun.
local sky = box(arena, 0, 0, 960, 380, "ffffff")
local gradient = Instance.new("UIGradient", sky)
gradient.Rotation = 90
local palettes = {
    {"151739", "634482", "ff9170"},
    {"2b142f", "aa3945", "ffaa59"},
    {"091839", "215381", "67ffe2"},
}
local function setSky(index)
    local p = palettes[index] or palettes[1]
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, color(p[1])),
        ColorSequenceKeypoint.new(0.58, color(p[2])),
        ColorSequenceKeypoint.new(1, color(p[3])),
    })
end
local rng = Random.new(36)
for _ = 1, 64 do
    local n = rng:NextInteger(1, 3)
    box(sky, rng:NextInteger(0, 958), rng:NextInteger(90, 245), n, n, "ffdfbc")
end
for i = -9, 9 do
    local width = math.round(math.sqrt(100 - i*i)) * 7
    box(sky, 690-width, 185 + i*7, width*2, 7, "ffda91")
end
for layer, shade in {"79456c", "482f60", "28204b"} do
    for i = 0, 79 do
        local h = 20 + math.floor((3-layer)*17 + 55*math.abs(math.sin(i*0.12+layer)) + rng:NextNumber(0, 14))
        box(sky, i*12, 380-h, 12, h, shade)
    end
end
box(arena, 0, 380, 960, 6, "ef907d")
box(arena, 0, 386, 960, 15, "633955")
box(arena, 0, 401, 960, 139, "12132e")
local brand = label(arena, 26, 23, 186, 32, "EMBER  /  PASS", 22, "ffce8b")
local stage = label(arena, 244, 23, 472, 32, "", 22, "ffffff")
local wave = label(arena, 685, 23, 162, 32, "", 18, "ffce8b")
local health = label(arena, 20, 432, 300, 30, "", 19, "ffffff")
local rarity = label(arena, 20, 467, 300, 26, "", 16, "6debd4")
local action = box(arena, 344, 435, 272, 72, "ffbf77", "TextButton")
action.Font = Enum.Font.GothamBold
action.TextSize = 22
action.TextColor3 = color("141634")
Instance.new("UICorner", action).CornerRadius = UDim.new(0, 12)
local guard = action:Clone()
guard.Position = UDim2.fromOffset(638, 435)
guard.Parent = arena
local warning = label(arena, 250, 88, 460, 44, "", 21, "ffffff")
warning.BackgroundColor3 = color("812c4e")
warning.BackgroundTransparency = 0
warning.Visible = false
Instance.new("UICorner", warning).CornerRadius = UDim.new(0, 10)

-- Two alternating poses share the body. Feet move on the second frame.
local heroArt = {
    "...aa....", "..aaaaa..", ".aaaaaaa.", ".abbbwwa.", ".abbbwwa.",
    "..aaaaa..", "bbbaaaab.", ".bbaaa.ba", "...b.b...",
}
local foeArt = {
    "a.......a", "aa.....aa", ".aaaaaaa.", ".abababa.", "aawb.bwaa",
    "aaabbbaaa", ".aaaaaaa.", "..bbaab..", "..b...b..",
}
local designs = {
    Flint = {
        ".a.....a.", ".aaaaaaa.", ".awawawa.", ".abbbbwa.", ".aaaaaaa.",
        "aaabbbbaa", "aaabbbaaa", ".baawaab.", "..bb.bb..",
    },
    Lyra = {
        "....a....", "...aaa...", "..aaaaa..", ".aawawaa.", "aaaaaaaaa",
        "..bbbww..", "..aaaaa..", ".aabbbaa.", "..b...b..",
    },
    Eclipse = {
        "w...w...w", "aa.aaa.aa", ".aaaaaaa.", "aabbbbbaa", "abwwbwwba",
        "aabbbbbaa", ".aawwwaa.", "..aabaa..", ".ab...ba.",
    },
}
local function paint(parent, art, tint, unit)
    local palette = {a = tint, b = "251939", w = "fff7cc"}
    local pixels, feet = {}, {}
    for row, line in art do
        for col = 1, #line do
            local hex = palette[line:sub(col, col)]
            if hex then
                local pixel = box(parent, (col-1)*unit, (row-1)*unit, unit, unit, hex)
                pixels[pixel] = pixel.BackgroundColor3
                if row == 9 then feet[pixel] = pixel.Position end
            end
        end
    end
    return pixels, feet
end

local views = {}
local function makeView(actor)
    local hero = actor.team == "hero"
    local unit = actor.boss and 12 or 8
    local size = unit * 9
    local frame = box(arena, 0, 0, size, size, "ffffff")
    frame.BackgroundTransparency = 1
    local tint = if hero then actor.tint elseif actor.name == "Eclipse" then "79d9ff"
        elseif actor.name == "Frost" then "b3edff" elseif actor.boss then "ff754d"
        elseif actor.name == "Sentry" then "d3a3ff" else "ff98b0"
    local art = designs[actor.name] or (hero and heroArt or foeArt)
    local pixels, feet = paint(frame, art, tint, unit)
    local bar = box(frame, 0, -16, size, 6, "241c40")
    local fill = box(bar, 0, 0, size, 6, tint)
    local name = label(frame, -34, -44, size+68, 24, actor.name, 15, "ffffff")
    views[actor] = {frame = frame, feet = feet, pixels = pixels, fill = fill, name = name, size = size,
        animation = Sprite.new({frames = {0, 1}, fps = 4})}
    return views[actor]
end

local menu = Menu.new(arena, box, label, function(parent, hero)
    paint(parent, designs[hero.name] or heroArt, hero.tint, 6)
end)

local barrier = box(arena, 62, 294, 100, 90, "62f5dc")
barrier.BackgroundTransparency = 0.76
Instance.new("UICorner", barrier).CornerRadius = UDim.new(0.5, 0)
local rim = Instance.new("UIStroke", barrier)
rim.Color = color("62f5dc")
rim.Thickness = 3
barrier.Visible = false

local meteor = box(arena, 0, 0, 28, 28, "ffb565")
meteor.Rotation = 45
meteor.Visible = false
box(meteor, 6, 6, 16, 16, "fff4bc")
for i = 1, 5 do
    local spark = box(meteor, 5 + i%2 * 9, -15*i, 14-i*2, 14-i*2, "ff9162")
    spark.BackgroundTransparency = i/8
end
local pause = action:Clone()
pause.Size = UDim2.fromOffset(82, 36)
pause.Position = UDim2.fromOffset(856, 21)
pause.TextSize = 15
pause.Text = "PAUSE"
pause.BackgroundColor3 = color("c6c5ed")
pause.Parent = arena

local effects = {}
local function onHit(source, target, amount)
    local tint = source.team == "hero" and "fff1a8" or "ff9b92"
    local x1, x2 = source.x, target.x
    local ray = box(arena, math.min(x1, x2), 338, math.abs(x1-x2), 4, tint)
    local number = label(arena, x2 - 42, 225, 84, 32, "-"..amount, 24, tint)
    number.TextStrokeTransparency = 0.35
    table.insert(effects, {ray = ray, number = number, x = x2, age = 0})
end

local function updateEffects(dt)
    for i = #effects, 1, -1 do
        local e = effects[i]
        e.age += dt
        e.ray.BackgroundTransparency = math.min(1, e.age * 8)
        e.number.Position = UDim2.fromOffset(e.x - 42, 225 - e.age * 82)
        e.number.TextTransparency = math.min(1, e.age * 1.7)
        e.number.TextStrokeTransparency = math.min(1, 0.35 + e.age)
        if e.age >= 0.6 then
            e.ray:Destroy()
            e.number:Destroy()
            table.remove(effects, i)
        end
    end
end

local battle, heroDef, tier, best
local function clear()
    barrier.Visible = false
    meteor.Visible = false
    for _, view in views do view.frame:Destroy() end
    table.clear(views)
    updateEffects(1)
    warning.Visible = false
end

local function restart(sameTier)
    clear()
    if not sameTier then tier = Rarity.roll(config.tiers, math.random()) end
    battle = Battle.new(heroDef, tier, config.stages, {intermissions = true, onHit = onHit})
    setSky(1)
    menu.root.Visible = false
end

local function selectHero()
    clear()
    battle = nil
    setSky(1)
    menu:selectHero(config.heroes, function(hero)
        heroDef = hero
        restart(false)
    end)
end

local function summary(paused)
    if battle.status == "won" then
        best = math.min(best or math.huge, battle.stats.seconds)
    end
    menu:summary(battle, paused, restart, selectHero, function() menu.root.Visible = false end, best)
end

pause.Activated:Connect(function()
    if battle and not menu.root.Visible then summary(true) end
end)
guard.Activated:Connect(function()
    if battle and not menu.root.Visible then battle:guard() end
end)
action.Activated:Connect(function()
    if battle and not menu.root.Visible then battle:burst() end
end)
selectHero()

local function draw(actor, dt)
    local v = views[actor] or makeView(actor)
    local pose = v.animation:step(dt)
    if pose ~= v.pose then
        for foot, origin in v.feet do
            local stride = origin.X.Offset < v.size/2 and -4 or 4
            foot.Position = origin + UDim2.fromOffset(stride * pose, 0)
        end
        v.pose = pose
    end
    local lunge = actor.cooldown > actor.interval - 0.1 and 12 or 0
    if actor.team == "enemy" then lunge = -lunge end
    v.frame.Position = UDim2.fromOffset(actor.x - v.size/2 + lunge, 380 - v.size - pose*5)
    v.fill.Size = UDim2.fromScale(actor.hp / actor.maxHp, 1)
    if actor.enraged then v.name.Text = "ENRAGED" end
    local flashing = actor.flash > 0
    if flashing ~= v.flashing then
        for pixel, base in v.pixels do
            pixel.BackgroundColor3 = flashing and Color3.new(1, 1, 1) or base
        end
        v.flashing = flashing
    end
end

RunService.PreRender:Connect(function(dt)
    local active = battle ~= nil and not menu.root.Visible
    for _, item in {brand, stage, wave, action, guard, pause, health, rarity} do item.Visible = active end
    if not active then
        warning.Visible = false
        barrier.Visible = false
        meteor.Visible = false
        return
    end
    battle:step(dt)
    updateEffects(dt)
    if battle.status == "camp" then
        clear()
        menu:camp(battle, function(reward)
            if battle:choose(reward) then
                clear()
                setSky(battle.progress.stage)
                menu.root.Visible = false
            end
        end)
        return
    elseif battle.status ~= "playing" then
        clear()
        summary(false)
        return
    end
    for actor, view in views do
        if actor.hp <= 0 then
            view.frame:Destroy()
            views[actor] = nil
        end
    end
    if battle.hero.hp > 0 then draw(battle.hero, dt) end
    warning.Visible = false
    barrier.Visible = battle.hero.shield > 0
    meteor.Visible = false
    for _, actor in battle.enemies do
        if actor.hp > 0 then draw(actor, dt) end
        if actor.hp > 0 and actor.windup > 0 and battle.status == "playing" then
            warning.Visible = true
            meteor.Visible = true
            local remaining = actor.windup / 1.2
            meteor.Position = UDim2.fromOffset(battle.hero.x - 14 + 315*remaining, 328 - 315*remaining)
            local protected = battle.hero.shield > actor.windup
            warning.BackgroundColor3 = color(protected and "16655f" or "812c4e")
            warning.Text = string.format("METEOR   %.1f s   /   %s", actor.windup,
                protected and "SHIELDED" or "GUARD NOW")
        end
    end
    guard.BackgroundColor3 = color("62f5dc")
    if battle.hero.shield > 0 then
        guard.Text = string.format("SHIELDED   %.1f s", battle.hero.shield)
    elseif battle.guardCooldown > 0 then
        guard.Text = string.format("GUARD   %.1f s", battle.guardCooldown)
        guard.BackgroundColor3 = color("a19bc6")
    else
        guard.Text = "GUARD"
    end
    local progress = battle.progress
    local current = config.stages[progress.stage]
    stage.Text = string.format("%02d   /   %s", progress.stage, current.name)
    wave.Text = string.format("WAVE   %d / %d", progress.wave, #current.waves)
    health.Text = string.format("%s   %d / %d HP", battle.hero.name, battle.hero.hp, battle.hero.maxHp)
    rarity.Text = string.format("%s   /   %d ATK   /   %d ARM", string.upper(battle.tier), battle.hero.power, battle.hero.armor)
    action.BackgroundColor3 = color("ffbf77")
    if battle.recharge > 0 then
        action.Text = string.format("%s   %.1f s", string.upper(battle.skill), battle.recharge)
        action.BackgroundColor3 = color("a19bc6")
    else
        action.Text = string.upper(battle.skill)
    end
end)
