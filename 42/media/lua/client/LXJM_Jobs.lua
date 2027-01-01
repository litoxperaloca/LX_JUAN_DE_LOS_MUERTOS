--[[
    LX_JUAN_DE_LOS_MUERTOS - los trabajos. De fabrica hay una sola cuadrilla para toda la pantalla; con la opcion "una
    cuadrilla por jugador", cada uno puede tener la suya.

    coming    la van viene en camino (lejos es solo un punto que avanza por la ruta; cerca ya es un auto)
    working   bajaron y limpian el edificio desde el que llamaron
    billing   Juan cobra
    boarding  vuelven a la van
    leaving   la van se va vacia
    over      terminado

    Si no pagan, el trabajo termina y empieza una de Jobs.fights: los cuatro contra los jugadores.
]]

require "LXJM_Core"
if not LXJM then return end
require "LXJM_Voice"
require "LXJM_Crew"

local Jobs = { list = {}, fights = {} } -- los trabajos y las peleas en curso
LXJM.Jobs = Jobs

local HORN = "VehicleHornStandard"
local QUIET = 5             -- segundos sin muertos para dar el edificio por limpio
local STUCK = 15            -- segundos sin acercarse al objetivo
local RAN_AWAY = 45         -- tiles entre Juan y el mas cercano de los que deben
local LOST, GIVES_UP = 70, 20
local Voice, Crew, text, cfg = LXJM.Voice, LXJM.Crew, LXJM.text, LXJM.cfg
local say, tell, after, far = Voice.say, Voice.tell, Voice.after, LXTD.far

-- ---------------------------------------------------------------- quien es quien

local function living(num)
    local player = num and getSpecificPlayer(num)
    return player and not player:isDead() and player or nil
end

-- El que llamo o, si murio, otro de la pantalla.
function Jobs.payer(job) return living(job.owner) or LXTD.players()[1] end

local function nearest(x, y)
    local best, who = 1e9, nil
    for _, player in ipairs(LXTD.players()) do
        local d = far(player:getX(), player:getY(), x, y)
        if d < best then best, who = d, player end
    end
    return best, who
end

local function spot(job)
    if job.vehicle then return job.vehicle:getX(), job.vehicle:getY() end
    return job.x, job.y
end

local function ownedBy(num)
    for _, job in ipairs(Jobs.list) do if job.owner == num then return job end end
end

-- El trabajo que ese jugador maneja: el que pidio, el de uno que murio o, con una sola cuadrilla, el que haya.
function Jobs.mine(player)
    local own = ownedBy(player:getPlayerNum())
    if own then return own end
    for _, job in ipairs(Jobs.list) do if Jobs.payer(job) == player then return job end end
    if not cfg.each then return Jobs.list[1] end
end

-- El que ve en el marcador: si no tiene uno propio, el de los demas.
function Jobs.view(player) return Jobs.mine(player) or Jobs.list[1] end

-- Le puede pagar ahora: Juan (o la van) al lado.
function Jobs.canPay(player, job)
    if job.state ~= "billing" or not job.asked or player:isDead() then return false end
    local px, py, boss = player:getX(), player:getY(), Crew.boss(job)
    if boss and far(px, py, boss.body:getX(), boss.body:getY()) < 9 then return true end
    local x, y = spot(job)
    return far(px, py, x, y) < 9
end

-- El que puede pagar ahora, el suyo primero.
function Jobs.payable(player)
    local own = Jobs.mine(player)
    if own and Jobs.canPay(player, own) then return own end
    for _, job in ipairs(Jobs.list) do if Jobs.canPay(player, job) then return job end end
end

-- Lo que dice Juan en un trabajo: al que lo pidio y a los que no tienen otro.
local function inform(job, message, seconds)
    for _, player in ipairs(LXTD.players()) do
        local own = Jobs.mine(player)
        if not own or own == job then say(player, message, seconds) end
    end
end

-- ---------------------------------------------------------------- la cuenta

function Jobs.due(job) return job.bill and math.max(0, math.ceil(job.bill - job.paid - 0.001)) or 0 end

-- Lo que pago de mas queda para la proxima.
local function settle(job)
    local extra = math.floor(job.paid - (job.bill or 0) + 0.001)
    if extra >= 1 then LXJM.memory().credit.all = (LXJM.memory().credit.all or 0) + extra end
    job.paid = 0
