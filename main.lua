local IsInMenu
local IsInStorySelect
local CurrentStory

local player = { --initialize player variables, used for the size, speed, and posiiton of the player
    x = 100,
    y = 100,
    speed = 165,
    width = 48,
    height = 48,
    fill = "fill"
}

local tileSize = 50 --tile size for obstacle walls


local playerDrawn = false
function love.load()
    IsInMenu = true
end

function newObstacle(x, y, width, height, type)
    return {
        x = x,
        y = y,
        width = width,
        height = height,
        type = type,
    }
end

function newTrap(x, y, width, height, type, bool)
    local x1 = x + tileSize / 2
    local y1 = y
    local x2 = x
    local y2 = y + tileSize
    local x3 = x + tileSize
    local y3 = y + tileSize
    return {
        x = x,
        y = y,
        x1 = x1,
        y1 = y1,
        x2 = x2,
        y2 = y2,
        x3 = x3,
        y3 = y3,
        width = width,
        height = height,
        type = type,
        activated = bool,
    }
end

local GoalPoint = { --keep track of our goal tile size
    width = 50,
    height = 50
}
function loadLevel(map)
    local wallList = {}
    local spikeList = {}
    local spawnPoint = {}
    local endPoint = {}
    local textPoint = {}
    local buttonList = { nil }
    for row, line in ipairs(map) do
        for col = 1, #line do
            local tile = line:sub(col, col)
            local x = (col - 1) * tileSize
            local y = (row - 1) * tileSize
            if tile == "#" then
                table.insert(wallList, newObstacle(x, y, tileSize, tileSize, "fill"))
            elseif tile == "+" then
                spawnPoint = {
                    x = x,
                    y = y
                }
            elseif tile == "=" then
                endPoint = {
                    x = x,
                    y = y,
                    width = 50,
                    height = 50,
                }
            elseif tile == "A" then
                textPoint = {
                    x = x,
                    y = y
                }
            elseif tile == "$" then
                textPoint = {
                    x = x,
                    y = y
                }
                table.insert(wallList, newObstacle(x, y, tileSize, tileSize, "fill"))
            elseif tile == "|" then
                table.insert(wallList, newObstacle(x, y, tileSize, tileSize, "line"))
            elseif tile == "&" then
                table.insert(wallList, newObstacle(x, y, tileSize, tileSize, "line"))
                textPoint = {
                    x = x,
                    y = y
                }
            elseif tile == "^" then
                table.insert(spikeList, newTrap(x, y, tileSize, tileSize, "fill", true))
            elseif tile == "v" then
                table.insert(spikeList, newTrap(x, y, tileSize, tileSize, "fill", false))
            elseif tile == "o" then
                table.insert(buttonList, {
                    x = x + tileSize/2,
                    y = y + tileSize/2,
                    activated = false,
                    mode = "fill",
                    radius = tileSize / 2
                })
            end
        end
    end
    print("Level Parsed")
    return { wallList, spawnPoint, endPoint, textPoint, spikeList, buttonList }
end

function checkCollision(a, b)
    return a.x < b.x + b.width and
        b.x < a.x + a.width and
        a.y < b.y + b.height and
        b.y < a.y + a.height
end

function checkButton(a, b)
    return a.x < b.x + b.radius and
        b.x < a.x + a.width and
        a.y < b.y + b.radius and
        b.y < a.y + a.height
end

function checkTraps(a, b)
    return a.x < b.x + b.width and
        b.x < a.x + a.width and
        a.y < b.y + b.height and
        b.y < a.y + a.height
end

function checkGoal(a, b)
    return a.x < b.x + tileSize and
        b.x < a.x + a.width and
        a.y < b.y + tileSize and
        b.y < a.y + a.height
end

function nextLevel()
    CurrentLevel = CurrentLevel + 1
    startLevel()
end

local chunk

function startStory(story)
    local loaded, err = love.filesystem.load("stories/" .. story .. ".lua")
    if not loaded then
        print("Failed to load story '" .. story .. "': " .. tostring(err))
        IsInLevelSelect = false
        return
    end
    chunk = loaded
    CurrentLevel = 1
    if CurrentStory == "Emptiness" then
        player.fill = "line"
    end
    startLevel()
end

local Spikes = {}
local Walls = {}
local levelText = ""
local StartPoint = {}
local TextPoint = {}
local buttonList = {}

