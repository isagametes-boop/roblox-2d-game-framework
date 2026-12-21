--!strict
local Sprite = require(script.Parent.Sprite)

return function(label: ImageLabel, cell: number, columns: number, width: number, height: number)
    local x, y = Sprite.offset(cell, columns, width, height)
    label.ImageRectSize = Vector2.new(width, height)
    label.ImageRectOffset = Vector2.new(x, y)
end
