--[[
    LX_JUAN_DE_LOS_MUERTOS - los cuatro: Juan, Lazaro, Vladi y El Primo.
    Arriba de la van no se ven (el juego no dibuja a nadie ahi). Al bajar son gente de Bandits 2, que pone el cuerpo,
    las armas y el combate; a donde ir y a quien buscar lo decide este archivo, con el programa "LXJuan".

    Cada uno es { role, seat, body, brain, mode, dead, target, room }; body y brain solo mientras esta a pie. Modos:
      work     limpia el edificio: va por su objetivo o revisa una habitacion
      collect  va a cobrarle al que llamo
      guard    acompania al que cobra
      board    vuelve a la van
      hunt     va a buscar a los jugadores
]]

require "LXJM_Core"
if not LXJM then return end
require "LXTD_Crew"
require "LXJM_Voice"

local Crew = { strays = {} }
LXJM.Crew = Crew

local PROGRAM, CLAN = "LXJuan", "LXJM"
local members = {} -- por id de Bandits
local RELOAD = 18  -- cuadros que tarda cada paso de la recarga: con 10 de recarga cambia el cargador en un suspiro
local WHITE, BLACK, GUAYABERA, OLIVE = 0xF4F1E6, 0x202024, 0xD9E6EE, 0x6B7048

-- Punteria, recarga y reflejos en 10. Bandits va de 1 a 9: lo que falta se suma despues (ver armUp).
Crew.ORDER = { "juan", "lazaro", "vladi", "primo" }
local ROLES = {
    juan = { seat = 1, name = "Juan", skin = 3, hair = 32, beard = 10, melee = "Base.CanoePadel", -- el remo de la pelicula
        clothing = { TankTop = "Base.Vest_DefaultTEXTURE_TINT", ShortSleeveShirt = "Base.Shirt_FormalWhite_ShortSleeveTINT", Pants = "Base.Trousers_Denim", Shoes = "Base.Shoes_BlackBoots", Hat = "Base.Hat_StrawHat", Necklace = "Base.Necklace_Crucifix" },
        tint = { TankTop = WHITE, ShortSleeveShirt = GUAYABERA } },
    lazaro = { seat = 2, name = "Lázaro", skin = 2, hair = 12, beard = 8, melee = "Base.Machete",
        clothing = { ShortSleeveShirt = "Base.Shirt_HawaiianRed", ShortPants = "Base.Shorts_LongDenim", Shoes = "Base.Shoes_BlueTrainers", Hat = "Base.Hat_BaseballCapRed_Reverse", Eyes = "Base.Glasses_Aviators" } },
    vladi = { seat = 3, name = "Vladi", skin = 4, hair = 7, beard = 5, melee = "Base.BaseballBat",
        clothing = { Tshirt = "Base.Tshirt_Sport", Pants = "Base.Trousers_Sport", Shoes = "Base.Shoes_RedTrainers", Hat = "Base.Hat_Bandana" } },
    primo = { seat = 4, name = "El Primo", skin = 5, hair = 1, beard = 4, melee = "Base.BaseballBat",
        clothing = { TankTop = "Base.Vest_DefaultTEXTURE_TINT", Pants = "Base.Trousers_CamoGreen", Shoes = "Base.Shoes_ArmyBoots", Necklace = "Base.Necklace_DogTag" },
        tint = { TankTop = OLIVE } },
}
-- El AK es de Guns of Marz; sin ese mod, el primero de estos que exista.
local RIFLES = {
    { "MarzGuns.AK47", "MarzGuns.762x39Magazine30" }, { "Base.AK47", "Base.AK_Mag" }, { "Base.AKM", "Base.AKMag" }, { "Base.AssaultRifle", "Base.556Clip" },
}

Crew.available = LXTD.Crew.available

function Crew.hire(dead)
    local crew = {}
    for i, role in ipairs(Crew.ORDER) do local fallen = dead and dead[role] or nil
        crew[i] = { role = role, seat = ROLES[role].seat, dead = fallen, killed = fallen, crew = crew }
    end
    return crew
end

function Crew.nameOf(member) return ROLES[member.role].name end

-- ---------------------------------------------------------------- armas

-- { nombre, cargador, tiros, seguro }. seguro: Bandits sabe armarla solo.
local function findRifle()
    for _, option in ipairs(RIFLES) do
        local ok, item = pcall(BanditCompatibility.InstanceItem, option[1])
        if ok and item and instanceof(item, "HandWeapon") then
            local clip = item:getMagazineType() or option[2]
            local clipItem = BanditCompatibility.InstanceItem(clip)
            local size = clipItem and clipItem:getMaxAmmo() or 30
            local made, weapon = pcall(BanditWeapons.Make, option[1], 15)
            return { name = option[1], clip = clip, size = size > 0 and size or 30, safe = made and weapon ~= nil and weapon.type ~= nil }
        end
    end
