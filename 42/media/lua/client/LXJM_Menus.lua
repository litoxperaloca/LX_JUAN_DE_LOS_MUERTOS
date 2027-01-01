--[[
    LX_JUAN_DE_LOS_MUERTOS - todo lo que se le puede pedir a Juan, en una sola lista que usan el menu circular y los de
    clic derecho. Cada accion es { text, detail, icon, off, run, menu }, como en TaxiDriver: off es el motivo por el que
    no se puede ahora, menu arma las acciones de adentro.

    El circular es el de TaxiDriver, uno propio por jugador. Se entra desde el de gestos (Q, o cruceta abajo), desde el
    del vehiculo si la van esta en la calle (V, o cruceta arriba), o con una tecla (F8, se cambia en las opciones).
]]

require "LXJM_Core"
if not LXJM then return end
require "LXJM_Jobs"
require "LXJM_Pay"
require "LXJM_Hud"
require "TimedActions/ISWalkToTimedAction"

local Actions, Wheel, Menus = {}, LXTD.Wheel:derive("LXJM_Wheel"), {}
LXJM.Actions, LXJM.Wheel, LXJM.Menus = Actions, Wheel, Menus

local Jobs, Voice, text = LXJM.Jobs, LXJM.Voice, LXJM.text
local TITLE = "Juan de los Muertos"

-- ---------------------------------------------------------------- acciones

-- Camina hasta una radio del mundo y llama desde ahi.
function Actions.walkAndCall(player, radio, square)
    local function call()
        local problem = LXTD.radioProblem(radio)
        if problem then Voice.say(player, LXTD.text(problem)) else Jobs.call(player, radio) end
    end
    local dx = math.abs(square:getX() + 0.5 - player:getX())
    local dy = math.abs(square:getY() + 0.5 - player:getY())
    if dx <= 1.6 and dy <= 1.6 and player:getSquare():canReachTo(square) then return call() end
    local target = AdjacentFreeTileFinder.Find(square, player)
    if not target then return Voice.say(player, LXTD.text("radio_far")) end
    local walk = ISWalkToTimedAction:new(player, target)
    walk:setOnComplete(call)
    ISTimedActionQueue.clear(player)
    ISTimedActionQueue.add(walk)
end

-- Sin radio (nil), o con una que no anda, queda apagada con el motivo. Con square, la radio esta en el mundo.
function Actions.call(player, radio, square)
    local ok, reason = Jobs.canCall(player)
    local problem = radio and LXTD.radioProblem(radio)
    return {
        text = text("menu_call"), detail = LXJM.rate(), icon = "jm_call",
        off = not ok and reason or not radio and text("radio_none") or problem and LXTD.text(problem) or nil,
        run = function()
            if square then Actions.walkAndCall(player, radio, square) else Jobs.call(player, radio) end
        end,
    }
end

function Actions.cancel(player)
    local job = Jobs.mine(player)
    return {
        text = text("menu_cancel"), icon = "jm_cancel", run = function() Jobs.cancel(job) end,
        off = not job and text("nobody_called") or job.state ~= "coming" and text("already_here") or nil,
    }
end

-- El trabajo que puede pagar o, si no puede ahora, el motivo.
local function toPay(player)
    local job = Jobs.payable(player)
    if job then return job end
    job = Jobs.mine(player)
    if not job then return nil, text("nobody_called") end
    return job, text(job.state == "billing" and job.asked and "get_closer" or "nothing_due")
end

function Actions.pay(player)
    local job, off = toPay(player)
    return {
        text = text("menu_pay"), detail = not off and text("hud_patience", tostring(Jobs.due(job)), tostring(Jobs.patience(job))) or nil,
        icon = "jm_pay", off = off, run = function() LXJM.Pay.open(player, job) end,
    }
end

function Actions.refuse(player)
    local job, off = toPay(player)
    return {
        text = text("menu_refuse"), icon = "jm_refuse", off = off,
        menu = function()
            return {
                { text = text("refuse_yes"), detail = text("refuse_warn"), icon = "jm_refuse", run = function() Jobs.refuse(job) end },
                { text = text("refuse_no"), icon = "jm_cancel", run = function() end },
            }
        end,
    }
end

-- Mostrarlo u ocultarlo, y donde.
function Actions.hud(player)
    return {
        text = text("menu_hud"), icon = "jm_hud",
        menu = function()
            local shown, now = LXJM.Hud.shown(player), LXJM.Hud.place(player)
            local list = { { text = text(shown and "hud_hide" or "hud_show"), icon = "jm_hud", run = function() LXJM.Hud.toggle(player) end } }
            for _, place in ipairs(LXJM.Hud.PLACES) do
                list[#list + 1] = {
                    text = text("place_" .. place), icon = "jm_hud", off = place == now and text("place_now") or nil,
                    run = function() LXJM.Hud.move(player, place) end,
                }
            end
            return list
        end,
    }
end

-- El menu entero, siempre con las mismas cinco en el mismo lugar.
function Actions.root(player)
    local radio, square = nil, nil
    if not player:getVehicle() then radio, square = LXTD.findRadio(player) end
    return { Actions.call(player, radio, square), Actions.pay(player), Actions.cancel(player), Actions.hud(player), Actions.refuse(player) }
end

-- ---------------------------------------------------------------- menu circular

local wheels = {}

