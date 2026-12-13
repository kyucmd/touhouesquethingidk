local Class = require("humpy.class")

sounds = {
    ["shot"] = love.audio.newSource("assets/audio/shot.ogg","static"),
    ["die"] = love.audio.newSource("assets/audio/die.ogg","static"),
    ["collect"] = love.audio.newSource("assets/audio/collect.ogg","static"),
    ["youdie"] = love.audio.newSource("assets/audio/youdie.ogg","static"),
    ["score"] = love.audio.newSource("assets/audio/scoreyay.ogg","static"),
    ["charge"] = love.audio.newSource("assets/audio/charge.ogg","static"),
}

--for makin copies of tablez

function shallowClone(original)
   -- create an empty table   
   local copy = {}
   
   -- loop through all entries	  
   for key, value in pairs(original) do
      copy[key] = value
   end
   
   -- return the cloned copy
   return copy
end

state = "mainmenu"

local screenbg = love.graphics.newImage("assets/image/screenbg.png")

local hitbox = love.graphics.newImage("assets/image/hitbox.png")

--things that change when you reset

local defaultresetables = {
    ["score"] = 0,
    ["counter"] = 0,
    ["stage"] = 1,
    ["bgcounter"] = 1,
    ["lockspawning"] = false,
    ["score"] = 0
}

resetablethings = shallowClone(defaultresetables)


--general table for the things the player needs

local playerdefaults = {
    ["x"] = 200,
    ["y"] = 700,
    ["movementspeed"] = 4,
    ["focusedspeed"] = 1.7,
    ["lifes"] = 3,
    ["bombs"] = 3,
    ["invincibility"] = 120,
    ["ismovingup"] = true,
    ["moveupcounter"] = 29,
    ["shotpower"] = 0,
    ["isbombing"] = false,
    ["bombingcounter"] = 0,
}

playertable = shallowClone(playerdefaults)

--colision between two circles...

local function distancething(x1,x2,y1,y2)
    return math.sqrt( (x1 - x2)^2 + (y1 - y2)^2 )
end

local function circlecirclecollision(x1,x2,y1,y2,r1,r2)
    return distancething(x1,x2,y1,y2) < r1+r2
end

--list of images

local imagelist = {
    ["bigball"] = {["image"] = love.graphics.newImage("assets/image/bigball.png"),
        ["radius"] = 12
    },
    ["smallball"] = {["image"] = love.graphics.newImage("assets/image/smallball.png"),
        ["radius"] = 4
    },
    ["player"] = {["image"] = love.graphics.newImage("assets/image/player.png")},
    ["testenemy"] = {["image"] = love.graphics.newImage("assets/image/enemyplaceholder.png")},
    ["shot"] = {["image"] = love.graphics.newImage("assets/image/shot.png")},
    ["explosion1"] = {["image"] = love.graphics.newImage("assets/image/explosion1.png")},
    ["explosion2"] = {["image"] = love.graphics.newImage("assets/image/explosion2.png")},
    ["explosion3"] = {["image"] = love.graphics.newImage("assets/image/explosion3.png")},
    ["explosion4"] = {["image"] = love.graphics.newImage("assets/image/explosion4.png")},
    ["explosion5"] = {["image"] = love.graphics.newImage("assets/image/explosion5.png")},
    ["poweritem"] = {["image"] = love.graphics.newImage("assets/image/poweritem.png")},
    ["scoreitem"] = {["image"] = love.graphics.newImage("assets/image/scoreitem.png")},
    ["bigscore"] = {["image"] = love.graphics.newImage("assets/image/bigscore.png")},
    ["tired"] = {["image"] = love.graphics.newImage("assets/image/sotired.png")}
}

local testbgimage = love.graphics.newImage("assets/image/testbg.png")

--adds the width to the image table

for _, v in pairs(imagelist) do 
    imx, imy = v.image:getPixelDimensions()

    v["imx"] = imx
    v["imy"] = imy
end

--list of bullets, for rendering

local spawnersnsuch = require("spawnersnsuch")

--reset function

local function reseteverything()
    resetablethings = shallowClone(defaultresetables)
    playertable = shallowClone(playerdefaults)
    spawnersnsuch.bulletlist = {}
    spawnersnsuch.enemylist = {}
    spawnersnsuch.shotlist = {}
    spawnersnsuch.misclist = {}
    spawnersnsuch.itemlist = {}
end

