--[[
    LX_JUAN_DE_LOS_MUERTOS - lo comun: opciones, textos, lo que se guarda y las cuentas.

    Usa LX_TaxiDriver para todo lo que ya resolvio: el piloto de la van (funciones lxtd_* de su parte Java), las
    radios, el valor de las cosas, la ventana de pago y el menu circular. Aca esta solo lo de Juan.
]]

require "LXTD_Core"
require "LXTD_Money"
require "LXTD_Trips"
require "LXTD_Deal"
require "LXTD_Wheel"
require "LXTD_People"
require "LXTD_Keys"

-- Sin TaxiDriver (o con uno viejo) no hay nada que hacer: los demas archivos se cortan al ver que falta LXJM.
if not LXTD or not LXTD.Wheel or not LXTD.Deal or not LXTD.Money or not LXTD.Keys then
    print("[LX_JUAN_DE_LOS_MUERTOS] falta LX_TaxiDriver 0.3.1 o mas nuevo: el mod queda apagado")
    return
end

LXJM = LXJM or {}

-- Valores de fabrica; LXJM_Options.lua pone los que elija el jugador.
LXJM.cfg = {
    price = 100,        -- % de la cuenta; en 0 invita la casa
    patience = 90,      -- segundos que espera Juan a que le paguen
    hud = true,         -- el marcador en pantalla
    chat = true,        -- lo que gritan, arriba de la cabeza
    key = Keyboard and Keyboard.KEY_F8 or 66, -- abre el menu circular
    each = false,       -- una cuadrilla por jugador; si no, una sola para toda la pantalla
    street = 0,         -- tiles alrededor del edificio que tambien limpian
    minutes = 7,        -- lo que se quedan como mucho; en 0, hasta terminar
    ban = 24,           -- horas de juego sin atender despues de una pelea
    snipe = true,       -- a los que no hay forma de llegar les tiran de lejos
    loot = true,        -- si los matan: Juan lleva las llaves de la van y el baul queda abierto
}

LXJM.VISIT, LXJM.PER_HEAD, LXJM.TOP = 15, 2, 150 -- fichas: la visita, cada muerto, y el maximo
LXJM.MAX_ROAD = 120     -- a mas de esto de una calle la van no llega
LXJM.VAN, LXJM.PLAIN_VAN = "Base.VanJuanMuertos", "Base.VanSeats"

function LXJM.log(text) print("[LX_JUAN_DE_LOS_MUERTOS] " .. tostring(text)) end

function LXJM.text(key, ...) return getText("UI_LXJM_" .. key, ...) end

-- Lo que se guarda con la partida: los trabajos en curso, a quien no atienden y el saldo a favor.
function LXJM.memory()
    local data = ModData.getOrCreate("LXJM")
    data.angry, data.credit, data.jobs = data.angry or {}, data.credit or {}, data.jobs or {}
    return data
end

-- La cuenta, en fichas enteras.
function LXJM.bill(kills)
    return math.ceil(math.min(LXJM.TOP, LXJM.VISIT + LXJM.PER_HEAD * kills) * LXJM.cfg.price / 100 - 0.001)
end

-- "15 fichas la visita y 2 por muerto"
function LXJM.rate()
    local k = LXJM.cfg.price / 100
    if k <= 0 then return LXJM.text("free") end
    return LXJM.text("rate", LXTD.Money.show(LXJM.VISIT * k), LXTD.Money.show(LXJM.PER_HEAD * k))
end

-- El edificio en el que esta parado alguien, o nil. Adentro de un auto no cuenta.
function LXJM.buildingOf(player)
    if player:getVehicle() then return nil end
    local square = player:getSquare()
    return square and not square:isOutside() and square:getBuildingDef() or nil
end

function LXJM.isPlayer(character) return character ~= nil and instanceof(character, "IsoPlayer") end

return LXJM
