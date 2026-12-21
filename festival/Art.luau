-- Original flat vector illustrations built from rounded Roblox frames.
return function(box)
    local function shape(p,x,y,w,h,c,r,angle)
        local f = box(p,x,y,w,h,c,r)
        f.Rotation = angle or 0
        return f
    end
    local function sun(p,x,y,d,c)
        return box(p,x,y,d,d,c,d/2)
    end
    local function bowl(p)
        shape(p,166,0,7,91,"683738",3,25)
        shape(p,181,3,7,91,"683738",3,33)
        for i = 0, 2 do
            shape(p,96+i*21,7+i%2*8,5,23,"fff5da",3,16)
        end
        box(p,94,118,80,13,"653940",6)
        box(p,58,54,152,70,"167677",34)
        box(p,51,46,166,32,"fff2ce",16)
        box(p,58,50,152,22,"e85439",11)
        for i = 0, 2 do
            sun(p,75+i*42,43+i%2*6,20,"ffbd6f")
            sun(p,81+i*42,49+i%2*6,10,"ed5b41")
            shape(p,90+i*40,48,22,9,"218867",5,-34)
        end
        for i = 0, 6 do shape(p,79+i*17,89,10,10,"ffdc88",2,45) end
    end
    local function gloves(p)
        for _, side in {-1,1} do
            local g = shape(p,88+side*43,13,92,109,"59253d",22,side*17)
            box(g,8,68,76,37,"842941",9)
            box(g,11,78,70,16,"fff0cf",4)
            box(g,0,0,92,75,"cc3144",25)
            box(g,10,7,68,45,"f74d4c",22)
            box(g,16,14,36,9,"ff9891",5)
            box(g,side == 1 and 0 or 62,40,30,38,"aa2543",15)
            box(g,33,80,26,12,"25436c",3)
        end
        for i = -1, 1 do shape(p,131+i*18,2+math.abs(i)*3,5,15,"fff4c8",3,i*33) end
    end
    local function ranat(p)
        box(p,98,118,72,11,"762940",5)
        box(p,111,95,46,25,"b54538",6)
        box(p,33,49,202,61,"a33839",30)
        box(p,36,44,196,48,"ffbe51",24)
        for i = -5,5 do
            local y = 52-i*i*1.15
            shape(p,126+i*18,y,16,40,"66323b",4,-i*3)
            shape(p,126+i*18,y,16,33,"ffdb87",4,-i*3)
            sun(p,131+i*18,y+5,5,"8a4134")
        end
        for _,s in {-1,1} do
            shape(p,132+s*17,3,5,61,"7b3436",3,s*43)
            sun(p,124+s*36,0,20,"fff2cd")
        end
    end
    local function skyline(p)
        local rng = Random.new(91)
        for _ = 1, 62 do
            local x,y = rng:NextInteger(0,950),rng:NextInteger(0,380)
            shape(p,x,y,3,3,"ffd799",1,45)
        end
        for _, x in {18, 845} do
            for i = 1, 5 do
                local w = i*19
                local roof = shape(p,x+48-w/2,170+i*18,w,w,"164350",3,45)
                roof.BackgroundTransparency = 0.16
            end
            box(p,x,275,97,200,"164350",2)
            box(p,x+46,137,5,76,"164350",2)
        end
        for _,side in {-1,1} do
            for i = 0,5 do
                local x = side == 1 and 928-i*45 or 12+i*45
                local y = 13 + 36*math.sin(i*0.6)
                box(p,x+9,0,2,y+4,"9c7862",1)
                box(p,x+5,y+29,10,10,"ffba63",3)
                box(p,x-2,y,24,31,i%2==0 and "ff855e" or "ffcb73",10)
                box(p,x+4,y+4,5,19,"ffebaa",3)
            end
        end
    end
    return {bowl, gloves, ranat, skyline = skyline}
end
