--[[
    LX_JUAN_DE_LOS_MUERTOS - lo que dice Juan: un cartel abajo en la pantalla de cada jugador, que no tapa clics y se
    va solo, y los gritos de la cuadrilla arriba de sus cabezas.
]]

require "LXJM_Core"
if not LXJM then return end
require "ISUI/ISUIElement"

local Voice = {}
LXJM.Voice = Voice

local FONT, PAD = UIFont.Medium, 10
local panels, pending = {}, {}

local Panel = ISUIElement:derive("LXJM_VoicePanel")

local function wrap(text, width)
    local lines, line = {}, ""
    for word in string.gmatch(text, "%S+") do
        local longer = line == "" and word or line .. " " .. word
        if line ~= "" and getTextManager():MeasureStringX(FONT, longer) > width then
            lines[#lines + 1] = line
            line = word
        else
            line = longer
        end
    end
    lines[#lines + 1] = line
    return lines
end

function Panel:setMessage(text, seconds)
    local screen = getPlayerScreenWidth(self.playerNum)
    self.lines = wrap(text, math.min(560, screen - 60) - PAD * 2)
    self.untilMs = getTimestampMs() + seconds * 1000
    self.step = getTextManager():getFontHeight(FONT) + 2
    local width = getTextManager():MeasureStringX(UIFont.Small, LXJM.text("name"))
    for _, line in ipairs(self.lines) do width = math.max(width, getTextManager():MeasureStringX(FONT, line)) end
    self:setWidth(width + PAD * 2)
    self:setHeight((#self.lines) * self.step + PAD * 2 + 16)
end

function Panel:prerender()
    if getTimestampMs() > self.untilMs then
        self:setVisible(false)
        return
    end
    local num = self.playerNum
    self:setX(getPlayerScreenLeft(num) + (getPlayerScreenWidth(num) - self.width) / 2)
    -- en el lugar del taxista; si ese jugador tambien tiene un taxi, un cartel mas arriba
    self:setY(getPlayerScreenTop(num) + getPlayerScreenHeight(num) - (self.lift and 166 or 72) - self.height)
    self:drawRect(0, 0, self.width, self.height, 0.72, 0.05, 0.05, 0.05)
    self:drawRect(0, 0, 4, self.height, 0.95, 0.86, 0.2, 0.16)
    self:drawText(LXJM.text("name"), PAD, PAD - 4, 1, 0.42, 0.36, 1, UIFont.Small)
    for i, line in ipairs(self.lines) do
        self:drawText(line, PAD, PAD + 14 + (i - 1) * self.step, 1, 1, 1, 1, FONT)
    end
end

local function panelOf(num)
    local panel = panels[num]
    if not panel then
        panel = Panel:new(0, 0, 10, 10)
        panel.playerNum = num
        panel:initialise()
        panel:instantiate()
        panel.javaObject:setConsumeMouseEvents(false)
        panel:addToUIManager()
        panels[num] = panel
    end
    return panel
end

function Voice.say(player, text, seconds)
    if not player then return end
    local panel = panelOf(player:getPlayerNum())
    panel.lift = (LXTD.Trips.ownedBy(player) or LXTD.Trips.riddenBy(player)) ~= nil
    panel:setMessage(text, seconds or 7)
    panel:setVisible(true)
    panel:bringToTop()
end

-- A todos los de la pantalla.
function Voice.tell(text, seconds)
    for _, player in ipairs(LXTD.players()) do Voice.say(player, text, seconds) end
end

-- Un grito arriba de la cabeza. key_1, key_2, ... son las variantes que hay en los textos.
local SHOUTS = { arrive = 4, clean = 6, kill = 5, room = 3, done = 3, fight = 4, sorry = 2, bye = 3 }
function Voice.shout(body, key)
    if not LXJM.cfg.chat or not body or body:isDead() then return end
    body:addLineChatElement(LXJM.text("chat_" .. key .. "_" .. (ZombRand(SHOUTS[key]) + 1)), 1, 0.9, 0.7)
end

-- Llama a fn dentro de unos segundos de juego sin pausa.
function Voice.after(seconds, fn) pending[#pending + 1] = { left = seconds, fn = fn } end

function Voice.update(dt)
    for i = #pending, 1, -1 do
        local item = pending[i]
        item.left = item.left - dt
        if item.left <= 0 then
            table.remove(pending, i)
            item.fn()
        end
    end
end

function Voice.reset()
    for _, panel in pairs(panels) do panel:removeFromUIManager() end
    panels, pending = {}, {}
end

return Voice