local function stagetransition(number)
    resetablethings.lockspawning = false,
    spawnersnsuch.stagedata[resetablethings.stage].music:stop()
    resetablethings.counter = 0
    playertable["invincibility"] = 120
    playertable["ismovingup"] = true
    playertable["moveupcounter"] = 29
    playertable["isbombing"] = false
    playertable["bombingcounter"] = 0
    resetablethings.stage = number
    spawnersnsuch.stagedata[resetablethings.stage].music:play()

    spawnersnsuch.bulletlist = {}
    spawnersnsuch.enemylist = {}
    spawnersnsuch.shotlist = {}
    spawnersnsuch.misclist = {}
    spawnersnsuch.itemlist = {}
end

--runs when the player dies

local function deathfunction()

    --subtracts the player's lifes and makes it invicible for a short amount of time
    --also clears the screen off of bullets

    local thing = sounds.youdie:clone()
    thing:play()

    resetablethings.score = resetablethings.score - 400
    if resetablethings.score < 0 then
        resetablethings.score = 0
    end

    playertable.lifes = playertable.lifes - 1
    if playertable.bombs < 3 then
        playertable.bombs = 3
    end

    if playertable.lifes < 0 then
        spawnersnsuch.stagedata[resetablethings.stage].music:stop()
        sounds.score:stop()
        sounds.score:play()
        state = "deathscreen"
    else
        playertable.invincibility = 240
        spawnersnsuch.bulletlist = {}

        playertable.ismovingup = true
        --spawns a little explosion thing

        spawnersnsuch.explosionthing(playertable.x,playertable.y)

        playertable.shotpower = playertable.shotpower - 100
        if playertable.shotpower < 0 then
            playertable.shotpower = 0
        end
        playertable.x = 200
        playertable.y = 700
    end
end

local sidegamecanvas

local loadstates = {
    ["maingame"] = function()
        
    end
}

local fonty = love.graphics.newImageFont("assets/image/fontnumbers.png", "1234567890LB")

function love.load()
    spawnersnsuch.stagedata[1].music:setVolume( 0.8 )
    rng = love.math.newRandomGenerator( )

    sidegamecanvas = love.graphics.newCanvas(400,650)

end

function love.keypressed(key, scancode, isrepeat)
    if key == "x" and state == "maingame" and playertable.bombs > 0 and playertable.invincibility == 0 then
        local thing = sounds.charge:clone()
        thing:play()
        playertable.bombs = playertable.bombs - 1
        playertable.isbombing = true

        playertable.invincibility = 200
   end
end



