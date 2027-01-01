--[[
    LX_JUAN_DE_LOS_MUERTOS - la ventana para pagarle a Juan: la de TaxiDriver con una sola columna, la de tus cosas.
    Lo que se paga va al baul de la van.

    Mando: cruceta para moverse, A uno mas, X todo o nada, LB elige solo lo justo, Y paga, B sale.
    Mouse: clic uno mas, clic derecho uno menos, rueda para bajar, y los botones de abajo.
    Teclado: flechas para moverse y para poner o sacar de a uno, Enter paga, Escape sale.
]]

require "LXJM_Core"
if not LXJM then return end
require "LXJM_Jobs"

local Pay = LXTD.Deal:derive("LXJM_Pay")
LXJM.Pay = Pay

local Jobs, Money, text = LXJM.Jobs, LXTD.Money, LXJM.text
local SMALL, MEDIUM, PAD, ICON = UIFont.Small, UIFont.Medium, 10, 22
local open = {} -- por jugador

local function wide(message) return getTextManager():MeasureStringX(SMALL, message) end
local function tall(font) return getTextManager():getFontHeight(font) end

-- Alto de una fila, de lo de arriba de la lista y de lo de abajo.
local function measures()
    local step = math.max(ICON, tall(SMALL)) + 4
    return step, PAD + tall(MEDIUM) + tall(SMALL) + 12, step * 2 + tall(SMALL) + PAD * 2
end

function Pay.open(player, job)
    if job.state ~= "billing" then return end
    local num = player:getPlayerNum()
    if open[num] then open[num]:close() end
    local sw, sh = getPlayerScreenWidth(num), getPlayerScreenHeight(num)
    -- entre el marcador de arriba y el cartel de abajo
    local step, head, foot = measures()
    local w, h = math.min(440, sw - 16), math.max(head + step * 3 + foot, math.min(480, sh - 230)) -- con cuatro jugadores hay poco alto
    local panel = Pay:new(getPlayerScreenLeft(num) + (sw - w) / 2, getPlayerScreenTop(num) + math.max(4, math.min((sh - h) / 2, sh - 160 - h)), w, h)
    panel.playerNum, panel.player, panel.job = num, player, job
    panel:initialise()
    panel:instantiate()
    panel:load()
    panel:auto()
    panel:addToUIManager()
    open[num] = panel
    if JoypadState.players[num + 1] then setJoypadFocus(num, panel) end
    if num == 0 then panel:setWantKeyEvents(true) end -- el teclado es del jugador 1
    return panel
end

-- Se abre sola si no interrumpe nada: ni apuntando, ni con otra ventana tomando el mando. Devuelve nil si no pudo.
function Pay.offer(player, job)
    local pad = JoypadState.players[player:getPlayerNum() + 1]
    if player:isAiming() or player:getVehicle() or (pad and pad.focus) or not Jobs.canPay(player, job) then return end
    return Pay.open(player, job)
end

function Pay.openFor(job)
    for _, panel in pairs(open) do if panel.job == job then return true end end
    return false
end

function Pay:close()
    if open[self.playerNum] == self then open[self.playerNum] = nil end
    self:removeFromUIManager()
    local pad = JoypadState.players[self.playerNum + 1]
    if pad and pad.focus == self then setJoypadFocus(self.playerNum, nil) end
end

-- ---------------------------------------------------------------- contenido

local function shorten(name, width)
    if wide(name) <= width then return name end
    while #name > 3 and wide(name .. "...") > width do name = string.sub(name, 1, #name - 1) end
    return name .. "..."
end

