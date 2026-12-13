local spawnersnsuch = {}

spawnersnsuch.bulletlist = {}

spawnersnsuch.intersection2vs4 = function(x, y, box_x, box_x2, box_y, box_y2)
    if x > box_x and x < box_x2 and y > box_y and y < box_y2 then
        --set the hovered rectangle to the name, set hovering to true and set the curson to hand
        return true
    end
    return false
end

spawnersnsuch.spawnbullet = function(x,y,angle,speed,update,image)

    table.insert(spawnersnsuch.bulletlist,{
            ["x"] = x,
            ["y"] = y,
            ["angle"] = angle,
            ["speed"] = speed,
            ["update"] = update,
            ["image"] = image,
            ["counter"] = 0
        })

end

spawnersnsuch.ringspawner = function(basex, basey, sides, radius, baseangle, functione, speed,image)
    local angles = 360/sides
    for numby=1,sides do
        local currentangle = angles*numby + baseangle
        spawnersnsuch.spawnbullet(math.cos(math.rad(currentangle))*radius + basex,math.sin(math.rad(currentangle))*radius + basey,currentangle,speed,functione,image)
    end
end

spawnersnsuch.ringspawner2 = function(basex, basey, sides, radius, baseangle, functione, speed,image)
    local angles = 360/sides
    for numby=1,sides do
        local currentangle = angles*numby + baseangle
        spawnersnsuch.spawnbullet(math.cos(math.rad(currentangle))*radius + basex,math.sin(math.rad(currentangle))*radius + basey,baseangle,speed,functione,image)
    end
end

spawnersnsuch.enemylist = {}

local function shallowClonechecker(thing)
    if thing ~= nil then return shallowClone(thing) end
end

spawnersnsuch.spawnenemy = function(x,y,image,update, life,ondeath,miscthings)
    if resetablethings.lockspawning == false then
        table.insert(spawnersnsuch.enemylist,{
        ["x"] = x,
        ["y"] = y,
        ["image"] = image,
        ["counter"] = 0,
        ["update"] = update,
        ["life"] = life,
        ["ondeath"] = ondeath,
        ["angle"] = 90,
        ["miscthings"] = shallowClonechecker(miscthings)
    })
    end
end

--player's shot

spawnersnsuch.shotlist = {}

spawnersnsuch.misclist = {}

spawnersnsuch.spawnmisc = function(x,y,image,update)
    table.insert(spawnersnsuch.misclist,{
        ["x"] = x,
        ["y"] = y,
        ["image"] = image,
        ["counter"] = 0,
        ["update"] = update
    })
end

spawnersnsuch.itemlist = {}

spawnersnsuch.spawnitem = function(x,y,image,oncollect)
    table.insert(spawnersnsuch.itemlist,{
        ["x"] = x,
        ["y"] = y,
        ["image"] = image,
        ["oncollect"] = oncollect,
        ["ischasing"] = false
    })
end

spawnersnsuch.stagedata = {
    [1] = {
        ["music"] = love.audio.newSource("assets/audio/ontherun.ogg","static"),
        ["bg"] = {love.graphics.newImage("assets/image/testbg.png")},
    }
}

spawnersnsuch.perframespawner = {}

spawnersnsuch.explosionthing = function(x,y)
    spawnersnsuch.spawnmisc(x,y,"explosion1",function(i)
        spawnersnsuch.misclist[i].counter = spawnersnsuch.misclist[i].counter + 1

        if spawnersnsuch.misclist[i].counter == 4 then
            spawnersnsuch.misclist[i].image = "explosion2"
        end

        if spawnersnsuch.misclist[i].counter == 8 then
            spawnersnsuch.misclist[i].image = "explosion3"
        end

        if spawnersnsuch.misclist[i].counter == 16 then
            spawnersnsuch.misclist[i].image = "explosion4"
        end

        if spawnersnsuch.misclist[i].counter >= 20 then
            spawnersnsuch.misclist[i].image = "explosion5"
        end

        if spawnersnsuch.misclist[i].counter >= 24 then
            table.remove(spawnersnsuch.misclist,i)
        end
    end)
end

spawnersnsuch.wipeenemies = function()

    for i,v in ipairs(spawnersnsuch.enemylist) do
        spawnersnsuch.explosionthing(v.x,v.y)
        v.ondeath(i)
    end
    
    spawnersnsuch.enemylist = {}
end

local function addpoweritem(x,y)
    spawnersnsuch.spawnitem(x + rng:random(-20,20),y + rng:random(-10,10),"poweritem",function()
        playertable.shotpower = playertable.shotpower + 5
        resetablethings.score = resetablethings.score + 20
    end)