local updatestates = {
    ["maingame"] = function()


        if not spawnersnsuch.stagedata[resetablethings.stage].music:isPlaying() then
            spawnersnsuch.stagedata[resetablethings.stage].music:play()
        end

        if playertable.isbombing then
            playertable.bombingcounter = playertable.bombingcounter + 1

            if playertable.bombingcounter == 50 then
                local thing = sounds.die:clone()
                thing:setPitch(0.6)
                thing:play()
                spawnersnsuch.wipeenemies()
                spawnersnsuch.bulletlist = {}
            end

            if playertable.bombingcounter > 100 then
                playertable.bombingcounter = 0
                playertable.isbombing = false
            end
        end

        --player invincibility

        if playertable.invincibility > 0 then
            playertable.invincibility = playertable.invincibility - 1
        end

        --spawner

        if spawnersnsuch.perframespawner[resetablethings.stage][resetablethings.counter] ~= nil then
            spawnersnsuch.perframespawner[resetablethings.stage][resetablethings.counter]()
        end

        --enemies

        for i, v in ipairs(spawnersnsuch.enemylist) do
            v.update(i)
            if spawnersnsuch.intersection2vs4(playertable.x,playertable.y,v.x - imagelist[v.image].imx/2,v.x + imagelist[v.image].imx - imagelist[v.image].imx/2, v.y - imagelist[v.image].imy/2, v.y + imagelist[v.image].imy -imagelist[v.image].imy/2) and invincibility == 0 then
                deathfunction()
            end
        end
        --player movement

        if playertable.ismovingup then
            playertable.moveupcounter = playertable.moveupcounter + 1

            if playertable.moveupcounter > 30 then
                playertable.y = playertable.y - 2
            end

            if playertable.moveupcounter > 100 then
                playertable.ismovingup = false
                playertable.moveupcounter = 0
            end

        else
            local currentspeed

            if love.keyboard.isDown("lshift") then
                currentspeed = playertable.focusedspeed
            else
                currentspeed = playertable.movementspeed
            end

            if love.keyboard.isDown("left") then
                if playertable.x > 0 then
                    playertable.x = playertable.x - currentspeed
                end

            elseif love.keyboard.isDown("right") then
                if playertable.x < 400 then
                    playertable.x = playertable.x + currentspeed
                end
            end

            if love.keyboard.isDown("down") then
                if playertable.y < 650 then
                    playertable.y = playertable.y + currentspeed
                end

            elseif love.keyboard.isDown("up") then
                if playertable.y > 0 then
                    playertable.y = playertable.y - currentspeed
                end
            end
        end

        --player shot

        if resetablethings.counter % 4 == 0 and not playertable.ismovingup then
            if love.keyboard.isDown("z") then
                if playertable.shotpower < 100 then

                elseif playertable.shotpower < 200 then
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x - 18, ["y"] = playertable.y,["powa"] = 0.6})
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x + 18, ["y"] = playertable.y,["powa"] = 0.6})
                elseif playertable.shotpower < 300 then
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x - 18, ["y"] = playertable.y,["powa"] = 0.4})
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x + 18, ["y"] = playertable.y,["powa"] = 0.4})
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x - 24, ["y"] = playertable.y,["powa"] = 0.4})
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x + 24, ["y"] = playertable.y,["powa"] = 0.4})
                else
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x - 18, ["y"] = playertable.y,["powa"] = 0.3})
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x + 18, ["y"] = playertable.y,["powa"] = 0.3})
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x - 24, ["y"] = playertable.y,["powa"] = 0.3})
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x + 24, ["y"] = playertable.y,["powa"] = 0.3})
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x - 30, ["y"] = playertable.y,["powa"] = 0.3})
                    table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x + 30, ["y"] = playertable.y,["powa"] = 0.3})
                end
                table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x - 9, ["y"] = playertable.y,["powa"] = 1})
                table.insert(spawnersnsuch.shotlist,{["x"] = playertable.x + 9, ["y"] = playertable.y,["powa"] = 1})
            end
        end

        local isshooting = false

        for i,v in ipairs(spawnersnsuch.shotlist) do
            v.y = v.y - 10
            if v.y < -10 then
                table.remove(spawnersnsuch.shotlist,i)
            end
            for j,w in ipairs(spawnersnsuch.enemylist) do
                if spawnersnsuch.intersection2vs4(v.x,v.y,w.x - imagelist[w.image].imx/2,w.x + imagelist[w.image].imx - imagelist[w.image].imx/2, w.y - imagelist[w.image].imy/2, w.y + imagelist[w.image].imy -imagelist[w.image].imy/2) then
                    isshooting = true
                    table.remove(spawnersnsuch.shotlist,i)
                    w.life = w.life - v.powa
                    if w.life < 0 then
                        local thing = sounds.die:clone()
                        thing:setPitch(rng:random(950,1050)/1000)
                        thing:play()
                        resetablethings.score = resetablethings.score + 10
                        w.ondeath(j)
                        spawnersnsuch.explosionthing(w.x,w.y)
                        table.remove(spawnersnsuch.enemylist,j)
                    end
                    break
                end
            end
        end

        if isshooting == true then
            resetablethings.score = resetablethings.score + 1
        end

        --items

        for i, v in ipairs(spawnersnsuch.itemlist) do
            if v.ischasing then
                local angle = math.atan2(playertable.y - v.y,playertable.x - v.x)
                v.x = v.x + math.cos(angle)*7
                v.y = v.y + math.sin(angle)*7
                if distancething(playertable.x,v.x,playertable.y,v.y) < 4 then
                    local thing = sounds.collect:clone()
                        thing:setPitch(rng:random(950,1050)/1000)
                        thing:play()
                    v.oncollect()
                    table.remove(spawnersnsuch.itemlist,i)
                end
            else
                v.y = v.y + 3
                if v.y > 670 then
                    table.remove(spawnersnsuch.itemlist,i)
                end
                if distancething(playertable.x,v.x,playertable.y,v.y) < 60 then
                    v.ischasing = true
                end
            end
        end

        --bullets

        for i, v in ipairs(spawnersnsuch.bulletlist) do
            v.update(i)
            if circlecirclecollision(v.x,
            playertable.x,
            v.y,
            playertable.y,
            imagelist[v.image].radius,2) and playertable.invincibility == 0 then
                deathfunction()
                break
            end
            if v.x < -50 or v.x > 450 or v.y < -50 or v.y > 650 then
                table.remove(spawnersnsuch.bulletlist,i)
            end
        end

        --other stuff

        if resetablethings.counter % 10 == 0 then
            resetablethings.bgcounter = resetablethings.bgcounter + 1
            if resetablethings.bgcounter > #spawnersnsuch.stagedata[resetablethings.stage].bg then
                resetablethings.bgcounter = 1
            end
        end

        for i, v in ipairs(spawnersnsuch.misclist) do
            v.update(i)
        end

        --counter
        resetablethings.counter = resetablethings.counter + 1


        if resetablethings.counter > 6400 then
            spawnersnsuch.stagedata[resetablethings.stage].music:stop()
            sounds.score:stop()
            sounds.score:play()
            state = "deathscreen"
        end
    end,
    ["deathscreen"] = function()
        if love.keyboard.isDown("x") then
            sounds.score:stop()
            reseteverything()
            stagetransition(1)
            state = "maingame"
        end
    end,
    ["mainmenu"] = function()
        if love.keyboard.isDown("z") then
            reseteverything()
            stagetransition(1)
            state = "maingame"
        end
    end,
}