end

local rifle
function Crew.rifle()
    rifle = rifle or findRifle()
    return rifle
end

-- Lleva el arma lista, con cargadores de sobra, y lo que pasa de 9 a 10.
local function armUp(body, brain, role)
    local gun = Crew.rifle()
    local weapon = brain.weapons.primary
    if gun and (not weapon or not weapon.type) then
        weapon = BanditWeapons.MakeHandgun(gun.name, gun.clip, gun.size)
        brain.weapons.primary = weapon
    end
    if weapon and weapon.type == "mag" then
        weapon.racked, weapon.magCount = true, math.max(weapon.magCount or 0, 8)
    end
    brain.accuracyBoost, brain.enduranceBoost, brain.strengthBoost = 20, 3, 2.4
    brain.health = role == "juan" and 6 or 5
    brain.rnd[2] = -12 -- lo que tarda en apuntar
    brain.torch = true
    brain.speech = 20  -- las voces de Bandits son en ingles: callado, habla por los carteles
    body:setHealth(brain.health)
    if weapon and weapon.name then pcall(Bandit.SetHands, body, weapon.name) end
end

-- ---------------------------------------------------------------- bajar y subir

-- Bandits elige al azar entre los perfiles de un clan: cada uno tiene el suyo.
local function register(role)
    local id, who, gun = "LXJM_" .. role, ROLES[role], Crew.rifle()
    BanditCustom.banditData[id] = {
        general = { cid = id, name = who.name, female = false, skin = who.skin, hairType = who.hair, beardType = who.beard, hairColor = 1,
            health = 9, strength = 9, endurance = 9, sight = 9, exp1 = 0, exp2 = 0, exp3 = 0 },
        clothing = who.clothing, tint = who.tint or {}, bag = nil,
        weapons = { melee = who.melee, primary = gun and gun.safe and gun.name or nil },
        ammo = { primary = gun and gun.safe and 15 or nil },
    }
    BanditCustom.clanData[id] = { general = { name = LXJM.text("name") }, spawn = { friendly = true, companion = false, spawnChance = 0, dayStart = 0, dayEnd = 0, groupMin = 1, groupMax = 1, zone = 1 } }
    if BanditCustom.modBanditSources then BanditCustom.modBanditSources[id] = "LX_JUAN_DE_LOS_MUERTOS" end
    return id
end

local AREAS = { [0] = "SeatFrontLeft", [1] = "SeatFrontRight", [2] = "SeatMiddleLeft", [3] = "SeatMiddleRight", [4] = "SeatRearLeft", [5] = "SeatRearRight" }
local function doorOf(vehicle, seat)
    local area = vehicle:getAreaCenter(AREAS[seat]) or vehicle:getAreaCenter("SeatFrontRight")
    if area then return area:getX(), area:getY() end
    return vehicle:getX() + 2, vehicle:getY()
end

-- Un lugar libre cerca de un punto, de adentro hacia afuera. fits puede pedir algo mas.
local function freeNear(x, y, z, from, to, fits)
    x, y = math.floor(x), math.floor(y)
    for ring = from, to do
        for dx = -ring, ring do
            for dy = -ring, ring do
                local square = math.max(math.abs(dx), math.abs(dy)) == ring and getCell():getGridSquare(x + dx, y + dy, z)
                if square and square:isFree(false) and (not fits or fits(square)) then return square end
            end
        end
    end
end

-- Mientras haya alguno peleando con los jugadores, los de otra cuadrilla no se meten: Bandits pone a los "leales" en
-- contra de cualquiera que ataque a un jugador, aunque sea de los suyos.
local function atWar()
    for _, member in pairs(members) do if member.mode == "hunt" then return true end end
    return false
end

-- Pone a uno de pie en ese lugar. Devuelve false si no se pudo.
local function stand(member, square, leader, hostile, keys)
    local x, y, z = square:getX() + 0.5, square:getY() + 0.5, square:getZ()
    local ok, body, brain = pcall(BanditServer.Spawner.Occupant, leader, {
        cid = register(member.role), x = x, y = y, z = z, program = PROGRAM, hostile = hostile, hostileP = hostile,
        loyal = not hostile and not atWar(), permanent = false, money = member.role == "juan" and 120 or 20, fullname = ROLES[member.role].name,
    })
    if not ok or not body or not brain then
        LXJM.log("no se pudo bajar " .. member.role .. ": " .. tostring(body))
        return false
    end
    brain.clan = CLAN -- todos del mismo bando
    armUp(body, brain, member.role)
    brain.keys = keys
    member.body, member.brain, member.boarded, member.killed = body, brain, false, nil
    members[brain.id] = member
    return true
