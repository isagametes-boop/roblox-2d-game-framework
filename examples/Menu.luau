-- Single overlay for character selection, camp, pause, and results.
local Menu = {}
Menu.__index = Menu

function Menu.new(arena, box, label, portrait)
    local self = setmetatable({box = box, label = label, portrait = portrait}, Menu)
    self.root = box(arena, 0, 0, 960, 540, "070b24")
    self.root.ZIndex = 8
    self.root.BackgroundTransparency = 0.22
    self.root.Active = true
    return self
end

function Menu:open(kicker, title, subtitle)
    self.root:ClearAllChildren()
    self.root.Visible = true
    self.label(self.root, 50, 40, 860, 25, kicker, 16, "ffce8b")
    self.label(self.root, 50, 72, 860, 62, title, 47, "fff7ec")
    self.label(self.root, 50, 144, 860, 35, subtitle, 18, "d6d8ff")
end

function Menu:card(index, tint, title, primary, secondary, foot, callback)
    local card = self.box(self.root, 52 + (index-1)*290, 211, 276, 236, "1b2041", "TextButton")
    card.Name = title
    card.Text = ""
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 15)
    local outline = Instance.new("UIStroke", card)
    outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    outline.Color = Color3.fromHex(tint)
    outline.Transparency = 0.55
    outline.Thickness = 2
    self.label(card, 10, 22, 256, 42, title, 30, tint)
    self.label(card, 10, 77, 256, 24, primary, 17, "ffffff")
    self.label(card, 5, 109, 266, 32, secondary, 15, "c7cae9")
    local button = self.label(card, 18, 170, 240, 48, foot, 17, "101433")
    button.BackgroundColor3 = Color3.fromHex(tint)
    button.BackgroundTransparency = 0
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)
    card.Activated:Connect(callback)
    return card
end

function Menu:selectHero(heroes, callback)
    self:open("E M B E R    /    P A S S", "Choose your hero", "Three stages   /   Two bosses   /   One life")
    for i, hero in heroes do
        local stats = string.format("%d HP    •    %d ATK", hero.health, hero.power)
        local card = self:card(i, hero.tint, hero.name, stats, hero.description, "PLAY  /  "..string.upper(hero.skill),
            function() callback(hero) end)
        local portrait = self.box(card, 16, 15, 54, 54, hero.tint)
        portrait.BackgroundTransparency = 1
        self.portrait(portrait, hero)
    end
    self.label(self.root, 40, 475, 880, 28, "Auto attack    •    Tap your skill to hit all enemies    •    Guard when the meteor warning appears", 16, "e8e4ff")
end

function Menu:camp(battle, callback)
    local p = battle.progress
    self:open("STAGE  "..(p.stage-1).."  CLEAR", "Choose an upgrade",
        string.format("Next  /  %s      •      %d / %d HP", p.stages[p.stage].name, battle.hero.hp, battle.hero.maxHp))
    self:card(1, "ffb875", "Sharpen", "+20% attack", "Also boosts your skill", "POWER", function() callback("power") end)
    self:card(2, "cbb1ff", "Fortify", "+3 armor", "Reduce damage from each hit", "ARMOR", function() callback("armor") end)
    self:card(3, "62f5dc", "Restore", "+20 max HP", "Recover up to 65 HP", "HEAL", function() callback("heal") end)
end

function Menu:summary(battle, paused, retry, selectHero, resume, best)
    local stats = battle.stats
    local title = if paused then "Paused" elseif battle.status == "won" then "Victory" else "Defeat"
    self:open(string.upper(battle.hero.name.."   /   "..battle.tier), title,
        string.format("Stage %d   •   Wave %d   •   %.1f seconds", battle.progress.stage, battle.progress.wave, stats.seconds))
    self:card(1, "62f5dc", stats.kills.." KOs", stats.damage.." damage dealt",
        stats.taken.." damage taken", paused and "RESUME" or "PLAY AGAIN", paused and resume or function() retry(false) end)
    self:card(2, "ffb875", stats.bursts.." skills", stats.guards.." guards",
        "Start a fresh campaign", "CHANGE HERO", selectHero)
    self:card(3, "cbb1ff", "Session best", best and string.format("%.1f seconds", best) or "No wins yet",
        "Replay this hero and tier", "SAME RARITY", function() retry(true) end)
end

return Menu