function love.update()
    updatestates[state]()
end

local bombingbg = love.graphics.newImage("assets/image/bombingbg.png")
local bombingbgtransi = love.graphics.newImage("assets/image/bombingbgtransi.png")

local function rendergamething()

    --bg

    love.graphics.draw(spawnersnsuch.stagedata[resetablethings.stage].bg[resetablethings.bgcounter])

    love.graphics.setColor(1,1,1)

    if playertable.isbombing then
        if playertable.bombingcounter < 10 or playertable.bombingcounter > 90 then
            love.graphics.draw(bombingbgtransi,0,0)
        else
            love.graphics.draw(bombingbg,0,0)
        end
    end

    --enemies

    for i, v in ipairs(spawnersnsuch.enemylist) do
        love.graphics.draw(imagelist[v.image].image,math.floor(v.x+0.5),math.floor(v.y+0.5),0,1,1,imagelist[v.image].imx/2,imagelist[v.image].imy/2)
    end

    --shot

    for i,v in ipairs(spawnersnsuch.shotlist) do
        love.graphics.rectangle("fill",v.x,v.y,1,1)
        love.graphics.draw(imagelist["shot"].image,math.floor(v.x+0.5),math.floor(v.y+0.5),0,1,1,imagelist["shot"].imx/2,imagelist["shot"].imy/2)
    end

    --player

    love.graphics.draw(imagelist["player"].image, math.floor(playertable.x+0.5), math.floor(playertable.y+0.5), 0,1,1,imagelist["player"].imx/2,imagelist["player"].imy/2)
    
    --bullets
    
    for i, v in ipairs(spawnersnsuch.bulletlist) do
        love.graphics.draw(imagelist[v.image].image,math.floor(v.x+0.5),math.floor(v.y+0.5),0,1,1,imagelist[v.image].imx/2,imagelist[v.image].imy/2)
    end

    --items

    for i, v in ipairs(spawnersnsuch.itemlist) do
        love.graphics.draw(imagelist[v.image].image,math.floor(v.x+0.5),math.floor(v.y+0.5),0,1,1,imagelist[v.image].imx/2,imagelist[v.image].imy/2)
    end

    --hitbox

    if love.keyboard.isDown("lshift") then
        love.graphics.draw(hitbox,math.floor(playertable.x+0.5)-5,math.floor(playertable.y+0.5)-5)
    end


    --other overlays

    for i, v in ipairs(spawnersnsuch.misclist) do
        love.graphics.draw(imagelist[v.image].image,math.floor(v.x+0.5),math.floor(v.y+0.5),0,1,1,imagelist[v.image].imx/2,imagelist[v.image].imy/2)
    end
end

local imagebrodie = love.graphics.newImage("assets/image/pibbydog.png")

local imagemenu = love.graphics.newImage("assets/image/menuplaceholder.png")



local drawstates = {
    ["maingame"] = function()
        love.graphics.draw(screenbg,0,0)

        --high score
        --love.graphics.print("1234567890", 570,48)

        --score
        love.graphics.print(string.format("%010d", resetablethings.score), 570,95)

        --lifes

        love.graphics.print(resetablethings.counter,500,10)

        local lifetext = ""

        for i=1, playertable.lifes do
            lifetext = lifetext .. "L"
        end

        love.graphics.print(lifetext, 570,176)

        local bombtext = ""

        --bombs
        for i=1, playertable.bombs do
            bombtext = bombtext .. "B"
        end

        --bombs
        love.graphics.print(bombtext, 570,223)

        --power
        love.graphics.print(playertable.shotpower, 570,294)

        --STATS

        love.graphics.setCanvas(sidegamecanvas)
        rendergamething()
        
        love.graphics.setCanvas()

        love.graphics.draw(sidegamecanvas,11,11)


        love.graphics.setColor(1,1,1)

        love.graphics.setFont(fonty)
    end,
    ["deathscreen"] = function()
        love.graphics.draw(imagebrodie,0,0)
        love.graphics.print(string.format("%010d", resetablethings.score), 380,567)
    end,
    ["mainmenu"] = function()
        love.graphics.draw(imagemenu,0,0)
    end,
}

function love.draw()
    drawstates[state]()
end
