--[[
    LX_JUAN_DE_LOS_MUERTOS - el marcador: un panel chico que flota en la pantalla de cada jugador mientras hay trabajo.
    Dice en que estan, cuantos zombis llevan y como esta la cuadrilla: un cuadrito por cada uno, verde a pie, gris en la
    van, rojo si cayo. Cada jugador lo mueve o lo oculta desde el menu circular. No tapa clics.
    Los textos se arman dos veces por segundo; dibujarlo es casi gratis.
]]

require "LXJM_Core"
if not LXJM then return end
require "LXTD_Meter"
require "LXJM_Jobs"

local Hud = {}
LXJM.Hud = Hud

local Jobs, text = LXJM.Jobs, LXJM.text
local FONT, PAD, EVERY = UIFont.Small, 8, 0.5
local DOT, GAP, BAR = 7, 3, 3
local panels, clock, showing = {}, 0, false

-- Donde puede estar: lado, y si es arriba. Los margenes dejan libres los botones y los estados del juego.
Hud.PLACES = { "top", "topleft", "topright", "left", "right" }
local PLACES = { top = { 0.5, true }, topleft = { 0, true }, topright = { 1, true }, left = { 0, false }, right = { 1, false } }
local LEFT, RIGHT, BOTTOM = 72, 80, 120

local Panel = ISUIElement:derive("LXJM_HudPanel")

local function wide(message) return getTextManager():MeasureStringX(FONT, message) end

function Panel:setLines(title, detail)
    if title == self.title and detail == self.detail then return end
    self.title, self.detail = title, detail
    self.step = getTextManager():getFontHeight(FONT)
    self:setWidth(math.max(wide(title) + 10 + 4 * (DOT + GAP), wide(detail)) + PAD * 2 + 4)
    self:setHeight(self.step * 2 + 6 + BAR)
end

function Panel:place()
    local num, spot = self.playerNum, PLACES[self.where] or PLACES.top
    local left, top, sw, sh = getPlayerScreenLeft(num), getPlayerScreenTop(num), getPlayerScreenWidth(num), getPlayerScreenHeight(num)
    if spot[1] == 0.5 then self:setX(left + (sw - self.width) / 2) else self:setX(spot[1] == 0 and left + LEFT or left + sw - RIGHT - self.width) end
    if spot[2] then
        self:setY(top + 8 + (self.lift and spot[1] == 0.5 and self.height + 4 or 0))
    else
        self:setY(top + sh - BOTTOM - self.height)
    end
end

function Panel:prerender()
    self:place()
    self:drawRect(0, 0, self.width, self.height, 0.65, 0.05, 0.05, 0.05)
    self:drawRect(0, 0, 4, self.height, 0.95, 0.86, 0.2, 0.16)
    self:drawText(self.title, PAD + 2, 2, 1, 0.42, 0.36, 1, FONT)
    self:drawText(self.detail, PAD + 2, 2 + self.step, 1, 1, 1, 1, FONT)
    local crew = self.crew or {}
    for i, member in ipairs(crew) do
        local x = self.width - PAD - (#crew - i + 1) * (DOT + GAP) + GAP
        if member.killed then
            self:drawRect(x, 7, DOT, DOT, 1, 0.75, 0.12, 0.1)
        elseif member.body then
            self:drawRect(x, 7, DOT, DOT, 1, 0.35, 0.85, 0.3)
        else
            self:drawRect(x, 7, DOT, DOT, 1, 0.5, 0.5, 0.5)
        end
    end
    if self.part then self:drawRect(4, self.height - BAR, (self.width - 4) * self.part, BAR, 1, 0.35, 0.85, 0.3) end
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

local function killed(job) return text("hud_killed", tostring(job.kills)) end

-- Los dos renglones y cuanto va (de 0 a 1), o nil si no hay nada que mostrar.
local function describe(job)
    if job.state == "coming" then
        local far, time = Jobs.left(job)
        return text("hud_coming"), far .. " - " .. time
    elseif job.state == "working" then
        if not job.left then return text("hud_entering"), killed(job), 0 end
        if job.left == 0 then return text("hud_rooms"), killed(job), 1 end
        return text("hud_working"), killed(job) .. " - " .. text("hud_left", tostring(job.left)), job.kills / (job.kills + job.left)
    elseif job.state == "billing" then
        if not job.asked then return text("hud_done"), killed(job) .. " - " .. text("hud_tokens", tostring(Jobs.due(job))), 1 end
        return text("hud_owe"), text("hud_patience", tostring(Jobs.due(job)), tostring(Jobs.patience(job)))
    elseif job.state == "boarding" then
        return text("hud_boarding"), killed(job)
    end
end

-- Cuando se pudrio todo: cuantos quedan en pie.
local function describeFight(quarrel)
    local standing = 0
    for _, member in ipairs(quarrel.side) do if member.body then standing = standing + 1 end end
    return text("hud_fight"), text("hud_standing", tostring(standing))
end

local function places()
    local memory = LXJM.memory()
    memory.hudPlace = memory.hudPlace or {}
    return memory.hudPlace
end

function Hud.place(player) return places()[tostring(player:getPlayerNum())] or "top" end

function Hud.move(player, where)
    places()[tostring(player:getPlayerNum())] = where
    clock = EVERY
end

local function hidden()
    local memory = LXJM.memory()
    memory.noHud = memory.noHud or {}
    return memory.noHud
end

-- Cada jugador lo prende y lo apaga por su cuenta; lo que no toco sigue la opcion del mod.
function Hud.shown(player)
    local own = hidden()[tostring(player:getPlayerNum())]
    if own == nil then return LXJM.cfg.hud end
    return not own
end

function Hud.toggle(player)
    hidden()[tostring(player:getPlayerNum())] = Hud.shown(player)
    clock = EVERY
end

local function update()
    if not Jobs.ready or getGameSpeed() == 0 then return end
    clock = clock + getGameTime():getTimeDelta()
    if clock < EVERY then return end
    clock = 0
    if #Jobs.list == 0 and #Jobs.fights == 0 and not showing then return end
    showing = false
    for num = 0, getNumActivePlayers() - 1 do
        local player = getSpecificPlayer(num)
        local title, detail, part, crew
        if player and not player:isDead() and Hud.shown(player) then
            local job, quarrel = Jobs.view(player), Jobs.fights[1]
            if job then
                title, detail, part = describe(job)
                crew = job.crew
            elseif quarrel then
                title, detail = describeFight(quarrel)
                crew = quarrel.side
            end
        end
        if title then
            local panel = panelOf(num)
            local taxi = LXTD.Trips.riddenBy(player) or LXTD.Trips.ownedBy(player)
            panel.lift = taxi ~= nil and LXTD.Meter.shown(player) -- debajo del taximetro
            panel.where, panel.part, panel.crew = Hud.place(player), part, crew
            panel:setLines(title, detail)
            panel:setVisible(true)
            showing = true
        elseif panels[num] then
            panels[num]:setVisible(false)
        end
    end
end

Events.OnTick.Add(update)
Events.OnGameStart.Add(function()
    for _, panel in pairs(panels) do panel:removeFromUIManager() end
    panels = {}
end)

return Hud
