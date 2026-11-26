-- color palette table and loading the font - LOVE's default font is used if
-- there is no custom font in assets/fonts/
local Theme = {}

Theme.colors = {
    bg        = { 0.043, 0.059, 0.102 },
    surface   = { 0.094, 0.125, 0.188 },
    surfaceHi = { 0.133, 0.173, 0.247 },
    primary   = { 0.980, 0.753, 0.290 },
    accent    = { 0.200, 0.700, 0.600 },
    text      = { 0.949, 0.961, 0.980 },
    muted     = { 0.596, 0.647, 0.749 },
    danger    = { 0.902, 0.353, 0.400 },
}

Theme.fonts = {}

local FONT_REGULAR = "assets/fonts/Inter-Regular.ttf"
local FONT_BOLD = "assets/fonts/Inter-Bold.ttf"

local function loadFont(size, weight)
    local path = weight == "bold" and FONT_BOLD or FONT_REGULAR
    if love.filesystem.getInfo(path) then
        return love.graphics.newFont(path, size)
    end
    return love.graphics.newFont(size)
end

function Theme.load()
    Theme.fonts.display = loadFont(84, "bold")
    Theme.fonts.title = loadFont(56, "bold")
    Theme.fonts.heading = loadFont(36, "bold")
    Theme.fonts.body = loadFont(28)
    Theme.fonts.button = loadFont(32, "bold")
    Theme.fonts.small = loadFont(22)
end

function Theme.color(name, alpha)
    local c = Theme.colors[name] or Theme.colors.text
    love.graphics.setColor(c[1], c[2], c[3], alpha or c[4] or 1)
end

return Theme
