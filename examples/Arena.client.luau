-- Single-player UI example. All coordinates are in a 960 x 540 design space.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local storage = game:GetService("ReplicatedStorage")
local root = storage:WaitForChild("Game2D")
local Battle = require(root:WaitForChild("Battle"))
local Rarity = require(root:WaitForChild("Rarity"))
local Sprite = require(root:WaitForChild("Sprite"))
local config = require(storage:WaitForChild("ArenaConfig"))

local gui = Instance.new("ScreenGui")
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
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, color("151739")),
    ColorSequenceKeypoint.new(0.58, color("634482")),
    ColorSequenceKeypoint.new(1, color("ff9170")),
})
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
label(arena, 26, 23, 186, 32, "EMBER  /  PASS", 22, "ffce8b")
local stage = label(arena, 244, 23, 472, 32, "", 22, "ffffff")
local wave = label(arena, 730, 23, 210, 32, "", 18, "ffce8b")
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
local views = {}
local function makeView(actor)
    local hero = actor.team == "hero"
    local unit = actor.boss and 12 or 8
    local size = unit * 9
    local frame = box(arena, 0, 0, size, size, "ffffff")
    frame.BackgroundTransparency = 1
    local tint = if hero then "62f5dc" elseif actor.boss then "ff754d"
        elseif actor.name == "Sentry" then "d3a3ff" else "ff98b0"
    local palette = {a = tint, b = "251939", w = "fff7cc"}
    local pixels, feet = {}, {}
    for row, line in (hero and heroArt or foeArt) do
        for col = 1, #line do
            local hex = palette[line:sub(col, col)]
            if hex then
                local pixel = box(frame, (col-1)*unit, (row-1)*unit, unit, unit, hex)
                pixels[pixel] = pixel.BackgroundColor3
                if row == 9 then feet[pixel] = pixel.Position end
            end
        end
    end
    local bar = box(frame, 0, -16, size, 6, "241c40")
    local fill = box(bar, 0, 0, size, 6, tint)
    local name = label(frame, -34, -44, size+68, 24, actor.name, 15, "ffffff")
    views[actor] = {frame = frame, feet = feet, pixels = pixels, fill = fill, name = name, size = size,
        animation = Sprite.new({frames = {0, 1}, fps = 4})}
    return views[actor]
end

local battle
local function restart()
    for _, view in views do view.frame:Destroy() end
    table.clear(views)
    battle = Battle.new(config.hero, Rarity.roll(config.tiers, math.random()), config.stages)
end
restart()
guard.Activated:Connect(function()
    battle:guard()
end)
action.Activated:Connect(function()
    if battle.status == "playing" then battle:burst() else restart() end
end)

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
    battle:step(dt)
    for actor, view in views do
        if actor.hp <= 0 then
            view.frame:Destroy()
            views[actor] = nil
        end
    end
    if battle.hero.hp > 0 then draw(battle.hero, dt) end
    warning.Visible = false
    for _, actor in battle.enemies do
        if actor.hp > 0 then draw(actor, dt) end
        if actor.hp > 0 and actor.windup > 0 and battle.status == "playing" then
            warning.Visible = true
            local protected = battle.hero.shield > actor.windup
            warning.BackgroundColor3 = color(protected and "16655f" or "812c4e")
            warning.Text = string.format("METEOR   %.1f s   /   %s", actor.windup,
                protected and "SHIELDED" or "GUARD NOW")
        end
    end
    guard.Visible = battle.status == "playing"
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
    rarity.Text = string.upper(battle.tier)
    action.BackgroundColor3 = color("ffbf77")
    if battle.status ~= "playing" then
        stage.Text = battle.status == "won" and "VICTORY" or "DEFEAT"
        action.Text = "PLAY AGAIN"
    elseif battle.recharge > 0 then
        action.Text = string.format("BURST   %.1f s", battle.recharge)
        action.BackgroundColor3 = color("a19bc6")
    else
        action.Text = "BURST"
    end
end)