end

-- Las llaves que llevan encima (y que quedan en el cuerpo): la del edificio del cliente, para no patearle la
-- puerta, y Juan ademas la de la van.
local function keysFor(job, member)
    local keys = {}
    if job.def then keys[job.def:getX() .. "-" .. job.def:getY()] = job.def:getKeyId() end
    member.vanKey = member.role == "juan" and job.vehicle and job.vehicle:getKeyId() or nil
    if LXJM.cfg.loot then keys.van = member.vanKey end
    return keys
end

local function getOut(job, member, mode, leader)
    local x, y = doorOf(job.vehicle, member.seat)
    local square = freeNear(x, y, 0, 0, 5)
    if not square or not stand(member, square, leader, mode == "hunt", keysFor(job, member)) then return false end
    member.mode, member.vehicle = mode, job.vehicle
    job.vehicle:playSound("VehicleDoorOpen")
    return true
end

-- Lo saca del mundo sin dejar cuerpo.
local function vanish(body, id)
    if BanditServer.Commands and BanditServer.Commands.BanditRemove then BanditServer.Commands.BanditRemove(getSpecificPlayer(0), { id = id }) end
    if BanditBrain and BanditBrain.Remove then BanditBrain.Remove(body) end
    body:removeFromWorld()
    body:removeFromSquare()
end

local function forget(member)
    if member.brain then members[member.brain.id] = nil end
    member.body, member.brain, member.boarded, member.target, member.room = nil, nil, nil, nil, nil
end

local function getIn(member)
    local body, brain = member.body, member.brain
    forget(member)
    if body and not body:isDead() then
        vanish(body, brain.id)
        if member.vehicle and not member.vehicle:isRemovedFromWorld() then member.vehicle:playSound("VehicleDoorClose") end
    end
end

-- ---------------------------------------------------------------- ordenes para el trabajo

-- Nadie se sube a la van mientras es de ellos: los asientos quedan ocupados aunque esten a pie.
function Crew.seat(job) for seat = 1, 5 do lxtd_seat(job.id, seat, true) end end

-- Bajan de a uno. Se llama seguido hasta que estan todos.
function Crew.land(job, dt, mode, leader)
    job.landing = (job.landing or 0) - dt
    if job.landing > 0 then return end
    for _, member in ipairs(job.crew) do
        if not member.dead and not member.body and (member.failed or 0) < 6 then
            job.landing = 0.5
            if getOut(job, member, mode, leader) then
                if member.role == "juan" then LXJM.Voice.shout(member.body, "arrive") end
            else
                member.failed = (member.failed or 0) + 1
            end
            return
        end
    end
end

function Crew.setMode(job, mode)
    for _, member in ipairs(job.crew) do
        if member.body then member.mode, member.target, member.room, member.boarded = mode, nil, nil, false end
    end
end

-- El que cobra es Juan; si cayo, el primero que quede.
function Crew.boss(job)
    for _, member in ipairs(job.crew) do if member.body and not member.killed then return member end end
end

-- Como esta la cuadrilla: "ok" mientras quede alguno; "dead" si cayeron todos; "lost" si el juego los descargo
-- porque los jugadores se fueron lejos; "stuck" si no hubo lugar para que bajaran.
function Crew.state(job)
    local killed, lost = 0, false
    for _, member in ipairs(job.crew) do
        if not member.dead and (member.body or (member.failed or 0) < 6) then return "ok" end
        if member.killed then killed = killed + 1 elseif member.dead then lost = true end
    end
    return killed == #job.crew and "dead" or (lost or killed > 0) and "lost" or "stuck"
end

function Crew.outside(job)
    for _, member in ipairs(job.crew) do if member.body then return true end end
    return false
end

-- Sube a los que ya llegaron a la puerta; con all, a todos esten donde esten.
function Crew.collect(job, all)
    for _, member in ipairs(job.crew) do if member.body and (all or member.boarded) then getIn(member) end end
end

-- Los que quedaron en el camino, para guardarlo con la partida.
function Crew.casualties(job)
    local dead = {}
    for _, member in ipairs(job.crew) do if member.killed then dead[member.role] = true end end
    return dead