function Pay:load()
    self.step, self.head, self.foot = measures()
    self.rows = math.max(3, math.floor((self.height - self.head - self.foot) / self.step))
    self.half = self.width - PAD * 2
    self.sides = { { list = Money.wallet(self.player), top = 1, at = 1 }, { list = {}, top = 1, at = 1 } }
    for _, group in ipairs(self.sides[1].list) do
        group.count, group.cost = 0, Money.show(group.value)
        group.label = shorten(group.name, self.half - ICON - 16 - wide(#group.items .. "/" .. #group.items .. "  " .. group.cost .. " "))
    end
    self.side = 1
    self:sum()
end

function Pay:owe()
    self.missing = Jobs.due(self.job) - self.give
    self.total = text("pay_total", Money.show(self.give), tostring(Jobs.due(self.job)))
    if self.missing > 0.05 then
        self.result = text("pay_missing", tostring(math.ceil(self.missing - 0.001)))
    elseif self.missing < -0.95 then
        self.result = text("pay_credit", tostring(math.floor(0.001 - self.missing)))
    else
        self.result = text("pay_even")
    end
end

function Pay:confirm()
    if self.give <= 0 then return end
    local job, amount = self.job, self.give
    local part = job.vehicle and job.vehicle:getPartById("TruckBed")
    local trunk = part and part:getItemContainer()
    for _, group in ipairs(self.sides[1].list) do
        for i = 1, group.count do
            local item = group.items[i]
            local from = item:getContainer()
            if from then
                from:Remove(item)
                from:setDrawDirty(true)
                if trunk then trunk:AddItem(item) end
            end
        end
    end
    self.player:getInventory():setDrawDirty(true)
    self:close()
    Jobs.pay(job, amount)
end

-- ---------------------------------------------------------------- dibujo

local BUTTONS = {
    { key = "pay_ok", pad = "YButton", run = "confirm" }, { key = "pay_auto", pad = "LBumper", run = "auto" },
    { key = "pay_all", pad = "XButton", run = "toggleAll" }, { key = "pay_close", pad = "BButton", run = "close" },
}

function Pay:prerender()
    local now = getTimestampMs()
    if now > (self.checkAt or 0) then
        self.checkAt = now + 500
        if not Jobs.canPay(self.player, self.job) then return self:close() end
        self:owe()
    end
    self:drawRect(0, 0, self.width, self.height, 0.85, 0.05, 0.05, 0.05)
    self:drawRect(0, 0, self.width, 4, 1, 0.86, 0.2, 0.16)
    self:drawText(text("menu_pay"), PAD, PAD, 1, 1, 1, 1, MEDIUM)
    self:drawSide(1)
    local y = self.head + self.rows * self.step + 6
    self:drawText(self.total, PAD, y, 0.85, 0.85, 0.85, 1, SMALL)
    y = y + tall(SMALL) + 2
    local good = self.missing <= 0.05
    self:drawText(self.result, PAD, y, good and 0.5 or 1, good and 1 or 0.6, 0.4, 1, SMALL)
    y = self.height - self.step - 6
    local width = (self.width - PAD * 2) / #BUTTONS
    for i, button in ipairs(BUTTONS) do
        local x = PAD + (i - 1) * width
        local icon = self.joyfocus and Joypad.Texture and Joypad.Texture[button.pad]
        self:drawRect(x + 2, y, width - 4, self.step, 0.5, 0.3, 0.3, 0.3)
        if icon then self:drawTextureScaledAspect(icon, x + 4, y + 2, ICON, ICON, 1, 1, 1, 1) end
        self:drawText(text(button.key), x + (icon and ICON + 7 or 8), y + 2, 1, 1, 1, 1, SMALL)
    end
end

function Pay:onJoypadDirLeft() end
function Pay:onJoypadDirRight() end

local KEYS = {
    [Keyboard.KEY_ESCAPE] = function(self) self:close() end,
    [Keyboard.KEY_RETURN] = function(self) self:confirm() end,
    [Keyboard.KEY_UP] = function(self) self:go(-1) end,
    [Keyboard.KEY_DOWN] = function(self) self:go(1) end,
    [Keyboard.KEY_RIGHT] = function(self) self:change(self:current(), 1) end,
    [Keyboard.KEY_LEFT] = function(self) self:change(self:current(), -1) end,
}

-- El juego pregunta despues de avisar, y para entonces la ventana ya puede estar cerrada: igual es una tecla nuestra.
function Pay:isKeyConsumed(key) return KEYS[key] ~= nil end
function Pay:onKeyRelease(key) if KEYS[key] and open[self.playerNum] == self then KEYS[key](self) end end

function Pay:onMouseDown(x, y)
    if y >= self.height - self.step - 6 then
        local button = BUTTONS[math.floor((x - PAD) / ((self.width - PAD * 2) / #BUTTONS)) + 1]
        if button then self[button.run](self) end
    elseif self:point(x, y) then
        self:change(self:current(), 1)
    end
    return true
end

Events.OnGameStart.Add(function() open = {} end)

return Pay
