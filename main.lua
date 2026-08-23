local player = { --initialize player variables, used for the size, speed, and posiiton of the player
    x = 100,
    y = 100,
    speed = 150,
    width = 48,
    height = 48
}
local GoalPoint = { --keep track of our goal tile size
    width = 50,
    height = 50
}
local tileSize = 50 --tile size for obstacle walls

local levelMap = {  -- where we store all of our levels

    { "################",
        "#..............#",
        "#....A.........#",
        "#..............#",
        "#..............#",
        "#..............#",
        "#...+..=.......#",
        "#..............#",
        "#..............#",
        "#..............#",
        "#..............#",
        "################" },

    { "################",
        "#..............#",
        "#......=.......#",
        "#..............#",
        "#..............#",
        "#.....###......#",
        "#.....#...#....#",
        "#.....###......#",
        "#..............#",
        "#...A........+.#",
        "#..............#",
        "################" },
    {
        "################",
        "#..............#",
        "#...#..#####...#",
        "#...#..#+####..#",
        "#...#..#..###..#",
        "#...#...#.###..#",
        "#...#####.###..#",
        "#........=##...#",
        "#.....#####....#",
        "#..............#",
        "#.....A........#",
        "################" },
    {
        "################",
        "#+.............#",
        "##############.#",
        "#............#.#",
        "#.#####$####.#.#",
        "#.##########.#.#",
        "#.#.......=#.#.#",
        "#.#.########.#.#",
        "#.#..........#.#",
        "#.############.#",
        "#..............#",
        "################"
    },
 {
 "################",
 "#+.............#",
 "#....######....#",
 "#...#......#...#",
 "#...#.#..#.#...#",
 "#...#A.....#...#",
 "#...########...#",
 "#..............#",
 "#...#.#..#.#...#",
 "#....######=...#",
 "#..............#",
 "################"
}
}
local levelText = {
    "What brings you here, Child?",
    "Fear?",
    "You think your fears are what make you.",
    "Im here to tell you you're wrong.",
    "Our deepest fear is not that we are inadequate,",
    "Our deepest fear is that we are powerful beyond measure,",
    "Fear is a powerful thing.",
    "Sometimes fear is an overpowering thing.",
    "But if you can figure out a way \n to harness your fear...",
    "and if you truly were afraid...",
    "You wouldnt be on this journey.",



}

local playerDrawn = false
function love.load()
    startlevel(1)
end

CurrentLevel = 1

function newObstacle(x, y, width, height)
    return {
        x = x,
        y = y,
        width = width,
        height = height
    }
end

function loadLevel(map)
    local list = {}
    local spawnPoint = {}
    local endPoint = {}
    local textPoint = {}
    for row, line in ipairs(map) do
        for col = 1, #line do
            local tile = line:sub(col, col)
            local x = (col - 1) * tileSize
            local y = (row - 1) * tileSize
            if tile == "#" then
                table.insert(list, newObstacle(x, y, tileSize, tileSize))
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
                table.insert(list, newObstacle(x, y, tileSize, tileSize))
            end
        end
    end
    print("Level Parsed")
    return { list, spawnPoint, endPoint, textPoint }
end

function checkCollision(a, b)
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
    startlevel(CurrentLevel)
end

function startlevel(level)
    local map = loadLevel(levelMap[level])
    Walls = map[1]
    GoalPoint = map[3]
    StartPoint = map[2]
    TextPoint = map[4]
    player.width = 0
    player.height = 0
    FreezePlayer = true
    BeginDrawingLevel = true
end

DrawText = true
function love.draw()
    love.graphics.setColor(1, 1, 1) -- white for the player
    if not playerDrawn then
        love.graphics.rectangle("fill", StartPoint.x, StartPoint.y, player.width, player.height)
        player.x = StartPoint.x
        player.y = StartPoint.y
        playerDrawn = true
    end

    love.graphics.rectangle("fill", player.x, player.y, player.width, player.height)
    love.graphics.setColor(.1, .3, .1)
    love.graphics.rectangle("fill", GoalPoint.x, GoalPoint.y, GoalPoint.width, GoalPoint.height)
    love.graphics.setColor(0.2, 0.2, 0.2) -- dark grey for Walls
    if playerDrawn then
        for _, obstacle in ipairs(Walls) do
            love.graphics.rectangle("fill", obstacle.x, obstacle.y, obstacle.width, obstacle.height)
        end
        if DrawText then
            love.graphics.setColor(.5, .5, .5)
            love.graphics.print(levelText[CurrentLevel], TextPoint.x, TextPoint.y, 0, 1.1, 1.1)
        end
    end
end

function love.update(dt)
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
    if not blockedY then
        player.y = player.y + dy
    end
    if checkGoal(player, GoalPoint) then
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

FreezePlayer = false
