require"spritesLoad"

require"maps/map"
require"maps/map2"

function love.load()
	love.graphics.setBackgroundColor(0.1, 0.1, 0.2)
	
	local level = 1
	
	if level == 1 then
		mapSettings = mapSettingsMap1
	elseif level == 2 then
		mapSettings = mapSettingsMap2
	end
	
	world = {
			cellWidth = 64,    -- Ширина ячейки в пикселях (в изометрической проекции)
			cellHeight = 32,    -- Высота ячейки в пикселях
			rows = mapSettings.rows,          -- Количество строк
			cols = mapSettings.cols,           -- Количество столбцов
			mapObjects = mapSettings.mapObjects,
			mapCollisions = mapSettings.mapCollisions,
			objects = {}
		}

    offsetX = love.graphics.getWidth() / 2
    offsetY = 70
    
    hoverCol, hoverRow = nil, nil
	
	camera = {x = 0, y = 0, scale = 1}

end

function love.update(dt)
    local mouseX, mouseY = love.mouse.getPosition()
    
    hoverCol, hoverRow = screenToIso(mouseX, mouseY)
	
	local moveSpeed = 300 * dt / camera.scale
	if love.keyboard.isDown('w') then camera.y = camera.y + moveSpeed end
	if love.keyboard.isDown('s') then camera.y = camera.y - moveSpeed end
	if love.keyboard.isDown('a') then camera.x = camera.x + moveSpeed end
	if love.keyboard.isDown('d') then camera.x = camera.x - moveSpeed end
	
	
	for col = 1, world.cols do
		for row = 1, world.rows do
			if world.mapObjects[col][row] == 1 then
				AddObjects(col,row,Tree)
			end
		end
	end
	
	sortObjectsByY()
end

function love.draw()
	love.graphics.push()
	love.graphics.translate(love.graphics.getWidth()/2, love.graphics.getHeight()/2)
	love.graphics.scale(camera.scale)
	love.graphics.translate(-love.graphics.getWidth()/2 + camera.x, -love.graphics.getHeight()/2 + camera.y)
	
    -- Рисуем сетку
    for row = 0, world.rows-1 do
        for col = 0, world.cols-1 do
            local x, y = isoToScreen(col, row)
            drawIsoCell(x, y, world.cellWidth, world.cellHeight)
        end
    end
	
	for row = 0, world.rows-1 do
        for col = 0, world.cols-1 do
			if col == hoverCol and row == hoverRow then
				local x,y = isoToScreen(col,row)
				local xSprite = x - world.cellWidth/2
				local ySprite = y - world.cellHeight/2
                love.graphics.draw(TileOn, xSprite,ySprite)
            end
        end
    end
	
	for i, obj in ipairs(world.objects) do
        love.graphics.draw(obj.image, obj.x, obj.y)
    end
	
	love.graphics.pop()
	
	if hoverCol and hoverRow then
        love.graphics.setColor(1,1,1)
        love.graphics.print("Col: " .. hoverCol .. ", Row: " .. hoverRow, 10, 10)
    end
end

-- Функция для рисования изометрической ячейки
function drawIsoCell(x, y, width, height)	
    local xSprite = x - width/2
	local ySprite = y - height/2
    love.graphics.setColor(1, 1, 1)
	love.graphics.draw(Grass, xSprite, ySprite)
end

-- Преобразование изометрических координат в экранные
function isoToScreen(col, row)
    local x = offsetX + (col - row) * (world.cellWidth / 2)
    local y = offsetY + (col + row) * (world.cellHeight / 2)
    return x, y
end

-- Преобразование экранных координат в изометрические
function screenToIso(x, y)
    local screenCenterX = love.graphics.getWidth() / 2
    local screenCenterY = love.graphics.getHeight() / 2
    
    x = (x - screenCenterX) / camera.scale + screenCenterX - camera.x
    y = (y - screenCenterY) / camera.scale + screenCenterY - camera.y
    
    x = x - offsetX
    y = y - offsetY
    
    local col = (x / (world.cellWidth / 2) + y / (world.cellHeight / 2)) / 2
    local row = (y / (world.cellHeight / 2) - x / (world.cellWidth / 2)) / 2
    
    col = math.floor(col + 0.5)
    row = math.floor(row + 0.5)
    
    if col >= 0 and col < world.cols and row >= 0 and row < world.rows then
        return col, row
    else
        return nil, nil
    end
end

function love.wheelmoved(x, y)
    camera.scale = math.max(0.5, math.min(7, camera.scale + y * 0.1))
end

function AddObjects(col, row, object)
    local x, y = isoToScreen(col, row)
    local xSprite = x - object:getWidth()/2
    local ySprite = y - object:getHeight() - world.cellHeight/2
    table.insert(world.objects, {
        image = object,
        x = xSprite,
        y = ySprite,
        sortY = y
    })
end

function sortObjectsByY()
    table.sort(world.objects, function(a, b)
        return a.sortY < b.sortY
    end)
end