end

local function addscoreitem(x,y)
    spawnersnsuch.spawnitem(x + rng:random(-20,20),y + rng:random(-10,10),"scoreitem",function()
        resetablethings.score = resetablethings.score + 200
    end)
end

local function addbigscoreitem(x,y)
    spawnersnsuch.spawnitem(x + rng:random(-20,20),y + rng:random(-10,10),"bigscore",function()
        resetablethings.score = resetablethings.score + 2000
    end)
end

local defaultbulletfucktion = 
    --function for the bullet
    function(i)
        spawnersnsuch.bulletlist[i].counter = spawnersnsuch.bulletlist[i].counter + 1
        spawnersnsuch.bulletlist[i].x = spawnersnsuch.bulletlist[i].x + math.cos(math.rad(spawnersnsuch.bulletlist[i].angle))*spawnersnsuch.bulletlist[i].speed
        spawnersnsuch.bulletlist[i].y = spawnersnsuch.bulletlist[i].y + math.sin(math.rad(spawnersnsuch.bulletlist[i].angle))*spawnersnsuch.bulletlist[i].speed
    end

local function popcornenemythatpopsup(x,y)
    spawnersnsuch.spawnenemy(x,y,"bigball",
    
    --enemy behavior

    function(j)
        spawnersnsuch.enemylist[j].counter = spawnersnsuch.enemylist[j].counter + 1

        if spawnersnsuch.enemylist[j].counter < 30 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y + 2
        elseif spawnersnsuch.enemylist[j].counter < 150 then
            if spawnersnsuch.enemylist[j].counter % 12 == 0 then
                spawnersnsuch.ringspawner(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,6,10,math.deg(math.atan2(- spawnersnsuch.enemylist[j].y + playertable.y,-spawnersnsuch.enemylist[j].x + playertable.x)),
                defaultbulletfucktion,8,"smallball")
            end
        elseif spawnersnsuch.enemylist[j].counter < 180 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y - 2
        else
            table.remove(spawnersnsuch.enemylist,j)
        end
    end, 2,function(j) addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y) end
    )
end

local function harmlesspopcornenemythatpopsup(x,y)
    spawnersnsuch.spawnenemy(x,y,"bigball",
    
    --enemy behavior

    function(j)
        spawnersnsuch.enemylist[j].counter = spawnersnsuch.enemylist[j].counter + 1

        if spawnersnsuch.enemylist[j].counter < 30 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y + 2
        elseif spawnersnsuch.enemylist[j].counter < 150 then
        elseif spawnersnsuch.enemylist[j].counter < 180 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y - 2
        else
            table.remove(spawnersnsuch.enemylist,j)
        end
    end, 2,function(j) addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y) end
    )
end

local function lesspopcornyenemy(x,y)
    spawnersnsuch.spawnenemy(x,y,"bigball",
    
    --enemy behavior

    function(j)
        spawnersnsuch.enemylist[j].counter = spawnersnsuch.enemylist[j].counter + 1

        if spawnersnsuch.enemylist[j].counter < 30 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y + 2
        elseif spawnersnsuch.enemylist[j].counter < 300 then
            if spawnersnsuch.enemylist[j].counter % 15 == 0 then
                spawnersnsuch.ringspawner(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,16,10,spawnersnsuch.enemylist[j].counter*math.exp(1)*280,
                defaultbulletfucktion,4,"bigball")
            end
            if spawnersnsuch.enemylist[j].counter % 40 == 0 then
                spawnersnsuch.spawnbullet(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,math.deg(math.atan2(- spawnersnsuch.enemylist[j].y + playertable.y,-spawnersnsuch.enemylist[j].x + playertable.x)),6,
                defaultbulletfucktion,"smallball")
                spawnersnsuch.spawnbullet(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,math.deg(math.atan2(- spawnersnsuch.enemylist[j].y + playertable.y,-spawnersnsuch.enemylist[j].x + playertable.x))+3,6,
                defaultbulletfucktion,"smallball")
                spawnersnsuch.spawnbullet(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,math.deg(math.atan2(- spawnersnsuch.enemylist[j].y + playertable.y,-spawnersnsuch.enemylist[j].x + playertable.x))-3,6,
                defaultbulletfucktion,"smallball")
            end
        elseif spawnersnsuch.enemylist[j].counter < 330 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y - 2
        else
            table.remove(spawnersnsuch.enemylist,j)
        end
    end, 20,function(j)
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addscoreitem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addscoreitem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
    end
    )
