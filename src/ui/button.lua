-- a simple button
local Theme = require("src.ui.theme")

local Button = {}
Button.__index = Button

local STYLES = {
    primary = { fill = "primary", text = "bg" },
    secondary = { fill = "surfaceHi", text = "text" },
    danger = { fill = "danger", text = "text" },
}

function Button.new(opts)
    local self = setmetatable({}, Button)

    self.x = assert(opts.x, "Button needs an x")
    self.y = assert(opts.y, "Button needs a y")
    self.w = assert(opts.w, "Button needs a width")
    self.h = assert(opts.h, "Button needs a height")
    self.label = opts.label or ""
    self.onPress = opts.onPress
    self.style = opts.style or "primary"
    self.radius = opts.radius or math.min(18, self.h / 2)
    self.enabled = opts.enabled ~= false
    self.hovered = false
    self.pressed = false

    return self
end

function Button:contains(x, y)
    return x >= self.x and x <= self.x + self.w
        and y >= self.y and y <= self.y + self.h
end

function Button:pointerpressed(x, y, button)
    if not self.enabled then return false end
    if (button == nil or button == 1) and self:contains(x, y) then
        self.pressed = true
        return true
    end
    return false
end

function Button:pointerreleased(x, y, button)
    if not self.pressed then return false end
    self.pressed = false

    if (button == nil or button == 1) and self:contains(x, y) then
        if self.onPress then
            self.onPress(self)
        end
        return true
    end
    return false
end

function Button:pointermoved(x, y)
    self.hovered = self.enabled and self:contains(x, y)
end

function Button:draw()
    local style = STYLES[self.style] or STYLES.primary
    local fill = Theme.colors[style.fill]
    local r, g, b, a = fill[1], fill[2], fill[3], fill[4] or 1

    if self.pressed then
        r, g, b = r * 0.84, g * 0.84, b * 0.84
    elseif self.hovered then
        r = math.min(1, r + 0.06)
        g = math.min(1, g + 0.06)
        b = math.min(1, b + 0.06)
    end

    if not self.enabled then
        r, g, b, a = r * 0.5, g * 0.5, b * 0.5, a * 0.6
    end

    love.graphics.setColor(r, g, b, a)
    love.graphics.rectangle("fill", self.x, self.y, self.w, self.h, self.radius, self.radius)

    local font = Theme.fonts.button
    love.graphics.setColor(Theme.colors[style.text])
    love.graphics.setFont(font)
    love.graphics.printf(self.label, self.x, self.y + (self.h - font:getHeight()) / 2, self.w, "center")
end

return Button
