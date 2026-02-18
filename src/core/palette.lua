-- 64-color palette: 16 per strain family

local function hex(str)
    str = str:gsub("^#", "")
    local r = tonumber(str:sub(1, 2), 16) / 255
    local g = tonumber(str:sub(3, 4), 16) / 255
    local b = tonumber(str:sub(5, 6), 16) / 255
    return {r, g, b, 1}
end

local Palette = {}

-- Geantrai (Joy): warm gold, green — healthy/restored
Palette.geantrai = {
    lightest    = hex("#FFF8DC"),
    lighter     = hex("#FFE4A0"),
    light       = hex("#FFD700"),
    mid_light   = hex("#DAA520"),
    mid         = hex("#B8860B"),
    mid_dark    = hex("#8B6914"),
    dark        = hex("#6B4E0A"),
    darkest     = hex("#4A3508"),
    green_light = hex("#90EE90"),
    green       = hex("#228B22"),
    green_dark  = hex("#006400"),
    accent1     = hex("#F0E68C"),
    accent2     = hex("#BDB76B"),
    accent3     = hex("#9ACD32"),
    shadow      = hex("#2E2B1A"),
    black       = hex("#1A1708"),
}

-- Goltrai (Sorrow): silver-blue, slate — grief/loss
Palette.goltrai = {
    lightest    = hex("#F0F8FF"),
    lighter     = hex("#D6E8F5"),
    light       = hex("#B0C4DE"),
    mid_light   = hex("#8FAABE"),
    mid         = hex("#708090"),
    mid_dark    = hex("#5A6A7A"),
    dark        = hex("#3D4F5F"),
    darkest     = hex("#2C3A47"),
    blue_light  = hex("#87CEEB"),
    blue        = hex("#4682B4"),
    blue_dark   = hex("#27408B"),
    accent1     = hex("#C0C0C0"),
    accent2     = hex("#A9A9A9"),
    accent3     = hex("#778899"),
    shadow      = hex("#1C2833"),
    black       = hex("#0E1621"),
}

-- Suantrai (Sleep): violet, indigo — rest/threshold
Palette.suantrai = {
    lightest    = hex("#E8D5F5"),
    lighter     = hex("#D8BFD8"),
    light       = hex("#BA55D3"),
    mid_light   = hex("#9B30FF"),
    mid         = hex("#8A2BE2"),
    mid_dark    = hex("#7B1FA2"),
    dark        = hex("#5B0E91"),
    darkest     = hex("#3C0A6B"),
    indigo_light = hex("#9370DB"),
    indigo      = hex("#6A0DAD"),
    indigo_dark = hex("#4B0082"),
    accent1     = hex("#DDA0DD"),
    accent2     = hex("#9966CC"),
    accent3     = hex("#663399"),
    shadow      = hex("#1A0A2E"),
    black       = hex("#0D0517"),
}

-- Blight (Silence): monochromatic gray — corruption
Palette.blight = {
    lightest    = hex("#E8E8E8"),
    lighter     = hex("#D0D0D0"),
    light       = hex("#B8B8B8"),
    mid_light   = hex("#A0A0A0"),
    mid         = hex("#888888"),
    mid_dark    = hex("#707070"),
    dark        = hex("#505050"),
    darkest     = hex("#383838"),
    gray_light  = hex("#C8C8C8"),
    gray        = hex("#909090"),
    gray_dark   = hex("#585858"),
    accent1     = hex("#9E9E9E"),
    accent2     = hex("#787878"),
    accent3     = hex("#606060"),
    shadow      = hex("#282828"),
    black       = hex("#101010"),
}

-- Semantic UI color aliases
Palette.ui = {
    text        = hex("#E8E8E8"),
    text_dim    = hex("#A0A0A0"),
    background  = hex("#0E1621"),
    highlight   = hex("#FFD700"),
    button      = hex("#3D4F5F"),
    button_hover = hex("#5A6A7A"),
    title_gold  = hex("#FFD700"),
    title_silver = hex("#C0C0C0"),
}

function Palette.getColor(strain, name)
    local family = Palette[strain]
    if not family then
        error("Unknown strain: " .. tostring(strain))
    end
    local color = family[name]
    if not color then
        error("Unknown color '" .. tostring(name) .. "' in strain '" .. tostring(strain) .. "'")
    end
    return color
end

return Palette
