-- draws a card, scaled to fit a box
local CardImage = {}
CardImage.__index = CardImage

local cache = {}

function CardImage.new(path)
    local self = setmetatable({}, CardImage)

    self.image = cache[path]
    if not self.image then
        self.image = love.graphics.newImage(path)
        cache[path] = self.image
    end

    self.width = self.image:getWidth()
    self.height = self.image:getHeight()

    return self
end

function CardImage.forCard(suit, rank)
    local path = ("assets/images/triestine/%s_%s.jpg"):format(suit, rank)
    return CardImage.new(path)
end

-- `maxWidth`/`maxHeight` are the box the card must fit inside. The image keeps
-- its aspect ratio, so it is never stretched.
function CardImage:draw(x, y, maxWidth, maxHeight, rotation, alpha)
    maxWidth = maxWidth or self.width
    maxHeight = maxHeight or self.height

    local scale = math.min(maxWidth / self.width, maxHeight / self.height)
    local width = self.width * scale
    local height = self.height * scale

    local r, g, b, a = love.graphics.getColor()

    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.rotate(rotation or 0)
    love.graphics.setColor(1, 1, 1, alpha or 1)
    love.graphics.draw(self.image, -width / 2, -height / 2, 0, scale, scale)
    love.graphics.pop()

    love.graphics.setColor(r, g, b, a)
end

return CardImage
