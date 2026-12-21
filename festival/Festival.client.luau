local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Rules = require(storage:WaitForChild("Festival"))
local run = Rules.new()
local gui = Instance.new("ScreenGui")
gui.Name = "ThaiFestival"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local color = Color3.fromHex
local ink, cream, gold = "112439", "fff2d6", "ffcf73"

local function box(parent,x,y,w,h,hex,r,class)
    local f = Instance.new(class or "Frame")
    f.BorderSizePixel = 0
    f.Position, f.Size = UDim2.fromOffset(x,y), UDim2.fromOffset(w,h)
    f.BackgroundColor3 = color(hex)
    if r then Instance.new("UICorner",f).CornerRadius = UDim.new(0,r) end
    f.Parent = parent
    return f
end
local art = require(storage:WaitForChild("Art"))(box)
local function label(parent,x,y,w,h,text,size,tint,button)
    local f = box(parent,x,y,w,h,button or ink,12,button and "TextButton" or "TextLabel")
    f.BackgroundTransparency = button and 0 or 1
    f.Font = Enum.Font.GothamBold
    f.TextColor3, f.TextSize, f.Text = color(tint or cream), size, text
    return f
end
local function button(parent,x,y,w,h,text,hex,callback)
    local f = label(parent,x,y,w,h,text,21,ink,hex)
    f.Name = text
    f.Activated:Connect(callback)
    return f
end
local function canvas(p,x,y,w,h)
    local f = box(p,x,y,w,h,ink)
    f.BackgroundTransparency = 1
    return f
end
local bg = box(gui,0,0,0,0,"071722")
bg.Size = UDim2.fromScale(1,1)
local stage = box(bg,0,0,960,540,ink)
stage.ClipsDescendants = true
stage.AnchorPoint = Vector2.new(0.5,0.5)
stage.Position = UDim2.fromScale(0.5,0.5)
local scale = Instance.new("UIScale",stage)
local function resize()
    local v = bg.AbsoluteSize
    scale.Scale = math.max(0.01,math.min(v.X/960,v.Y/540))
end
bg:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local gradient = Instance.new("UIGradient",stage)
gradient.Rotation = 90
stage.BackgroundColor3 = color("ffffff")
gradient.Color = ColorSequence.new(color("0a2035"),color("155460"))
art.skyline(stage)
local page = canvas(stage,0,0,960,540)
local output = Instance.new("AudioDeviceOutput",gui)
local tones = {}
for i, pitch in {0.76,0.88,1,1.14,1.31} do
    local player = Instance.new("AudioPlayer",gui)
    player.Asset = "rbxasset://sounds/volume_slider.ogg"
    player.PlaybackSpeed, player.Volume = pitch, 0.36
    local wire = Instance.new("Wire",player)
    wire.SourceInstance, wire.TargetInstance = player, output
    tones[i] = player
end
local muted = false
local function tone(i)
    if muted then return end
    local sound = tones[i]
    sound.TimePosition = 0
    sound:Play()
end

-- Generation checks cancel delayed feedback and music when leaving a booth.
local generation = 0
local animate
local function reset()
    generation += 1
    animate = nil
    page:ClearAllChildren()
end
local function later(seconds,callback)
    local token = generation
    task.delay(seconds,function()
        if token == generation then callback() end
    end)
end
RunService.PreRender:Connect(function(dt)
    if animate then animate(dt) end
end)

local home, play, results
local function stars(parent,x,y,n)
    for i = 1,3 do
        local diamond = box(parent,x+32*(i-1),y,15,15,i<=n and "ffbd4b" or "4a586a",3)
        diamond.Rotation = 45
    end
end