end

local function popcornenemythatmovestotheright(x,y)
    spawnersnsuch.spawnenemy(x,y,"bigball",
    
    --enemy behavior

    function(j)
        spawnersnsuch.enemylist[j].counter = spawnersnsuch.enemylist[j].counter + 1

        spawnersnsuch.enemylist[j].x = spawnersnsuch.enemylist[j].x + math.cos(math.rad(spawnersnsuch.enemylist[j].angle))*2
        spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y + math.sin(math.rad(spawnersnsuch.enemylist[j].angle))*2

        if spawnersnsuch.enemylist[j].counter > 60 and spawnersnsuch.enemylist[j].counter < 105 then
            spawnersnsuch.enemylist[j].angle = spawnersnsuch.enemylist[j].angle - 2
        end


        if spawnersnsuch.enemylist[j].counter % 100 == 0 then
            spawnersnsuch.ringspawner(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,6,10,math.deg(math.atan2(- spawnersnsuch.enemylist[j].y + playertable.y,-spawnersnsuch.enemylist[j].x + playertable.x)),
            defaultbulletfucktion,5,"smallball")
        end


        if spawnersnsuch.enemylist[j].x > 420 then
            table.remove(spawnersnsuch.enemylist,j)
        end
    end, 2,function(j) addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y) end
    )
end

local function popcornenemythatmovestotheleft(x,y)
    spawnersnsuch.spawnenemy(x,y,"bigball",
    
    --enemy behavior

    function(j)
        spawnersnsuch.enemylist[j].counter = spawnersnsuch.enemylist[j].counter + 1

        spawnersnsuch.enemylist[j].x = spawnersnsuch.enemylist[j].x + math.cos(math.rad(spawnersnsuch.enemylist[j].angle))*2
        spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y + math.sin(math.rad(spawnersnsuch.enemylist[j].angle))*2

        if spawnersnsuch.enemylist[j].counter > 60 and spawnersnsuch.enemylist[j].counter < 105 then
            spawnersnsuch.enemylist[j].angle = spawnersnsuch.enemylist[j].angle + 2
        end


        if spawnersnsuch.enemylist[j].counter % 100 == 0 then
            spawnersnsuch.ringspawner(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,6,10,math.deg(math.atan2(- spawnersnsuch.enemylist[j].y + playertable.y,-spawnersnsuch.enemylist[j].x + playertable.x)),
            defaultbulletfucktion,5,"smallball")
        end


        if spawnersnsuch.enemylist[j].x < -20 then
            table.remove(spawnersnsuch.enemylist,j)
        end
    end, 2,function(j) addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y) end
    )
end

local function bossishenemy(x,y)
    spawnersnsuch.spawnenemy(x,y,"bigball",
    
    --enemy behavior

    function(j)
        spawnersnsuch.enemylist[j].counter = spawnersnsuch.enemylist[j].counter + 1

        if spawnersnsuch.enemylist[j].counter < 30 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y + 2
        elseif spawnersnsuch.enemylist[j].counter < 1200 then
            if spawnersnsuch.enemylist[j].life > 200 then

                if spawnersnsuch.enemylist[j].counter % 15 == 0 then
                    spawnersnsuch.ringspawner(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,13,10,spawnersnsuch.enemylist[j].counter*math.exp(1)*341,
                    defaultbulletfucktion,3,"smallball")
                end

                if spawnersnsuch.enemylist[j].counter % 20 == 0 then
                    spawnersnsuch.ringspawner(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,20,1,rng:random(0,359),
                    function(i)
                        spawnersnsuch.bulletlist[i].counter = spawnersnsuch.bulletlist[i].counter + 1
                        if spawnersnsuch.bulletlist[i].counter < 60 then
                            spawnersnsuch.bulletlist[i].x = spawnersnsuch.bulletlist[i].x + math.cos(math.rad(spawnersnsuch.bulletlist[i].angle))*spawnersnsuch.bulletlist[i].speed
                            spawnersnsuch.bulletlist[i].y = spawnersnsuch.bulletlist[i].y + math.sin(math.rad(spawnersnsuch.bulletlist[i].angle))*spawnersnsuch.bulletlist[i].speed
                        else
                            spawnersnsuch.bulletlist[i].y = spawnersnsuch.bulletlist[i].y + spawnersnsuch.bulletlist[i].speed
                        end
                    end,4,"bigball")
                end
            else
                if spawnersnsuch.enemylist[j].miscthings.isoverfirst == false then
                    spawnersnsuch.bulletlist = {}
                    spawnersnsuch.enemylist[j].miscthings.isoverfirst = true
                end
                if spawnersnsuch.enemylist[j].counter % 10 == 0 then
                    spawnersnsuch.ringspawner(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,20,10,rng:random(0,359),
                    defaultbulletfucktion,2,"smallball")
                end

                if spawnersnsuch.enemylist[j].counter % 40 == 0 then
                    spawnersnsuch.ringspawner2(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,10,20,math.deg(math.atan2(- spawnersnsuch.enemylist[j].y + playertable.y,-spawnersnsuch.enemylist[j].x + playertable.x)),
                    defaultbulletfucktion,6,"bigball")
                end
            end
        elseif spawnersnsuch.enemylist[j].counter < 1230 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y - 2
        else
            resetablethings.lockspawning = false
            table.remove(spawnersnsuch.enemylist,j)
        end
    end, 300,function(j) resetablethings.lockspawning = false; if playertable.isbombing == false then 
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addbigscoreitem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)

    end end,
    {["isoverfirst"] = false})

    resetablethings.lockspawning = true