function Wheel.open(player)
    local num = player:getPlayerNum()
    local wheel = wheels[num]
    local radius = math.min(200, math.floor(getPlayerScreenHeight(num) / 2) - 4) -- con tres o cuatro jugadores no entra el de siempre
    if not wheel or wheel.radius ~= radius then
        if wheel and wheel:isReallyVisible() then wheel:undisplay() end
        wheel = Wheel:new(0, 0, radius / 2, radius, num)
        wheel.radius = radius
        wheel:initialise()
        wheel:instantiate()
        wheels[num] = wheel
    end
    local vanilla = getPlayerRadialMenu(num)
    if vanilla and vanilla:isReallyVisible() then vanilla:undisplay() end
    wheel.player, wheel.stack = player, { function() return Actions.root(player) end }
    wheel:refill()
    wheel:center()
    wheel:addToUIManager()
    if JoypadState.players[num + 1] then
        setJoypadFocus(num, wheel)
        player:setJoypadIgnoreAimUntilCentered(true)
    end
end

function Wheel.visible(player)
    local wheel = wheels[player:getPlayerNum()]
    return wheel ~= nil and wheel:isReallyVisible()
end

-- El mouse tambien sirve con el mando conectado (solo el jugador 1 tiene mouse), y el clic derecho vuelve.
function Wheel:onMouseDown(x, y)
    if self.joyfocus and self.playerNum ~= 0 then return end
    local index = self.javaObject:getSliceIndexFromMouse(x, y) + 1
    if index > 0 then self:pick(index) else self:undisplay() end
end

function Wheel:onRightMouseDown()
    self:back()
    return true
end

local function face() return getTexture("media/ui/LXTD/jm_juan.png") end

-- El de gestos: solo en el primer nivel.
local fillMenu = ISEmoteRadialMenu.fillMenu
function ISEmoteRadialMenu:fillMenu(submenu, ...)
    fillMenu(self, submenu, ...)
    if submenu or not LXTD.javaLoaded() then return end
    getPlayerRadialMenu(self.playerNum):addSlice(TITLE, face(), Wheel.open, self.character)
end

local showRadialMenu = ISVehicleMenu.showRadialMenu
function ISVehicleMenu.showRadialMenu(player, ...)
    showRadialMenu(player, ...)
    local here = false
    for _, job in ipairs(Jobs.list) do here = here or job.vehicle ~= nil end
    if not player or not here then return end
    local menu = getPlayerRadialMenu(player:getPlayerNum())
    if menu and menu:isReallyVisible() then menu:addSlice(TITLE, face(), Wheel.open, player) end
end

LXTD.Keys.add("juan", text("name"), LXJM.cfg)

Events.OnKeyPressed.Add(function(key)
    if not Jobs.ready or getGameSpeed() == 0 or not LXTD.Keys.pressed("juan", key) then return end
    local player = getSpecificPlayer(0)
    if not player or player:isDead() then return end
    if Wheel.visible(player) then wheels[0]:undisplay() else Wheel.open(player) end
end)
Events.OnGameStart.Add(function() wheels = {} end)

-- ---------------------------------------------------------------- clic derecho

local function run(action) action.run() end

-- Agrega una accion, con las de adentro como submenu.
local function add(context, action)
    local option = context:addOption(action.detail and action.text .. " (" .. action.detail .. ")" or action.text, action, not action.menu and run or nil)
    if action.off then
        option.notAvailable = true
        option.onSelect = nil
        local tip = ISInventoryPaneContextMenu.addToolTip()
        tip.description = action.off
        option.toolTip = tip
    elseif action.menu then
        local sub = ISContextMenu:getNew(context)
        context:addSubMenu(option, sub)
        for _, inner in ipairs(action.menu()) do add(sub, inner) end
    end
    return option
end

-- Llamarlo o, si ya viene, ver cuanto falta y cancelar.
local function addCall(context, player, radio, square)
    local job = Jobs.mine(player)
    if not job or job.state ~= "coming" then return add(context, Actions.call(player, radio, square)) end
    context:addOption(text("menu_coming", Jobs.left(job)), nil, nil).notAvailable = true
    add(context, Actions.cancel(player))
end

local function addJuan(context, player)
    add(context, { text = TITLE, menu = function() return { Actions.pay(player), Actions.refuse(player), Actions.hud(player) } end })
end

Events.OnFillInventoryObjectContextMenu.Add(function(num, context, items)
    local player = getSpecificPlayer(num)
    if not player or player:isDead() then return end
    local radios = {}
    for _, item in ipairs(ISInventoryPane.getActualItems(items)) do
        if LXTD.isRadio(item) then radios[#radios + 1] = item end
    end
    if #radios > 0 then addCall(context, player, LXTD.bestRadio(radios)) end
end)

-- La radio que hay donde se hizo clic, apoyada o tirada en el piso, y su tile.
local function radioAt(worldobjects)
    local radios, squares, seen = {}, {}, {}
    for _, clicked in ipairs(worldobjects) do
        local square = clicked:getSquare()
        if square and not seen[square] then
            seen[square] = true
            local objects = square:getObjects()
            for i = 0, objects:size() - 1 do
                local object = objects:get(i)
                if instanceof(object, "IsoWorldInventoryObject") then object = object:getItem() end
                if LXTD.isRadio(object) then
                    radios[#radios + 1] = object
                    squares[object] = square
                end
            end
        end
    end
    local radio = LXTD.bestRadio(radios)
    if radio then return radio, squares[radio] end
end

Events.OnFillWorldObjectContextMenu.Add(function(num, context, worldobjects, test)
    local player = getSpecificPlayer(num)
    if not player or player:isDead() or player:getVehicle() then return end
    local radio, square = radioAt(worldobjects)
    local owes = Jobs.payable(player) ~= nil
    if not radio and not owes then return end
    if test then return ISWorldObjectContextMenu.setTest() end
    if owes then addJuan(context, player) end
    if radio then addCall(context, player, radio, square) end
end)

return Menus