end

-- Segundos de paciencia que le quedan.
function Jobs.patience(job) return math.max(0, math.ceil(LXJM.cfg.patience * (1 - job.anger))) end

-- Con una cuadrilla por jugador, el enojo es solo con el que llamo.
local function ban(job)
    LXJM.memory().angry[cfg.each and tostring(job.owner) or "all"] = getGameTime():getWorldAgeHours()
end

-- Horas que le quedan de castigo a ese jugador, o nil.
function Jobs.banned(player)
    local angry, now = LXJM.memory().angry, getGameTime():getWorldAgeHours()
    local since = math.max(angry.all or -1e9, angry[tostring(player:getPlayerNum())] or -1e9)
    local left = since + cfg.ban - now
    return left > 0 and math.ceil(left) or nil
end

-- ---------------------------------------------------------------- detalles de la van

local function honk(job, seconds)
    local emitter = job.vehicle and job.vehicle:getEmitter()
    if not emitter then return end
    local sound = emitter:playSound(HORN) -- el sonido solo: la bocina del juego atrae zombis en 150 tiles
    after(seconds, function() emitter:stopSound(sound) end)
end

local function lights(job)
    local dark = getClimateManager():getDayLightStrength() < 0.45
    if job.vehicle:getHeadlightsOn() ~= dark then job.vehicle:setHeadlightsOn(dark) end
end

local function clearArrow(job)
    if job.arrow and job.arrowPlayer then getWorldMarkers():removePlayerHomingPoint(job.arrowPlayer, job.arrow) end
    job.arrow, job.arrowPlayer = nil, nil
end

local function showArrow(job)
    clearArrow(job)
    local owner = Jobs.payer(job)
    if not owner then return end
    job.arrow = getWorldMarkers():addPlayerHomingPoint(owner, math.floor(job.x), math.floor(job.y), 0.86, 0.2, 0.16, 0.9)
    job.arrowPlayer = owner
end

local function vanScript()
    return getScriptManager():getVehicle(LXJM.VAN) and LXJM.VAN or LXJM.PLAIN_VAN
end

-- Lo justo para seguir si se guarda la partida a mitad del trabajo.
local function remember(job)
    local van = job.vehicle
    if van then van:getModData().LXJM = tostring(job.owner) end
    LXJM.memory().jobs[tostring(job.owner)] = {
        state = job.state, owner = job.owner, x = job.x, y = job.y, street = job.street,
        building = job.building, px = job.place.x, py = job.place.y, pz = job.place.z, vx = van and van:getX(), vy = van and van:getY(),
        kills = job.kills, paid = job.paid, bill = job.bill, dead = Crew.casualties(job),
    }
end

local function setState(job, state)
    job.state, job.clock, job.check = state, 0, 0
    remember(job)
end

-- ---------------------------------------------------------------- terminar

local function close(job)
    clearArrow(job)
    job.state = "over"
    for i = #Jobs.list, 1, -1 do if Jobs.list[i] == job then table.remove(Jobs.list, i) end end
    LXJM.memory().jobs[tostring(job.owner)] = nil
end

-- La van que les queda a los jugadores: con las llaves en el cuerpo de Juan y el baul abierto, o cerrada.
local function abandon(van)
    van:getModData().LXJM = nil
    van:setTrunkLocked(not cfg.loot)
    if not cfg.loot then van:setKeysInIgnition(false) end
end

-- La van se esfuma (o queda, sin duenio) y con ella los que esten a pie.
local function finish(job, keepVan)
    close(job)
    settle(job)
    Crew.collect(job, true)
    if keepVan and job.vehicle then abandon(job.vehicle) end
    lxtd_finish(job.id, keepVan == true)
end

local function leave(job)
    clearArrow(job)
    if not job.vehicle then return finish(job) end
    Crew.collect(job, true)
    if lxtd_goAway(job.id, 300) then setState(job, "leaving") else finish(job) end
end

local function board(job)
    Crew.setMode(job, "board")
    setState(job, "boarding")
end

-- Se quedaron sin nadie: la van queda en la calle.
local function wipedOut(job)
    inform(job, text("all_dead"), 9)
    finish(job, true)
end

-- Se fueron dejandolo solo con el trabajo hecho.
local function walkedOut(job)
    if job.kills > 0 or job.bill then
        ban(job)
        inform(job, text("walked_out"), 9)
    end
    finish(job)