home = function()
    reset()
    label(page,250,17,460,28,"S O F T   P O W E R    /    T H A I L A N D",15,gold)
    label(page,160,43,640,72,"เทศกาลเสน่ห์ไทย",52)
    label(page,100,116,760,35,"เก็บอย่างน้อย 1 ดาวจากทุกซุ้ม เพื่อเปิดงานฉลอง",20,"bdebdc")
    for i, booth in Rules.booths do
        local card = box(page,54+(i-1)*290,174,272,277,"10283b",21)
        box(card,0,0,272,145,booth.tint,21)
        box(card,0,123,272,22,booth.tint)
        art[i](canvas(card,2,8,268,132))
        label(card,10,149,252,42,booth.title,28,cream)
        label(card,6,188,260,26,booth.desc,17,"c7dbdb")
        stars(card,22,235,run.best[i])
        local hit = button(card,119,222,138,43,booth.action,booth.tint,function()
            run:start(i)
            play()
        end)
        hit.TextSize = 19
    end
    local caption = run:complete() and "เปิดงานฉลอง" or "สมุดสะสมดาว"
    label(page,254,468,452,48,caption.."     "..run:total().." / 9",23,gold)
    button(page,55,471,131,43,muted and "เปิดเสียง" or "ปิดเสียง",cream,function()
        muted = not muted
        home()
    end)
    if run:complete() then
        button(page,735,471,170,43,"ดูงานฉลอง",gold,function() results(true) end)
    end
end

results = function(final)
    reset()
    local booth = Rules.booths[run.index]
    local stamp = final and "SOFT POWER    /    THAILAND" or booth.title
    label(page,220,50,520,40,stamp,20,gold)
    local title = final and "เปิดงานฉลองสำเร็จ!" or (run.score > 0 and "ได้รับตราประจำซุ้ม!" or "ลองอีกครั้งนะ")
    label(page,100,91,760,76,title,46)
    if final then
        local rng = Random.new(27)
        for _ = 1,46 do
            local x = rng:NextInteger(20,940)
            if x < 225 or x > 735 then
                local spark = box(page,x,rng:NextInteger(100,510),9,16,Rules.booths[rng:NextInteger(1,3)].tint,2)
                spark.Rotation = rng:NextInteger(0,180)
            end
        end
        for i,b in Rules.booths do
            label(page,224,168+i*47,260,38,b.title,25,b.tint)
            stars(page,544,180+i*47,run.best[i])
        end
        label(page,200,369,560,44,"รวม "..run:total().." / 9 ดาว",26,gold)
        button(page,228,440,237,60,"กลับไปเก็บดาว",cream,home)
        button(page,495,440,237,60,"เริ่มงานใหม่",gold,function() run = Rules.new() home() end)
        for i,n in {1,3,4,5} do later((i-1)*0.17,function() tone(n) end) end
    else
        art[run.index](canvas(page,346,173,268,134))
        label(page,135,325,690,45,"รอบนี้ "..run.score.." / 3 ดาว     •     ดีที่สุด "..run.best[run.index].." / 3",24,booth.tint)
        button(page,224,409,243,64,"เล่นซ้ำ",cream,function() run:start(run.index) play() end)
        button(page,493,409,243,64,run:complete() and "เปิดงานฉลอง" or "ไปซุ้มอื่น",gold,function()
            if run:complete() then results(true) else home() end
        end)
    end
end

local function finish(message,text)
    message.Text = text
    animate = nil
    later(1.1,function()
        run:advance()
        if run.done then results(false) else play() end
    end)
end

local function kitchen(message)
    label(page,80,105,800,48,"ออร์เดอร์  /  "..run.recipe.dish,32,gold)
    label(page,65,156,830,41,"เลือกวัตถุดิบ 3 อย่างให้ถูกทั้งหมดเพื่อรับดาว",21)
    art[1](canvas(page,346,204,268,130))
    message.Text = "แตะวัตถุดิบที่ต้องใช้"
    for i,name in run.options do
        local slot
        slot = button(page,44+(i-1)*176,359,166,72,name,cream,function()
            local result = run:input(i)
            if result == "locked" then return end
            if result == "wrong" then
                slot.BackgroundColor3 = color("ff837b")
                message.Text = "ไม่อยู่ในออร์เดอร์นี้ เลือกต่อให้ครบ"
                tone(1)
            else
                slot.BackgroundColor3 = color("59dfc5")
                tone(run.cursor)
                message.Text = "เลือกถูก "..(run.cursor-1).." / 3 อย่าง"
                if result == "served" then
                    finish(message,run.mistakes == 0 and "เสิร์ฟแล้ว!  +1 ดาว" or "ครบแล้ว! ถ้าเลือกถูกทั้ง 3 ครั้งจะได้ดาว")
                end
            end
        end)
    end