end

local function laterenemy(x,y,dir)
    spawnersnsuch.spawnenemy(x,y,"bigball",
    
    --enemy behavior

    function(j)
        spawnersnsuch.enemylist[j].counter = spawnersnsuch.enemylist[j].counter + 1

        if spawnersnsuch.enemylist[j].counter < 30 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y + 2
        elseif spawnersnsuch.enemylist[j].counter < 300 then
            if spawnersnsuch.enemylist[j].counter % 10 == 0 then
                spawnersnsuch.ringspawner(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,12,10,spawnersnsuch.enemylist[j].counter*math.exp(1)*dir,
                defaultbulletfucktion,4,"smallball")
            end
        elseif spawnersnsuch.enemylist[j].counter < 330 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y - 2
        else
            table.remove(spawnersnsuch.enemylist,j)
        end
    end, 100,function(j) addscoreitem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y) end
    )
end

local function lastenemy(x,y)
    spawnersnsuch.spawnenemy(x,y,"bigball",
    
    --enemy behavior

    function(j)
        spawnersnsuch.enemylist[j].counter = spawnersnsuch.enemylist[j].counter + 1

        if spawnersnsuch.enemylist[j].counter < 30 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y + 2
        elseif spawnersnsuch.enemylist[j].counter < 1200 then
            if spawnersnsuch.enemylist[j].counter % 5 == 0 then
                spawnersnsuch.enemylist[j].miscthings.spinny = spawnersnsuch.enemylist[j].miscthings.spinny *1.01
                spawnersnsuch.ringspawner(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y,16,10,200*spawnersnsuch.enemylist[j].miscthings.spinny,
                defaultbulletfucktion,3,"smallball")
            end
        elseif spawnersnsuch.enemylist[j].counter < 1230 then
            spawnersnsuch.enemylist[j].y = spawnersnsuch.enemylist[j].y - 2
        else
            table.remove(spawnersnsuch.enemylist,j)
        end
    end, 400,function(j)if playertable.isbombing == false then 
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addpoweritem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)
        addbigscoreitem(spawnersnsuch.enemylist[j].x,spawnersnsuch.enemylist[j].y)

    end end,
    {["spinny"] = 10})
end

local function dumbsign(x,y)
    spawnersnsuch.spawnmisc(x,y,"tired",
    
    --enemy behavior

    function(j)
        spawnersnsuch.misclist[j].counter = spawnersnsuch.misclist[j].counter + 1

        if spawnersnsuch.misclist[j].counter < 150 then
            spawnersnsuch.misclist[j].y = spawnersnsuch.misclist[j].y + 2
        end
    end)
end