end

-- Devuelve true si ya no hay cuadrilla y el trabajo se cerro.
local function nobodyLeft(job)
    local state = Crew.state(job)
    if state == "ok" then return false end
    if state == "dead" then
        wipedOut(job)
    elseif state == "lost" then
        walkedOut(job)
    else
        inform(job, text("gave_up"), 7)
        leave(job)
    end
    return true
end

-- ---------------------------------------------------------------- llamar

local function nameOf(def) return def:getX() .. "-" .. def:getY() end

-- Devuelve false y el motivo si no se puede llamar.
function Jobs.canCall(player)
    if not LXTD.javaLoaded() then return false, text("no_java") end
    if not LXTD.supported() then return false, text("no_multiplayer") end
    if not Crew.available() then return false, text("no_bandits") end
    local status = lxtd_status()
    if status == "loading" then return false, text("loading") end
    if status ~= "ok" then return false, text("no_streets") end
    local num = player:getPlayerNum()
    for _, quarrel in ipairs(Jobs.fights) do if not cfg.each or quarrel.owner == num then return false, text("fighting") end end
    if not cfg.each and #Jobs.list > 0 or ownedBy(num) then return false, text("busy") end
    local hours = Jobs.banned(player)
    if hours then return false, text("banned", tostring(hours)) end
    if LXTD.inRefuge(player:getX(), player:getY()) then return false, text("refuge") end
    local def = LXJM.buildingOf(player)
    if not def then return false, text("outside") end
    for _, job in ipairs(Jobs.list) do if job.building == nameOf(def) then return false, text("same_building") end end
    return true
end

local function newJob(id, owner, road, place)
    return {
        id = id, owner = owner, x = road.x, y = road.y, street = road.street, place = place, crew = Crew.hire(),
        building = place.building, script = vanScript(), state = "coming", clock = 0, check = 0, kills = 0, paid = 0, anger = 0, quiet = 0, hard = {}, given = {},
    }
end