end

local function boxing(message)
    local moves = {"หมัดตรง","เตะ","ศอก","เข่า","ถีบ","หมัดตรง"}
    label(page,60,103,840,43,"กดตอนขีดขาวอยู่ในแถบสีเขียว  •  เข้าเป้าทุก 2 ครั้งได้ 1 ดาว",21)
    art[2](canvas(page,346,150,268,135))
    local bar = box(page,120,297,720,35,ink,14)
    box(bar,(run.target-0.115)*720,0,0.23*720,35,"59dfc5",10)
    box(bar,run.target*720-3,0,6,35,"119780",2)
    local cursor = box(bar,0,-8,9,51,"ffffff",4)
    local time, pos = 0,0
    animate = function(dt)
        time += dt
        pos = 1-math.abs((time*run.speed)%2-1)
        cursor.Position = UDim2.fromOffset(pos*720-4,-8)
    end
    message.Text = "เข้าเป้า "..run.hits.." / 6     •     ต่อเนื่อง "..run.combo
    button(page,313,366,334,68,moves[run.round],"ff8779",function()
        local result = run:input(pos)
        if result == "locked" then return end
        tone(result == "miss" and 1 or 4)
        finish(message,({perfect="แม่นมาก!",hit="เข้าเป้า!",miss="พลาดไปนิด!"})[result])
    end)
end

local function music(message)
    label(page,60,105,840,43,"ดูและฟังให้จบ แล้วตีระนาดตามลำดับ",23)
    local keys = {}
    local listening = false
    local function flash(i)
        local k = keys[i]
        k.BackgroundColor3 = color("59dfc5")
        tone(i)
        later(0.33,function() k.BackgroundColor3 = color(gold) end)
    end
    local function demo()
        if listening or run.resolved then return end
        listening = true
        run.cursor = 1
        message.Text = "จำลำดับ "..#run.sequence.." เสียง"
        for i,note in run.sequence do
            later(0.4+(i-1)*0.65,function() flash(note) end)
        end
        later(0.4+#run.sequence*0.65,function()
            listening = false
            message.Text = "ตาคุณแล้ว!"
        end)
    end
    box(page,130,247,700,98,"ad483c",42)
    box(page,373,342,214,13,"ff9167",5)
    for i = 1,5 do
        local y = 211 - (i-3)^2 * 8
        keys[i] = button(page,143+(i-1)*136,y,128,116,tostring(i),gold,function()
            if listening or run.resolved then return end
            flash(i)
            local result = run:input(i)
            if result == "correct" then
                message.Text = "ถูกต้อง "..(run.cursor-1).." / "..#run.sequence
            else
                finish(message,result == "melody" and "บรรเลงสำเร็จ!  +1 ดาว" or "ลำดับที่ถูกคือ  "..table.concat(run.sequence,"  "))
            end
        end)
        keys[i].TextSize = 35
    end
    button(page,355,382,250,55,"ฟังอีกครั้ง",cream,demo)
    demo()
end

play = function()
    reset()
    local b = Rules.booths[run.index]
    button(page,53,60,148,41,"กลับหน้างาน",cream,home).TextSize = 17
    local max = run.index == 2 and 6 or 3
    label(page,219,51,522,50,b.title.."    /    "..run.round.." จาก "..max,29,b.tint)
    stars(page,797,75,run.score)
    local message = label(page,38,453,884,57,"",23,cream)
    local games = {kitchen,boxing,music}
    games[run.index](message)
end
home()