function startLevel()
    local w = chunk()
    if w.levelMap[CurrentLevel] ~= nil then
        local map = loadLevel(w.levelMap[CurrentLevel])
        Spikes = map[5]
        Walls = map[1]
        GoalPoint = map[3]
        StartPoint = map[2]
        TextPoint = map[4]
        buttonList = map[6]
        levelText = w.levelText
        player.width = 0
        player.height = 0
        FreezePlayer = true
        BeginDrawingLevel = true
        IsInMenu = false
        print("Spikes loaded:", #Spikes)
    else
        IsInMenu = true
        IsInStorySelect = true
        FreezePlayer = true
        CurrentStory = nil
    end
end

function resetLevel()
    FreezePlayer = true
    BeginDrawingLevel = true
    IsInMenu = false
    player.width = 0
    player.height = 0
    player.x = StartPoint.x
    player.y = StartPoint.y
end

function switchTraps()
    for _, spike in ipairs(Spikes) do
        spike.activated = not spike.activated
    end
end

DrawText = true
function love.draw()
    if not IsInMenu then
        drawGame()
    else
        drawMenu()
    end
end

function drawGame()
    love.graphics.setColor(1, 1, 1) -- white for the player
    if not playerDrawn then
        love.graphics.rectangle(player.fill, StartPoint.x, StartPoint.y, player.width, player.height)
        player.x = StartPoint.x
        player.y = StartPoint.y
        playerDrawn = true
    end

    love.graphics.setColor(.1, .3, .1)
    love.graphics.rectangle("fill", GoalPoint.x, GoalPoint.y, GoalPoint.width, GoalPoint.height)
    -- print(tostring(GoalPoint.height) .. tostring(GoalPoint.width))
    love.graphics.setColor(0.2, 0.2, 0.2) -- dark grey for Walls
    if playerDrawn then
        for _, obstacle in ipairs(Walls) do
            love.graphics.rectangle(obstacle.type, obstacle.x, obstacle.y, obstacle.width, obstacle.height)
        end
        love.graphics.setColor(0.4, 0.1, 0.1)
        for _, spike in ipairs(Spikes) do
            if spike.activated then
                love.graphics.polygon(spike.type, spike.x1, spike.y1, spike.x2, spike.y2, spike.x3, spike.y3)
            end
        end
        if DrawText then
            love.graphics.setColor(.5, .5, .5)
            love.graphics.print(levelText[CurrentLevel], TextPoint.x, TextPoint.y, 0, 1.1, 1.1)
        end
        if buttonList ~= nil then
            for _, button in ipairs(buttonList) do
                love.graphics.setColor(0.2, 0.2, 0.4)
                love.graphics.circle(button.mode, button.x, button.y, tileSize / 2) --button
            end
        end
        love.graphics.setColor(1, 1, 1) -- white for the player

        love.graphics.rectangle(player.fill, player.x, player.y, player.width, player.height)
    end
end

FreezePlayer = false


local windowHeight = love.graphics.getHeight()
local windowWidth = love.graphics.getWidth()
local startButton = {
    x = windowWidth / 2,
    y = windowHeight / 2
}
function drawMenu()
    if IsInMenu and not IsInStorySelect then
        love.graphics.rectangle("line", startButton.x, startButton.y, 150, 75)
        love.graphics.print("Begin", startButton.x + 20, startButton.y + 25, 0, 2, 2)
    end
    if IsInStorySelect then
        drawStorySelect()
    end
end

local storyLayout = {

    "................",
    ".$....$....$....",
    "................",
    "................",
    "................",
    ".$....$....$....",
    "................",
    "................",
    "................",
    ".$....$....$....",


}
local storyNames = {
    "Fear",
    "Emptiness",
    "Loss",
    "Solitude",
    -- "coming \nsoon",
    -- "coming \nsoon",
    --  "coming \nsoon",
    -- "coming \nsoon",

}
function storyBuilder(text, x, y)
    return {
        text = text,
        x = x,
        y = y,
    }
end

local stories = {}
local names = {}
local storyLayoutBuilt = false

function buildStorySelect()
    stories = {}
    local storyC = 0
    for row, line in ipairs(storyLayout) do
        for col = 1, #line do
            local tile = line:sub(col, col)
            local x = (col - 1) * tileSize
            local y = (row - 1) * tileSize
            if tile == "$" then
                storyC = storyC + 1
                table.insert(stories, newObstacle(x, y, tileSize * 3, tileSize * 3))
                table.insert(names, storyBuilder(storyNames[storyC], x, y))
            end
            if storyC == #storyNames then
                break
            end
        end
    end
    storyLayoutBuilt = true
end

function drawStorySelect()
    if not storyLayoutBuilt then
        buildStorySelect()
    end
    local size
    love.graphics.setColor(.8, .8, 1)
    for _, story in ipairs(stories) do
        love.graphics.rectangle("fill", story.x, story.y, story.width, story.height)
        size = story.width
    end

    for _, name in ipairs(names) do
        love.graphics.setColor(.5, .5, .5)
        love.graphics.print(name.text, name.x, name.y + size / 3, 0, 2.4, 2.4)
    end
end

function HoveringOverStory(mx, my)
    for _, name in ipairs(names) do
        if mx > name.x and mx < name.x + 150 and my > name.y and my < name.y + 150 then
            return {
                bool = true,
                name = tostring(name.text)
            }
        end
    end
    return {
        bool = false,
        name = nil
    }
end

function love.update(dt)
    if IsInMenu then
        local mouseX = love.mouse.getX()
        local mouseY = love.mouse.getY()
        if not IsInStorySelect then
            if mouseX > startButton.x and mouseX < startButton.x + 150 and mouseY > startButton.y and mouseY < startButton.y + 75 then
                if love.mouse.isDown(1) then
                    print("Begin Clicked")
                    IsInStorySelect = true
                end
            end
        end
        if IsInStorySelect then
            local hovStory = HoveringOverStory(mouseX, mouseY)

            if hovStory.bool and love.mouse.isDown(1) then
                if hovStory.name ~= "coming soon" then
                    CurrentStory = hovStory.name
                    startStory(CurrentStory)
                end
            end
        end
    end



    if not IsInMenu then
        local dx = 0
        local dy = 0
        if not FreezePlayer then -- make sure we are allowed to move the player
            if love.keyboard.isDown("right") then dx = dx + player.speed * dt end
            if love.keyboard.isDown("left") then dx = dx - player.speed * dt end
            if love.keyboard.isDown("down") then dy = dy + player.speed * dt end
            if love.keyboard.isDown("up") then dy = dy - player.speed * dt end
        end

        local testX = { x = player.x + dx, y = player.y, width = player.width, height = player.height }
        local blockedX = false
        for _, obstacle in ipairs(Walls) do
            if checkCollision(testX, obstacle) then
                blockedX = true
                if dx > 0 then
                    player.x = obstacle.x - player.width
                elseif dx < 0 then
                    player.x = obstacle.x + obstacle.width
                end
                break
            end
        end
        if buttonList ~= nil then
            for _, button in ipairs(buttonList) do
                if not button.activated and checkButton(testX, button) then
                    button.activated = true
                    button.mode = "line"
                    switchTraps()
                    break
                end
            end
        end
        for _, spike in ipairs(Spikes) do
            if checkTraps(testX, spike) and spike.activated then
                resetLevel()
                break
            end
        end
        if not blockedX then
            player.x = player.x + dx
        end

        local testY = { x = player.x, y = player.y + dy, width = player.width, height = player.height }
        local blockedY = false
        for _, obstacle in ipairs(Walls) do
            if checkCollision(testY, obstacle) then
                blockedY = true
                if dy > 0 then
                    player.y = obstacle.y - player.height
                elseif dy < 0 then
                    player.y = obstacle.y + obstacle.height
                end
                break
            end
        end
        for _, spike in ipairs(Spikes) do
            if checkTraps(testY, spike) and spike.activated then
                resetLevel()

                break
            end
        end
          if buttonList ~= nil then
            for _, button in ipairs(buttonList) do
                if not button.activated and checkButton(testY, button) then
                    button.activated = true
                    button.mode = "line"
                    switchTraps()
                    break
                end
            end
        end
        if not blockedY then
            player.y = player.y + dy
        end
        if not FreezePlayer and checkGoal(player, GoalPoint) then
            print("Touched Goal")
            if GoalPoint.width >= 5 and GoalPoint.height >= 5 then
                GoalPoint.width = GoalPoint.width - 200 * dt
                GoalPoint.height = GoalPoint.height - 200 * dt
                player.width = GoalPoint.width
                player.height = GoalPoint.height
                GoalPoint.x = GoalPoint.x + 100 * dt
                GoalPoint.y = GoalPoint.y + 100 * dt
                player.x = GoalPoint.x
                player.y = GoalPoint.y
            else
                print("Moving on")
                playerDrawn = false
                FreezePlayer = true
                GoalPoint.width = tileSize
                GoalPoint.height = tileSize
                nextLevel()
            end
        end

        if BeginDrawingLevel then
            if player.width < 48 and player.height < 48 then
                player.width = player.width + 50 * dt
                player.height = player.height + 50 * dt
                DrawText = false
            end
            if player.width > 48 and player.height > 48 then
                player.width = 48
                player.height = 48
                playerDrawn = true
                print("Player Ready")
                FreezePlayer = false
                BeginDrawingLevel = false
                DrawText = true
            end
        end
    end
end