-- Manda la van a la calle mas cercana a ese lugar. Devuelve el trabajo, o nil y el motivo.
local function order(owner, place)
    local road = lxtd_road(place.x, place.y, LXJM.MAX_ROAD)
    if not road then return nil, text("too_far") end
    local from, to = LXTD.cfg.minDistance, LXTD.cfg.maxDistance
    local id = lxtd_order(road.x, road.y, from, math.max(from, to))
    if not id then return nil, text("no_van") end
    local job = newJob(id, owner, road, place)
    Jobs.list[#Jobs.list + 1] = job
    remember(job)
    return job
end

function Jobs.call(player, radio)
    LXTD.radioSound(radio, player, "RadioButton")
    local ok, reason = Jobs.canCall(player)
    if not ok then return say(player, reason) end
    local job, problem = order(player:getPlayerNum(), {
        x = player:getX(), y = player:getY(), z = player:getZ(), building = nameOf(LXJM.buildingOf(player)),
    })
    say(player, text("greeting"), 4)
    after(3, function()
        if not job then return say(player, problem) end
        if job.state ~= "coming" then return end
        LXTD.radioSound(radio, player, "RadioTalk")
        local message = text("coming", job.street, Jobs.left(job))
        if cfg.price > 0 then message = message .. " " .. text("coming_rate", LXJM.rate()) end
        say(player, message, 11)
        showArrow(job)
    end)
    return job
end

-- Cuanto le falta: distancia y tiempo ya escritos.
function Jobs.left(job)
    local left = lxtd_left(job.id)
    return LXTD.distance(left), LXTD.duration(LXTD.seconds(left, "van"))
end

-- Solo mientras viene.
function Jobs.cancel(job)
    if job.state ~= "coming" then return end
    inform(job, text("cancelled"), 5)
    leave(job)
end

-- ---------------------------------------------------------------- limpiar

-- Los limites del edificio se miran primero: es mas barato que preguntar por el tile de cada zombi.
local function findBuilding(job)
    local place = job.place
    local square = getCell():getGridSquare(math.floor(place.x), math.floor(place.y), math.floor(place.z))
    job.def = square and square:getBuildingDef()
    if job.def then job.x1, job.y1, job.x2, job.y2 = job.def:getX(), job.def:getY(), job.def:getX2(), job.def:getY2() end
    return job.def ~= nil
end

local function inside(job, body)
    local x, y, edge = body:getX(), body:getY(), math.max(1, cfg.street)
    if not job.def or x < job.x1 - edge or x > job.x2 + edge or y < job.y1 - edge or y > job.y2 + edge then return false end
    local square = body:getSquare()
    if not square then return false end
    local def = square:getBuildingDef()
    return def == job.def or cfg.street > 0 and def == nil -- los edificios vecinos no entran en el precio
end

-- Los muertos que quedan, en todos los pisos, y cuantos hay a los que no se puede llegar.
local function scan(job)
    local found, out, list = {}, 0, getCell():getZombieList()
    for i = 0, list:size() - 1 do
        local zombie = list:get(i)
        if not zombie:isDead() and inside(job, zombie) and LXTD.isZombie(zombie) then
            if job.given[zombie] then out = out + 1 else found[#found + 1] = zombie end
        end
    end
    return found, out
end

-- Una habitacion cualquiera para revisar.
local function someRoom(job)
    local rooms = job.def:getRooms()
    if rooms:size() == 0 then return nil end
    for _ = 1, 4 do
        local square = rooms:get(ZombRand(rooms:size())):getFreeSquare()
        if square then return { x = square:getX() + 0.5, y = square:getY() + 0.5, z = square:getZ() } end
    end
end

-- Lo que nadie pudo alcanzar: un tiro que entra por donde puede.
local function snipe(job, zombie)
    if zombie:isDead() then return end -- dos que buscaban al mismo se cansan a la vez
    local gun = Crew.rifle()
    local item = gun and instanceItem(gun.name)
    if not item then return zombie:setHealth(0) end
    local boss = Crew.boss(job)
    if boss then boss.body:getEmitter():playSound(item:getSwingSound()) end
    zombie:setHealth(0.05)
    zombie:Hit(item, getCell():getFakeZombieForHit(), 3, false, 1, false)
end

-- Reparte: cada uno con el mas cercano que no tenga otro. Un piso de diferencia cuesta como 12 tiles.
local function assign(job, targets, dt)
    local present, taken = {}, {}
    for _, zombie in ipairs(targets) do present[zombie] = true end
    for _, member in ipairs(job.crew) do
        if member.target and not present[member.target] then member.target = nil end
        if member.body and member.target then taken[member.target] = (taken[member.target] or 0) + 1 end
    end
    for _, member in ipairs(job.crew) do
        local body = member.body
        if body then
            local bx, by, bz = body:getX(), body:getY(), body:getZ()
            local function cost(zombie) return far(zombie:getX(), zombie:getY(), bx, by) + 12 * math.abs(zombie:getZ() - bz) end
            local target = member.target
            if target then
                local now = cost(target)
                if now < member.best - 1 then member.best, member.since = now, 0 else member.since = member.since + dt end
                if member.since > STUCK then
                    -- no llega: la primera vez se lo deja a otro; despues entra por otro lado y, si no hay forma, le tira
                    -- de lejos o lo deja
                    local tries = (job.hard[target] or 0) + 1
                    job.hard[target], member.since, member.best = tries, 0, 1e9
                    if tries == 1 and #targets > 1 then
                        taken[target], member.target = nil, nil
                    elseif tries > 3 or not Crew.relocate(job, member, target) then
                        if cfg.snipe then snipe(job, target) else job.given[target], member.target = true, nil end
                    end
                end
            end
            if not member.target then
                local best, pick = 1e9, nil
                for _, zombie in ipairs(targets) do
                    local c = job.given[zombie] and 1e9 or cost(zombie) + 25 * (taken[zombie] or 0) + 40 * (job.hard[zombie] or 0)
                    if c < best then best, pick = c, zombie end
                end
                if pick then
                    taken[pick] = (taken[pick] or 0) + 1
                    member.target, member.room, member.best, member.since = pick, nil, 1e9, 0
                end
            end
        end
    end
end

-- Los que no tienen a quien buscar revisan un par de habitaciones.
local function sweep(job)
    local busy = false
    for _, member in ipairs(job.crew) do
        if member.body and not member.target then
            if not member.room and (member.swept or 0) < 2 then
                member.swept = (member.swept or 0) + 1
                member.room = someRoom(job)
            end
            busy = busy or member.room ~= nil
        end
    end
    return busy
end

-- ---------------------------------------------------------------- cobrar

local function present(job)
    local boss = Crew.boss(job)
    job.asked, job.anger, job.warned = true, 0, 0
    -- si ya estaban lejos cuando les canto la cuenta, eso no es escaparse
    job.leash = math.max(RAN_AWAY, boss and nearest(boss.body:getX(), boss.body:getY()) + 25 or 0)
    local due = Jobs.due(job)
    inform(job, text(job.kills == 1 and "bill_one" or "bill", tostring(job.kills), tostring(due)), 10)
    if boss then Voice.shout(boss.body, "done") end
end

local function startBilling(job, message)
    clearArrow(job)
    job.left = nil
    job.bill = LXJM.bill(job.kills)
    local credit = LXJM.memory().credit
    job.paid, credit.all = job.paid + (credit.all or 0), nil
    if message then inform(job, message, 7) end
    if Jobs.due(job) <= 0 then
        inform(job, text(cfg.price > 0 and "paid_credit" or "on_the_house", tostring(job.kills)), 9)
        return board(job)
    end
    job.asked, job.anger, job.warned = false, 0, 0
    local boss = Crew.boss(job)
    Crew.setMode(job, "guard")
    for _, member in ipairs(job.crew) do member.boss = boss end
    if boss then boss.mode, boss.payer = "collect", job.owner end
    setState(job, "billing")
end

-- Entra lo que pagaron.
function Jobs.pay(job, amount)
    if job.state ~= "billing" then return end
    job.paid = job.paid + amount
    local due = Jobs.due(job)
    if due > 0 then
        job.anger, job.warned = job.anger * 0.5, 0
        inform(job, text("paid_part", tostring(due)), 6)
        return remember(job)
    end
    inform(job, text(job.paid - job.bill >= 1 and "paid_extra" or "paid"), 8)
    local boss = Crew.boss(job)
    if boss then Voice.shout(boss.body, "bye") end
    board(job)
end

-- ---------------------------------------------------------------- por las malas

-- Los cuatro contra los jugadores. La van queda como cualquier otra, con el baul cerrado. Esto lo oyen todos: aunque
-- tengan otro trabajo, tambien les van a tirar.
local function fight(job, message)
    ban(job)
    local van, x, y = job.vehicle, spot(job)
    local _, leader = nearest(x, y)
    local side = Crew.turn(job, leader or getSpecificPlayer(0))
    lxtd_finish(job.id, true)
    close(job)
    if #side == 0 then
        if van then van:getModData().LXJM = nil end
        return tell(text("all_dead"), 8)
    end
    if van then
        van:getModData().LXJM = nil
        if van:isEngineRunning() then van:shutOff() end
        van:setKeysInIgnition(false)
        van:setTrunkLocked(true)
    end
    tell(message, 8)
    for _, member in ipairs(side) do Voice.shout(member.body, "fight") end
    Jobs.fights[#Jobs.fights + 1] = { owner = job.owner, vehicle = van, side = side, away = 0, clock = 0 }
end

function Jobs.refuse(job)
    if job.state == "billing" and not job.refused then
        job.refused = 0
        inform(job, text("refused"), 5)
    end
end

-- Les pegaron trabajando. Una se perdona: en un edificio lleno de muertos se escapa un tiro.
local function offended(job)
    if job.sore and job.sore > 0 then return end -- el mismo tiro lo ven varios
    job.sore, job.insults = 3, (job.insults or 0) + 1
    if job.insults > 1 and job.state ~= "leaving" then return fight(job, text("fight_shot")) end
    inform(job, text("careful"), 6)
    local boss = Crew.boss(job)
    if boss then Voice.shout(boss.body, "sorry") end
end

local function occupied(vehicle)
    for _, player in ipairs(LXTD.players()) do if player:getVehicle() == vehicle then return true end end
    return false
end

-- Devuelve true cuando termino la pelea.
local function watch(quarrel, dt)
    local van, fighting, close_, fallen = quarrel.vehicle, false, false, 0
    for _, member in ipairs(quarrel.side) do
        if member.killed then fallen = fallen + 1 end
        if member.body then
            fighting = true
            close_ = close_ or nearest(member.body:getX(), member.body:getY()) < LOST
        end
    end
    local here = van and not van:isRemovedFromWorld()
    if not quarrel.won and (fallen == #quarrel.side or quarrel.side[1].killed) then
        quarrel.won = true
        if here then abandon(van) end
        tell(text(cfg.loot and "juan_dead" or "juan_dead_locked"), 8)
    end
    if fighting then
        quarrel.away = close_ and 0 or quarrel.away + dt
        if quarrel.away < GIVES_UP then return false end
    elseif fallen > 0 then
        return true
    end
    -- se escaparon (o murieron) los jugadores: se suben y se van
    Crew.dismiss(quarrel.side)
    if not quarrel.won and here and not occupied(van) then van:permanentlyRemove() end
    return true
end

-- ---------------------------------------------------------------- cada estado

local step = {}

local function arrive(job)
    clearArrow(job)
    if not findBuilding(job) then -- el que llamo se fue lejos y el edificio ya no esta cargado
        inform(job, text("gave_up"), 7)
        return leave(job)
    end
    Crew.seat(job)
    setState(job, "working")
    honk(job, 0.35)
    after(0.6, function() if job.state == "working" then honk(job, 0.35) end end)
    inform(job, text("here"), 8)
end

local function toVirtual(job)
    job.vehicle, job.check = nil, 0
end

function step.coming(job, dt)
    job.check = job.check + dt
    if not job.vehicle then
        local left = lxtd_advance(job.id, LXTD.pace("van") * dt)
        if job.check > 0.3 then
            job.check = 0
            job.vehicle = lxtd_appear(job.id, job.script, 0)
            if job.vehicle then
                job.vehicle:setTrunkLocked(true)
                Crew.seat(job)
                lights(job)
                return remember(job)
            end
        end
        -- llego a la esquina y no hay nadie (o no hay lugar para la van): espera un rato y se va
        if left <= 0.5 then lxtd_advance(job.id, -12) end
        if job.clock > 400 then
            inform(job, text("gave_up"), 7)
            finish(job)
        end
        return
    end
    local result = lxtd_drive(job.id, LXTD.cruise("van"))
    if result == "gone" then
        toVirtual(job)
        return finish(job)
    end
    -- si salieron a recibirlos a la calle, frena ahi en vez de esquivarlos
    local met = lxtd_left(job.id) < 40 and nearest(job.vehicle:getX(), job.vehicle:getY()) < 7 and job.vehicle:getCurrentAbsoluteSpeedKmHour() < 4
    if result == "arrived" or met then return arrive(job) end
    if result == "blocked" and not (LXTD.cfg.hop and lxtd_hop(job.id)) then
        if lxtd_left(job.id) < 60 then return arrive(job) end
        lxtd_vanish(job.id)
        toVirtual(job)
        lxtd_advance(job.id, 12)
        return
    end
    if lxtd_wantsHorn(job.id) and job.clock > (job.nextHorn or 0) then
        job.nextHorn = job.clock + 4
        honk(job, 0.4)
    end
    if job.check > 0.5 then
        job.check = 0
        remember(job)
        if not lxtd_hasRoom(job.id) then -- el que llamo se fue lejos
            lxtd_vanish(job.id)
            toVirtual(job)
        end
    end
end

-- Quieta con el motor apagado. Devuelve false si la van ya no esta.
local function hold(job)
    if not lxtd_park(job.id) then return false end
    if job.clock > 1.5 and job.vehicle:isEngineRunning() then job.vehicle:shutOff() end
    if not job.vehicle:isTrunkLocked() then job.vehicle:setTrunkLocked(true) end
    return true
end

function step.working(job, dt)
    if not hold(job) then return walkedOut(job) end
    Crew.land(job, dt, "work", Jobs.payer(job))
    job.check = job.check + dt
    if job.check < 1 then return end
    local passed = job.check
    job.check = 0
    if nobodyLeft(job) then return end
    local targets, out = scan(job)
    job.left = #targets
    job.seen = math.max(job.seen or 0, #targets)
    assign(job, targets, passed)
    local boss = Crew.boss(job)
    if #targets > 0 then
        job.quiet = 0
        job.talk = (job.talk or 4) - passed
        if job.talk <= 0 and boss then
            job.talk = 7 + ZombRand(8)
            local on = {}
            for _, member in ipairs(job.crew) do if member.body then on[#on + 1] = member.body end end
            Voice.shout(on[ZombRand(#on) + 1], "clean")
        end
        if cfg.minutes > 0 and job.clock > cfg.minutes * 60 then return startBilling(job, text("too_many", tostring(#targets))) end
    elseif boss then
        job.quiet = job.quiet + passed
        local sweeping = sweep(job)
        if job.quiet >= QUIET and not sweeping or job.quiet > 20 then
            return startBilling(job, out > 0 and text("out_of_reach", tostring(out)) or nil)
        end
    end
    remember(job)
end

function step.billing(job, dt)
    if not hold(job) then return walkedOut(job) end
    if job.refused then
        job.refused = job.refused + dt
        if job.refused > 2 then fight(job, text("fight_debt")) end
        return
    end
    Crew.land(job, dt, "guard", Jobs.payer(job)) -- al retomar una partida guardada vuelven a bajar
    local boss, payer = Crew.boss(job), Jobs.payer(job)
    if nobodyLeft(job) then return end
    if not payer then return board(job) end -- no quedo nadie a quien cobrarle
    if not boss then return end
    if boss.mode ~= "collect" then
        boss.mode, boss.payer = "collect", job.owner
        for _, member in ipairs(job.crew) do member.boss = boss end
    end
    local bx, by = boss.body:getX(), boss.body:getY()
    if not job.asked then
        -- si no llega hasta el (encerrado, en otro piso), le canta la cuenta desde donde este
        local there = far(bx, by, payer:getX(), payer:getY()) < 3.5 and math.abs(boss.body:getZ() - payer:getZ()) < 0.5
        if there or job.clock > 30 then present(job) end
        return
    end
    -- se abre sola una vez, en cuanto el que llamo tenga las manos libres
    if not job.offered and LXJM.Pay and LXJM.Pay.offer(payer, job) then job.offered = true end
    if LXJM.Pay and LXJM.Pay.openFor(job) then return end -- esta eligiendo con que pagar
    job.anger = job.anger + dt / cfg.patience
    if nearest(bx, by) > job.leash then return fight(job, text("fight_ran")) end
    if job.anger >= 1 then return fight(job, text("fight_debt")) end
    local level = job.anger >= 0.75 and 2 or job.anger >= 0.4 and 1 or 0
    if level > job.warned then
        job.warned = level
        inform(job, text(level == 1 and "pay_up" or "pay_last", tostring(Jobs.due(job)), tostring(Jobs.patience(job))), 8)
    end
end

function step.boarding(job)
    if not hold(job) then return finish(job) end
    Crew.collect(job, false)
    if not Crew.outside(job) or job.clock > 40 then
        inform(job, text("bye"), 6)
        leave(job)
    end
end

function step.leaving(job)
    local result = lxtd_drive(job.id, LXTD.cruise("van"))
    if result == "blocked" and nearest(job.vehicle:getX(), job.vehicle:getY()) < 40 and lxtd_hop(job.id) then result = "drive" end
    if result ~= "drive" or job.clock > 90 or not lxtd_hasRoom(job.id) then finish(job) end
end

-- ---------------------------------------------------------------- partidas guardadas

local function findVan(x, y, owner)
    for dx = -5, 5 do
        for dy = -5, 5 do
            local square = getCell():getGridSquare(math.floor(x) + dx, math.floor(y) + dy, 0)
            local vehicle = square and square:getVehicleContainer()
            if vehicle and vehicle:getModData().LXJM == tostring(owner) then return vehicle end
        end
    end
end

-- El trabajo quedo a medias: la van que estaba en la calle se retoma; la que venia de lejos sale de nuevo.
local function resume(saved)
    local place = { x = saved.px, y = saved.py, z = saved.pz, building = saved.building }
    local van = saved.vx and findVan(saved.vx, saved.vy, saved.owner)
    if not van then
        LXJM.memory().jobs[tostring(saved.owner)] = nil
        if saved.state == "coming" and not saved.vx then order(saved.owner, place) end
        return
    end
    local job = newJob(lxtd_adopt(van), saved.owner, saved, place)
    job.vehicle, job.kills, job.paid, job.crew = van, saved.kills or 0, saved.paid or 0, Crew.hire(saved.dead)
    Jobs.list[#Jobs.list + 1] = job
    Crew.seat(job)
    if saved.state == "coming" then
        if not lxtd_go(job.id, saved.x, saved.y) then return arrive(job) end
        return remember(job)
    end
    if saved.state == "boarding" or saved.state == "leaving" or not findBuilding(job) then return leave(job) end
    job.bill = saved.bill
    setState(job, saved.state)
end

local waiting = 0
local function resumeLater(dt)
    waiting = waiting + dt
    if waiting < 3 or lxtd_status() == "loading" then return end
    local saved = Jobs.saved
    Jobs.saved = nil
    for _, one in ipairs(saved) do
        if lxtd_status() == "ok" and Crew.available() then resume(one) else LXJM.memory().jobs[tostring(one.owner)] = nil end
    end
end

-- ---------------------------------------------------------------- reloj

local function broken(job, problem)
    LXJM.log("trabajo cancelado (" .. tostring(job.state) .. "): " .. tostring(problem))
    close(job)
    pcall(Crew.collect, job, true)
    pcall(lxtd_finish, job.id, true)
    -- la van queda en la calle, abierta: puede tener adentro lo que pagaron
    if job.vehicle then pcall(function()
        job.vehicle:getModData().LXJM = nil
        job.vehicle:setTrunkLocked(false)
    end) end
end

function Jobs.update()
    if not Jobs.ready or getGameSpeed() == 0 then return end
    local dt = math.min(getGameTime():getTimeDelta(), 5)
    Voice.update(dt)
    local hit = Crew.update(dt)
    if Jobs.saved then resumeLater(dt) end
    for i = #Jobs.list, 1, -1 do
        local job = Jobs.list[i]
        if hit and hit[job.crew] then offended(job) end
        if job.state ~= "over" then
            job.clock = job.clock + dt
            if job.sore then job.sore = job.sore - dt end
            local ok, problem = pcall(step[job.state], job, dt)
            if not ok then broken(job, problem) end
        end
    end
    for i = #Jobs.fights, 1, -1 do
        local quarrel = Jobs.fights[i]
        quarrel.clock = quarrel.clock + dt
        if quarrel.clock > 0.5 then
            local ok, over = pcall(watch, quarrel, quarrel.clock)
            quarrel.clock = 0
            if not ok then LXJM.log("pelea cancelada: " .. tostring(over)) end
            if over then table.remove(Jobs.fights, i) end
        end
    end
end

-- De que trabajo era ese muerto: del que lo estaba buscando o, si no, del que limpia ahi.
local function jobOf(body)
    local found
    for _, job in ipairs(Jobs.list) do
        if job.state == "working" and inside(job, body) then
            for _, member in ipairs(job.crew) do if member.target == body then return job, member end end
            found = found or job
        end
    end
    return found
end

-- Lo mato la gente de otro mod: un companiero, o uno de Bandits que no es de la cuadrilla.
local function byOthers(attacker)
    return attacker ~= nil and instanceof(attacker, "IsoZombie") and not LXTD.isZombie(attacker) and not Crew.has(attacker)
end

-- Los que matan los jugadores o sus companieros no se cobran, pero son menos para buscar.
local function onZombieDead(body)
    if Crew.died(body) then return end
    if #Jobs.list == 0 or not LXTD.isZombie(body) then return end
    local job, killer = jobOf(body)
    if not job then return end
    if job.left and job.left > 0 and not job.given[body] then job.left = job.left - 1 end
    if LXJM.isPlayer(body:getAttackedBy()) or byOthers(body:getAttackedBy()) then return end
    job.kills = job.kills + 1
    if ZombRand(4) == 0 then
        if not killer or not killer.body then killer = Crew.boss(job) end
        if killer then Voice.shout(killer.body, "kill") end
    end
end

function Jobs.start()
    Jobs.list, Jobs.fights, Jobs.saved, waiting = {}, {}, nil, 0
    Voice.reset()
    Crew.start()
    Jobs.ready = LXTD.javaLoaded() and LXTD.supported()
    if not Jobs.ready then return end
    for num = 0, 3 do
        local saved = LXJM.memory().jobs[tostring(num)]
        if saved then
            Jobs.saved = Jobs.saved or {}
            Jobs.saved[#Jobs.saved + 1] = saved
        end
    end
end

Events.OnGameStart.Add(Jobs.start)
Events.OnTick.Add(Jobs.update)
Events.OnZombieDead.Add(onZombieDead)
Events.OnHitZombie.Add(Crew.shot)

return Jobs