end

-- Uno que no llega (todo tapiado, escalera rota): entra por donde pueda, sin que lo vean aparecer.
function Crew.relocate(job, member, zombie)
    local place = zombie:getSquare()
    local def = place and place:getBuildingDef() -- nil si esta en la calle
    local function hidden(square)
        if square:getBuildingDef() ~= def then return false end
        for _, player in ipairs(LXTD.players()) do if square:isCanSee(player:getPlayerNum()) then return false end end
        return true
    end
    local square = freeNear(zombie:getX(), zombie:getY(), math.floor(zombie:getZ()), 2, 6, hidden)
    if not square then return false end
    local body, brain, target = member.body, member.brain, member.target
    forget(member)
    vanish(body, brain.id)
    if not stand(member, square, getSpecificPlayer(0), false, keysFor(job, member)) then return false end
    member.mode, member.target = "work", target
    return true
end

-- Todos contra los jugadores.
function Crew.turn(job, leader)
    local side = {}
    for _, member in ipairs(job.crew) do
        if not member.dead and not member.body then getOut(job, member, "hunt", leader) end
        if member.body then
            member.mode, member.target, member.room = "hunt", nil, nil
            member.brain.hostile, member.brain.hostileP, member.brain.loyal = true, true, false
            if member.brain.program.name ~= PROGRAM then Bandit.SetProgram(member.body, PROGRAM, {}) end
            Bandit.ClearTasks(member.body)
            side[#side + 1] = member
        end
    end
    for _, member in pairs(members) do member.brain.loyal = false end
    return side
end

function Crew.dismiss(list) for _, member in ipairs(list) do getIn(member) end end

-- ---------------------------------------------------------------- el programa de Bandits

local function closestPlayer(body)
    local best, who = 1e9, nil
    for _, player in ipairs(LXTD.players()) do
        local d = LXTD.far(player:getX(), player:getY(), body:getX(), body:getY())
        if d < best then best, who = d, player end
    end
    return who, best
end

local function idle() return { action = "Time", anim = "ShiftWeight", time = 90 } end

local function goTo(body, x, y, z, far)
    local task = BanditUtils.GetMoveTask(0, x, y, z, far > 6 and "Run" or far > 3 and "Walk" or "WalkAim", far, false)
    task.time = 45 -- el objetivo se mueve: recalcula seguido
    return task
end

local function work(body, member)
    local bx, by, bz = body:getX(), body:getY(), body:getZ()
    local target = member.target
    if target and (target:isDead() or not target:getSquare()) then target, member.target = nil, nil end
    if target then
        local x, y, z = target:getX(), target:getY(), target:getZ()
        local far = LXTD.far(x, y, bx, by)
        if far < 1.4 and math.abs(z - bz) < 0.5 then return { action = "FaceLocation", x = x, y = y, time = 15 } end
        return goTo(body, x, y, math.floor(z), far)
    end
    local room = member.room
    if room then
        local far = LXTD.far(room.x, room.y, bx, by)
        if far > 1.5 or math.abs(bz - room.z) > 0.5 then return goTo(body, room.x, room.y, room.z, far) end
        member.room = nil
        if ZombRand(2) == 0 then LXJM.Voice.shout(body, "room") end
    end
    return idle()
end

local function nextTask(body, member)
    local bx, by = body:getX(), body:getY()
    if member.mode == "work" then return work(body, member) end
    if member.mode == "hunt" then
        local player, far = closestPlayer(body)
        if not player then return idle() end
        local walk = Bandit.GetCombatWalktype(body, player, far)
        return BanditUtils.GetMoveTaskTarget(0, player:getX(), player:getY(), player:getZ(), BanditUtils.GetCharacterID(player), true, walk, far)
    end
    local x, y, z, enough = bx, by, body:getZ(), 1
    if member.mode == "board" then
        x, y = doorOf(member.vehicle, member.seat)
        z, enough = 0, 1.8
    elseif member.mode == "collect" then
        local payer = closestPlayer(body)
        if member.payer and getSpecificPlayer(member.payer) and not getSpecificPlayer(member.payer):isDead() then payer = getSpecificPlayer(member.payer) end
        if payer then x, y, z, enough = payer:getX(), payer:getY(), math.floor(payer:getZ()), 2.2 end
    elseif member.mode == "guard" and member.boss and member.boss.body then
        local boss = member.boss.body
        x, y, z, enough = boss:getX(), boss:getY(), math.floor(boss:getZ()), 4 + member.seat
    end
    local far = LXTD.far(x, y, bx, by)
    if far > enough or math.abs(body:getZ() - z) > 0.5 then return goTo(body, x, y, z, far) end
    if member.mode == "board" then member.boarded = true return end
    if member.mode == "collect" then return { action = "FaceLocation", x = x, y = y, time = 40 } end
    return idle()
end

local function main(body)
    local brain = BanditBrain.Get(body)
    local member = members[brain.id]
    if not member then
        -- Quedo de una partida guardada: el que peleaba sigue como bandido comun; los demas vuelven a bajar de la van.
        if brain.hostileP then Bandit.SetProgram(body, "Bandit", {}) else Crew.strays[#Crew.strays + 1] = { body = body, id = brain.id } end
        return { status = true, next = "Prepare", tasks = {} }
    end
    return { status = true, next = "Main", tasks = { nextTask(body, member) } }
end

local function prepare(body)
    Bandit.ForceStationary(body, false)
    return { status = true, next = "Main", tasks = {} }
end

-- ---------------------------------------------------------------- cada cuadro

-- Los pasos de la recarga duran lo que su animacion: con 10 de recarga se cortan antes.
local QUICK = { Unload = true, Load = true, Rack = true }
local function hurry(brain)
    local task = brain.tasks and brain.tasks[1]
    if task and QUICK[task.action] and task.state == "WORKING" and task.time > RELOAD then task.time = RELOAD end
end

-- Una vez por segundo: trabajando no se quedan sin cargadores, ni se cansan, ni se desangran.
local function upkeep(member, war)
    local body, brain = member.body, member.brain
    brain.speech, brain.infection, brain.endurance = 20, 0, 1
    if member.vanKey and brain.keys then brain.keys.van = LXJM.cfg.loot and member.vanKey or nil end
    if member.mode == "hunt" then return end
    brain.loyal = not war
    local weapon = brain.weapons.primary
    if weapon and weapon.type == "mag" and weapon.magCount < 8 then weapon.magCount = 8 end
    local health = body:getHealth()
    if health > 0 and health < brain.health then body:setHealth(math.min(brain.health, health + 0.25)) end
end

-- Un tiro de los jugadores pone en contra a todos los que lo vieron, tambien a los de otra cuadrilla: aca vuelven a
-- lo suyo. Devuelve true si paso ahora.
local function offended(member)
    if member.mode == "hunt" or member.brain.program.name == PROGRAM then return false end
    member.brain.hostile, member.brain.hostileP = false, false
    Bandit.SetProgram(member.body, PROGRAM, {})
    return true
end

local clock = 0

-- Devuelve las cuadrillas a las que les pegaron los jugadores, { [crew] = true }, o nil.
function Crew.update(dt)
    if #Crew.strays > 0 then
        for _, stray in ipairs(Crew.strays) do if not stray.body:isDead() then vanish(stray.body, stray.id) end end
        Crew.strays = {}
    end
    clock = clock + dt
    local slow, war, hit, seen = clock >= 1, false, nil, nil
    if slow then clock, war = 0, atWar() end
    for id, member in pairs(members) do
        local body = member.body
        member.killed = member.killed or body:isDead()
        if member.killed or not body:getSquare() then
            member.dead, members[id] = true, nil
            member.body, member.brain = nil, nil
        else
            hurry(member.brain)
            if slow then upkeep(member, war) end
            if offended(member) then
                seen = seen or {}
                seen[member.crew] = true
                if member.shot then
                    hit = hit or {}
                    hit[member.crew] = true
                end
            end
            member.shot = nil
        end
    end
    return hit or seen -- si no se supo a quien le dieron, se ofenden todos los que lo vieron
end

-- A quien le dieron: los demas solo lo vieron.
function Crew.shot(body, attacker)
    if not LXJM.isPlayer(attacker) then return end
    for _, member in pairs(members) do if member.body == body then member.shot = true end end
end

-- Ese cuerpo es de uno de ellos.
function Crew.has(body)
    for _, member in pairs(members) do if member.body == body then return true end end
    return false
end

-- Devuelve true si el muerto era uno de ellos.
function Crew.died(body)
    for _, member in pairs(members) do
        if member.body == body then
            member.killed = true
            return true
        end
    end
    return false
end

-- Tambien al cargar el archivo: Bandits puede mover a uno guardado antes de que arranque la partida.
function Crew.start()
    members, Crew.strays, rifle = {}, {}, nil
    if Crew.available() then ZombiePrograms[PROGRAM] = { Prepare = prepare, Main = main } end
end
Crew.start()

return Crew