spawnersnsuch.perframespawner[1] = {
    [0] = function()
        spawnersnsuch.stagedata[1].bg = {love.graphics.newImage("assets/image/testbg.png")}
    end,
    [130] = 
    function()
        popcornenemythatpopsup(50,0,1)
    end,
    [160] = 
    function()
        popcornenemythatpopsup(150,0)
    end,
    [190] = 
    function()
        popcornenemythatpopsup(250,0)
    end,
    [220] = 
    function()
        popcornenemythatpopsup(350,0)
    end,
    [220] = 
    function()
        popcornenemythatpopsup(350,0)
    end,
    [340] = function()
        spawnersnsuch.stagedata[1].bg = {
            love.graphics.newImage("assets/image/bglv1transi.png")
        }
    end,
    [350] = function()
        spawnersnsuch.stagedata[1].bg = {
            love.graphics.newImage("assets/image/bglv1_01.png"),
            love.graphics.newImage("assets/image/bglv1_02.png"),
            love.graphics.newImage("assets/image/bglv1_03.png")
        }
    end,
    [450] = 
    function()
        popcornenemythatmovestotheright(250,0)
    end,
    [470] = 
    function()
        popcornenemythatmovestotheright(240,0)
    end,
    [490] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [510] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [530] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [550] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [570] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [660] = 
    function()
        popcornenemythatmovestotheleft(150,0)
    end,
    [680] = 
    function()
        popcornenemythatmovestotheleft(160,0)
    end,
    [700] = 
    function()
        popcornenemythatmovestotheleft(170,0)
    end,
    [720] = 
    function()
        popcornenemythatmovestotheleft(170,0)
    end,
    [740] = 
    function()
        popcornenemythatmovestotheleft(170,0)
    end,
    [760] = 
    function()
        popcornenemythatmovestotheleft(170,0)
    end,
    [790] = 
    function()
        popcornenemythatmovestotheright(250,0)
    end,
    [810] = 
    function()
        popcornenemythatmovestotheright(240,0)
    end,
    [830] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [850] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [870] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [890] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [910] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [1050] = 
    function()
        lesspopcornyenemy(100,0)
    end,
    [1250] = 
    function()
        lesspopcornyenemy(300,0)
    end,
    [1430] = 
    function()
        popcornenemythatpopsup(50,0)
    end,
    [1460] = 
    function()
        popcornenemythatpopsup(150,0)
    end,
    [1490] = 
    function()
        popcornenemythatpopsup(250,0)
    end,
    [1520] = 
    function()
        popcornenemythatpopsup(350,0)
    end,
    [1770] = 
    function()
        bossishenemy(200,0)
    end,
    [1900] =
    function()
        lesspopcornyenemy(100,0)
    end,

    [2100] =
    function()
        lesspopcornyenemy(200,0)
    end,

    [2300] =
    function()
        lesspopcornyenemy(300,0)
    end,

    [2500] =
    function()
        lesspopcornyenemy(200,0)
    end,

    [2700] =
    function()
        lesspopcornyenemy(100,0)
    end,

    [2900] =
    function()
        lesspopcornyenemy(200,0)
    end,

    [3220] = 
    function()
        popcornenemythatmovestotheright(250,0)
    end,
    [3240] = 
    function()
        popcornenemythatmovestotheright(240,0)
    end,
    [3260] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [3280] = 
    function()
        popcornenemythatmovestotheright(230,0)
    end,
    [3400] = 
    function()
        popcornenemythatmovestotheleft(150,0)
    end,
    [3420] = 
    function()
        popcornenemythatmovestotheleft(160,0)
    end,
    [3440] = 
    function()
        popcornenemythatmovestotheleft(170,0)
    end,
    [3460] = 
    function()
        popcornenemythatmovestotheleft(170,0)
    end,
    [3600] = 
    function()
        laterenemy(200,0,1)
    end,
    [3720] = 
    function()
        popcornenemythatmovestotheright(250,0)
        popcornenemythatmovestotheleft(150,0)
    end,
    [3740] = 
    function()
        popcornenemythatmovestotheright(240,0)
        popcornenemythatmovestotheleft(160,0)
    end,
    [3760] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [3780] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [3800] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [3820] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [3840] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [3860] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [3880] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [3900] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [3920] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [3980] = 
    function()
        laterenemy(100,0,1)
        laterenemy(300,0,-1)
    end,
    [4020] = 
    function()
        popcornenemythatmovestotheright(250,0)
        popcornenemythatmovestotheleft(150,0)
    end,
    [4040] = 
    function()
        popcornenemythatmovestotheright(240,0)
        popcornenemythatmovestotheleft(160,0)
    end,
    [4060] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [4080] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [4100] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [4120] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [4140] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [4160] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [4180] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [4200] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [4220] = 
    function()
        popcornenemythatmovestotheright(230,0)
        popcornenemythatmovestotheleft(170,0)
    end,
    [4300] = 
    function()
        lesspopcornyenemy(100,0)
    end,
    [4650] = 
    function()
        lesspopcornyenemy(300,0)
    end,
    [5020] = 
    function()
        lastenemy(200,0)
    end,
    [6100] = 
    function()
        dumbsign(200,-100)
    end
}

return spawnersnsuch
