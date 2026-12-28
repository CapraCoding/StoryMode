--!nonstrict
-- GTA VI Story Mode v1.0.0 - missoes disponiveis, chamar carro e ir para casa
-- Autor: CapraCoding | Requer: VISE + vise-luau.asi (Vodka Continued ou Larp More Better)
--
--   PAGEUP              abre o menu (teclado)
--   SETA ESQUERDA + Y   abre o menu no controle (Triangulo no PS5)
--   PAGEDOWN  teleporta direto para a primeira missao PRINCIPAL disponivel
--   No menu: "CHAMAR CARRO" -> "CHAMAR MEU CARRO" (carro do personagem) ou
--   "CHAMAR O ULTIMO CARRO" (gratis, sem app, nunca cria carro novo).
--   Dentro de um carro: "MARCAR ESTE CARRO COMO MEU" (por personagem).
--   "IR PARA CASA" vai para a casa do capitulo atual (dormir/salvar).
--   O teleporte so funciona a pe.
--
-- "Disponivel" = no de historia ATIVO no seu save (vise.story, so leitura).
--
-- Ao escolher uma missao, o script so TELEPORTA voce para o ponto de inicio
-- (coordenadas do catalogo de POIs do VISE). Ele NAO mexe no progresso da
-- historia: a missao comeca do jeito normal quando voce chega no marcador.
-- Se a missao ainda nao estiver liberada no seu save, voce so chega no local.
-- Missoes em cinza nao tem local fixo (ligacao, caixa eletronico, comecam
-- sozinhas depois da anterior etc.).

local KEY_MENU = "PAGEUP"
local KEY_NEXT = "PAGEDOWN"
local PAGE = 6

-- atalho do controle: segurar SETA ESQUERDA e apertar Y (Triangulo)
local function pad_combo(): boolean
    local inp = vise.input :: any
    if type(inp.pad_is_down) ~= "function" or type(inp.pad_just_pressed) ~= "function" then return false end
    local okl, left = pcall(inp.pad_is_down, "DPAD_LEFT")
    if not (okl and left == true) then return false end
    local oky, y = pcall(inp.pad_just_pressed, "Y")
    return oky and y == true
end

local okmenu, ListMenu = pcall(require, "list_menu_helpers")
if not okmenu then
    vise.log("GTA VI Story Mode: list_menu_helpers indisponivel (" .. tostring(ListMenu) .. ")")
    ListMenu = nil
end

-- n = numero da missao principal (nil = opcional), c = capitulo (0 = prologo)
-- p = pontos de inicio {x, y, z}; mais de um = missao com varias partes
local M = {
    { n = 1, c = 0, name = "Prologue", opt = false, alt = { "Prologue (Credits)","Prologue (Stage 1)" }, p = { {-1782.7,-1913.0,5.5} } },
    { n = 2, c = 1, name = "Gone Fishing", opt = false, alt = {  }, p = { {-1739.3,-4256.4,2.5} } },
    { n = 3, c = 1, name = "Gear Up", opt = false, alt = {  }, p = { {-2145.4,-5531.0,4.9} } },
    { n = 4, c = 1, name = "Unwanted Attention", opt = false, alt = {  }, p = { {-1486.6,-4755.7,3.6} } },
    { n = 5, c = 1, name = "Lab Fees", opt = false, alt = {  }, p = { {-2950.0,-6374.4,3.6} } },
    { n = 6, c = 1, name = "Pipework", opt = false, alt = {  }, p = { {-2214.2,-5453.8,4.0} } },
    { n = 7, c = 1, name = "Just a Scratch", opt = false, alt = {  }, p = { {-3089.7,-6606.5,2.4} } },
    { n = nil, c = 1, name = "Get Shirley's Rum", opt = true, alt = { "A Favor for Shirley" }, p = { {-2479.3,-5972.6,4.3} } },
    { n = nil, c = 1, name = "Steal the Scooter", opt = true, alt = {  }, p = { {-2292.9,-5479.0,4.3} } },
    { n = 8, c = 1, name = "Hey Arnold!", opt = false, alt = {  }, p = { {-2741.2,-6418.5,5.3} } },
    { n = 9, c = 1, name = "Island Dreams", opt = false, alt = {  }, p = { {-2012.2,-5711.2,2.7} } },
    { n = 10, c = 1, name = "Feng Shui", opt = false, alt = {  }, p = { {-2351.5,-5526.7,7.6} } },
    { n = nil, c = 1, name = "Pick Up Groceries", opt = true, alt = {  }, p = { {-2797.2,-6307.3,6.1} } },
    { n = nil, c = 1, name = "Buy Flowers", opt = true, alt = { "Flowers For a Lady" }, p = { {-2928.8,-6367.1,3.7} } },
    { n = nil, c = 1, name = "Buy Lucia a Necklace", opt = true, alt = {  }, p = { {-3170.5,-6680.5,5.9} } },
    { n = nil, c = 1, name = "Get The Chop", opt = true, alt = { "Get the Chop" }, p = { {-3205.1,-6681.6,3.1} } },
    { n = nil, c = 1, name = "Get Lucia's Clothes", opt = true, alt = {  }, p = { {-1921.0,-5523.1,4.3} } },
    { n = nil, c = 1, name = "Catch a Bigger Fish", opt = true, alt = {  }, p = {  } },
    { n = 11, c = 1, name = "Coming Home", opt = false, alt = {  }, p = { {-2692.4,-2952.0,12.4} } },
    { n = 12, c = 1, name = "Clean Up After Donnie", opt = false, alt = { "Find Donnie's Package" }, p = { {-3295.7,-3613.7,0.0} } },
    { n = 13, c = 1, name = "Buck Me", opt = false, alt = {  }, p = { {-2689.2,-6149.8,4.8} } },
    { n = 14, c = 1, name = "Down to Earth", opt = false, alt = {  }, p = { {-2547.6,-5863.2,5.7} } },
    { n = nil, c = 1, name = "Meditate with Lucia", opt = true, alt = {  }, p = {  } },
    { n = nil, c = 1, name = "Find the Lost Drugs", opt = true, alt = { "Search the Recreation Area","Search the Burned Houses","Search Thorpe Adventures" }, p = { {-3296.7,-5294.3,0.6} } },
    { n = 15, c = 1, name = "Deposit Cash Into BuckMe", opt = false, alt = {  }, p = {  } },
    { n = 16, c = 1, name = "Save for the Future", opt = false, alt = {  }, p = {  } },
    { n = 17, c = 1, name = "Day Release", opt = false, alt = {  }, p = { {-2246.8,-5273.6,4.0} } },
    { n = nil, c = 1, name = "Clock Out", opt = true, alt = {  }, p = {  } },
    { n = 18, c = 1, name = "Clear Skies", opt = false, alt = {  }, p = { {-6346.6,-6678.3,3.5} } },
    { n = 19, c = 1, name = "Building a Life", opt = false, alt = {  }, p = { {-2350.1,-5535.9,6.0} } },
    { n = nil, c = 1, name = "Ring the Bell!", opt = true, alt = {  }, p = { {-2255.5,-5267.5,4.0} } },
    { n = 20, c = 1, name = "Swamped", opt = false, alt = {  }, p = { {-2542.4,-5829.3,5.4} } },
    { n = 21, c = 1, name = "Don Gone", opt = false, alt = {  }, p = { {-2683.7,-6050.1,4.4} } },
    { n = nil, c = 1, name = "Donnie's Lost Drugs", opt = true, alt = {  }, p = { {-307.0,-3279.5,4.4} } },
    { n = 22, c = 1, name = "Recalibration", opt = false, alt = {  }, p = { {-2351.9,-5529.4,7.9} } },
    { n = 23, c = 1, name = "Tourist Trap", opt = false, alt = {  }, p = { {-3405.6,-6843.2,3.9},{-2352.3,-5528.4,7.4} } },
    { n = 24, c = 1, name = "Home Sweet Home", opt = false, alt = {  }, p = { {-2351.3,-5523.4,6.0} } },
    { n = 25, c = 1, name = "Discharge Time", opt = false, alt = {  }, p = { {-1098.4,938.0,6.5} } },
    { n = 26, c = 2, name = "What's in the Bag?", opt = false, alt = {  }, p = { {-5368.3,3482.0,66.7} } },
    { n = 27, c = 2, name = "Ambulance Chaser", opt = false, alt = {  }, p = { {-5058.8,3654.2,36.0} } },
    { n = 28, c = 2, name = "Play Nurse", opt = false, alt = {  }, p = { {-5362.9,3483.1,67.2} } },
    { n = 29, c = 2, name = "Overnight Charges", opt = false, alt = {  }, p = { {-5339.9,3508.6,67.4} } },
    { n = 30, c = 2, name = "Just Moved In", opt = false, alt = {  }, p = { {-5282.4,3589.2,65.0} } },
    { n = 31, c = 2, name = "Girls' Trip", opt = false, alt = {  }, p = { {-5350.2,3460.2,67.2} } },
    { n = nil, c = 2, name = "Pick Up a Gun", opt = true, alt = {  }, p = { {-6746.8,4041.3,3.8} } },
    { n = 32, c = 2, name = "Moses", opt = false, alt = {  }, p = { {-6438.4,3280.1,4.6} } },
    { n = 33, c = 2, name = "New Look", opt = false, alt = {  }, p = { {-6324.7,3284.5,5.8} } },
    { n = 34, c = 2, name = "How Do I Look?", opt = false, alt = {  }, p = { {-6366.4,2774.5,11.4} } },
    { n = 35, c = 2, name = "Got Pills? Painkiller Supplier", opt = false, alt = {  }, p = {  } },
    { n = 36, c = 2, name = "Daily Driver", opt = false, alt = {  }, p = { {-6340.0,4491.0,12.4} } },
    { n = 37, c = 2, name = "Behind on Payments", opt = false, alt = {  }, p = { {-5339.9,3508.6,67.4} } },
    { n = 38, c = 2, name = "Slam Dunk", opt = false, alt = {  }, p = { {-6438.4,3691.7,8.8} } },
    { n = 39, c = 2, name = "Breakfast Run", opt = false, alt = {  }, p = { {-5366.9,3480.4,66.8} } },
    { n = 40, c = 2, name = "Coffee Break", opt = false, alt = {  }, p = {  } },
    { n = nil, c = 2, name = "Thrillbillies", opt = true, alt = {  }, p = { {-4820.3,4348.9,22.3} } },
    { n = nil, c = 2, name = "Twist Wrist, Smash, Grab", opt = true, alt = {  }, p = { {-6402.2,3926.0,17.3} } },
    { n = nil, c = 2, name = "Hit Avery Pawn", opt = true, alt = {  }, p = { {-6373.2,3845.0,18.4} } },
    { n = nil, c = 2, name = "Hit Kingpin Bowling", opt = true, alt = {  }, p = { {-6388.3,3216.5,4.2} } },
    { n = nil, c = 2, name = "Impounded Vehicle", opt = true, alt = {  }, p = { {-6254.1,3177.8,7.7} } },
    { n = 41, c = 2, name = "Prepare for Vice City", opt = false, alt = {  }, p = {  } },
    { n = 42, c = 2, name = "Afternoon Delight", opt = false, alt = {  }, p = { {-6361.1,3588.8,7.7} } },
    { n = 43, c = 2, name = "Checking Out", opt = false, alt = {  }, p = { {-5369.5,3481.8,66.8} } },
    { n = 44, c = 3, name = "Welcome to Vice City", opt = false, alt = {  }, p = { {-1324.7,-1300.1,15.1} } },
    { n = 45, c = 3, name = "Dealer's Choice", opt = false, alt = {  }, p = { {-689.9,1205.9,7.0} } },
    { n = 46, c = 3, name = "Meet the Heders", opt = false, alt = {  }, p = { {-475.1,1236.5,7.4} } },
    { n = 47, c = 3, name = "Dubious Provenance", opt = false, alt = {  }, p = { {-470.7,1234.3,7.7},{-6845.9,175.9,19.0},{-625.4,732.3,27.5} } },
    { n = 48, c = 3, name = "Mami Knows Best", opt = false, alt = {  }, p = { {-1219.4,-1813.0,4.3} } },
    { n = nil, c = 3, name = "Get Your Wheels", opt = true, alt = {  }, p = {  } },
    { n = 49, c = 3, name = "Tyrone", opt = false, alt = {  }, p = { {-813.0,1420.5,7.2} } },
    { n = 50, c = 3, name = "Here, Kitty Kitty", opt = false, alt = { "Take Out Kitty Litter" }, p = {  } },
    { n = 51, c = 3, name = "Send Money to Lorena", opt = false, alt = {  }, p = {  } },
    { n = 52, c = 3, name = "Car Service", opt = false, alt = {  }, p = { {-2810.4,753.7,3.7} } },
    { n = 53, c = 3, name = "Send More Money to Lorena", opt = false, alt = {  }, p = {  } },
    { n = 54, c = 3, name = "Top Billing", opt = false, alt = {  }, p = { {-679.5,1241.8,2.7} } },
    { n = 55, c = 3, name = "Boobie Time", opt = false, alt = {  }, p = { {-679.3,1225.5,4.2} } },
    { n = 56, c = 3, name = "Yasmani's Jewelry Jobs", opt = false, alt = {  }, p = { {-785.2,487.6,3.4} } },
    { n = 57, c = 3, name = "First Impressions", opt = false, alt = {  }, p = { {435.6,204.2,3.0} } },
    { n = 58, c = 3, name = "Caught Slipping", opt = false, alt = {  }, p = { {-475.7,1231.3,8.0} } },
    { n = 59, c = 3, name = "Crosstown Traffic", opt = false, alt = {  }, p = { {-1042.2,1633.3,5.0},{-366.3,1723.0,3.0} } },
    { n = 60, c = 3, name = "Credit Check", opt = false, alt = {  }, p = { {-359.3,1693.6,3.3} } },
    { n = 61, c = 3, name = "Clonin' Keys, Makin' Gs", opt = false, alt = {  }, p = {  } },
    { n = nil, c = 3, name = "Race Against Yago", opt = true, alt = {  }, p = {  } },
    { n = 62, c = 3, name = "Sinfrontera National Bank", opt = false, alt = {  }, p = { {-939.2,-1250.3,4.9} } },
    { n = 63, c = 3, name = "Security Expert", opt = false, alt = {  }, p = { {-54.7,3620.9,3.3} } },
    { n = 64, c = 3, name = "Heist Planning", opt = false, alt = {  }, p = {  } },
    { n = 65, c = 3, name = "Ride or Die", opt = false, alt = {  }, p = { {-686.3,1237.9,3.7} } },
    { n = 66, c = 3, name = "Company Property", opt = false, alt = {  }, p = { {-2595.5,-3884.2,3.3} } },
    { n = 67, c = 3, name = "The Missing Link", opt = false, alt = {  }, p = { {-5282.0,-2947.3,3.5} } },
    { n = 68, c = 3, name = "Safe Word", opt = false, alt = {  }, p = { {-350.9,1677.0,3.6} } },
    { n = 69, c = 3, name = "Cooties", opt = false, alt = {  }, p = { {-625.3,954.7,3.0} } },
    { n = 70, c = 3, name = "South Leonida Real Estate", opt = false, alt = {  }, p = { {-2592.1,-3177.1,9.6} } },
    { n = nil, c = 3, name = "Pick Up Shayna", opt = true, alt = {  }, p = {  } },
    { n = 71, c = 3, name = "Hidden Charges", opt = false, alt = {  }, p = { {-341.1,1674.9,6.2} } },
    { n = 72, c = 3, name = "Bricked Up", opt = false, alt = {  }, p = { {-473.0,1237.2,7.1} } },
    { n = 73, c = 3, name = "The Cartel Heist", opt = false, alt = {  }, p = { {-330.1,1669.7,3.2} } },
    { n = 74, c = 4, name = "Ocean Beach", opt = false, alt = {  }, p = { {-472.6,1238.4,8.1} } },
    { n = 75, c = 4, name = "Another Life", opt = false, alt = {  }, p = {  } },
    { n = nil, c = 4, name = "Pool Day", opt = true, alt = {  }, p = {  } },
    { n = nil, c = 4, name = "Attend Eddie Acosta's Party", opt = true, alt = {  }, p = {  } },
    { n = 76, c = 4, name = "Company Cars", opt = false, alt = {  }, p = { {1953.4,1573.6,4.5} } },
    { n = 77, c = 4, name = "Lawyer Up", opt = false, alt = {  }, p = { {-549.4,189.0,2.8} } },
    { n = 78, c = 4, name = "Party Hard", opt = false, alt = {  }, p = { {-2697.9,-79.0,5.2} } },
    { n = 79, c = 4, name = "Heavy Lifting", opt = false, alt = {  }, p = { {-610.6,739.5,3.8} } },
    { n = nil, c = 4, name = "It's a Date!", opt = true, alt = {  }, p = {  } },
    { n = 80, c = 4, name = "Photo/Shoot", opt = false, alt = {  }, p = { {-850.0,-1538.2,8.4} } },
    { n = nil, c = 4, name = "Bad Driver!", opt = true, alt = {  }, p = { {-1106.4,6478.7,31.4} } },
    { n = 81, c = 4, name = "Making Gainz", opt = false, alt = {  }, p = { {-331.2,1668.1,3.7} } },
    { n = 82, c = 4, name = "Blood Sweat and Gear", opt = false, alt = {  }, p = { {1408.3,1764.9,7.2} } },
    { n = 83, c = 4, name = "Too Much Baggage", opt = false, alt = {  }, p = { {-1900.8,-551.9,2.8} } },
    { n = 84, c = 4, name = "Watch It", opt = false, alt = {  }, p = { {1538.4,2087.5,6.6} } },
    { n = 85, c = 4, name = "Cash Injections", opt = false, alt = {  }, p = { {2020.0,394.6,3.3} } },
    { n = 86, c = 4, name = "Amateur Hour", opt = false, alt = {  }, p = {  } },
    { n = 87, c = 4, name = "Dirty Work", opt = false, alt = {  }, p = { {-336.4,1680.6,6.1} } },
    { n = 88, c = 4, name = "Adventures in Babysitting", opt = false, alt = {  }, p = { {658.5,359.7,4.7} } },
    { n = 89, c = 4, name = "Fresh Evidence", opt = false, alt = {  }, p = { {-693.7,1223.6,6.4} } },
    { n = 90, c = 4, name = "Power Play", opt = false, alt = {  }, p = { {-1264.1,-425.9,3.5} } },
    { n = 91, c = 4, name = "Child's Play", opt = false, alt = {  }, p = { {-476.2,-294.4,4.0} } },
    { n = 92, c = 4, name = "Headliners", opt = false, alt = {  }, p = { {1965.1,1165.9,6.3} } },
    { n = 93, c = 4, name = "Close Surveillance", opt = false, alt = {  }, p = { {1853.4,772.8,26.2} } },
    { n = 94, c = 4, name = "Delivery Method", opt = false, alt = {  }, p = { {-351.0,1677.1,3.3} } },
    { n = 95, c = 4, name = "Team Building", opt = false, alt = {  }, p = { {1435.3,1740.0,6.0} } },
    { n = 96, c = 4, name = "Fully Catered", opt = false, alt = {  }, p = { {-3289.9,53.8,14.6} } },
    { n = 97, c = 4, name = "VCIA Takedown", opt = false, alt = {  }, p = { {-351.0,1677.0,3.3} } },
    { n = 98, c = 4, name = "Tie Up Loose Ends", opt = false, alt = {  }, p = {  } },
    { n = nil, c = 4, name = "That's Where the Money Is...", opt = true, alt = {  }, p = { {1707.3,1120.5,4.3} } },
    { n = 99, c = 4, name = "Sunset", opt = false, alt = {  }, p = { {1959.5,1587.9,4.5} } },
    { n = 100, c = 4, name = "Starting From Zero", opt = false, alt = {  }, p = { {-2173.7,-1875.1,0.8} } },
    { n = 101, c = 5, name = "Bird in the Hand", opt = false, alt = {  }, p = { {4.3,-949.5,188.3} } },
    { n = 102, c = 5, name = "Taking Liberties", opt = false, alt = {  }, p = { {-7.6,-918.3,183.4} } },
    { n = 103, c = 5, name = "Doggie Bag", opt = false, alt = {  }, p = {  } },
    { n = 104, c = 5, name = "VC Baby", opt = false, alt = {  }, p = { {-14.8,-929.2,184.8} } },
    { n = 105, c = 5, name = "Operation Savage Glory", opt = false, alt = {  }, p = { {-9.6,-940.9,193.4},{1160.4,69.2,19.1} } },
    { n = 106, c = 5, name = "Honest Abe", opt = false, alt = {  }, p = { {-549.4,188.9,2.6} } },
    { n = 107, c = 5, name = "Unfinished Business", opt = false, alt = {  }, p = {  } },
    { n = 108, c = 5, name = "Protective Custody", opt = false, alt = {  }, p = { {-549.4,188.9,2.6} } },
    { n = 109, c = 5, name = "The End of the Road", opt = false, alt = {  }, p = { {-2545.0,-5814.9,3.3},{-1575.8,635.2,3.9},{-150.0,-916.0,152.0} } },
}

-- Casas (esconderijos) de cada capitulo, para dormir/salvar
local HOMES = {
    { c = 1, name = "CASA DO JASON (CAP. 1)", p = { -2351.3, -5523.4, 6.0 } },
    { c = 2, name = "MOTEL EM PORT GELLHORN (CAP. 2)", p = { -5366.9, 3480.4, 66.8 } },
    { c = 3, name = "APARTAMENTO EM VICE CITY (CAP. 3)", p = { -475.1, 1236.5, 7.4 } },
    { c = 4, name = "CASA EM OCEAN BEACH (CAP. 4)", p = { 1953.4, 1573.6, 4.5 } },
    { c = 5, name = "COBERTURA (CAP. 5)", p = { -7.6, -918.3, 183.4 } },
}

local function norm(s: string): string
    return (string.gsub(string.lower(s), "[^%a%d]", ""))
end

-- nome do catalogo (e apelidos) -> missao
local BY_NAME = {}
for _, m in M do
    BY_NAME[norm(m.name)] = m
    for _, a in m.alt do BY_NAME[norm(a)] = m end
end

local function say(text)
    vise.log("GTA VI Story Mode: " .. text)
    pcall(function() vise.subtitle.show(text, 5000) end)
end

local function label(m)
    local t = if m.n then string.format("%d. %s", m.n, m.name) else ("OPC: " .. m.name)
    return string.upper(t)
end

-- titulo de cada no de historia (266 nos, alguns sem titulo)
local TITLE = nil
local NODE_CH = {}   -- no de historia -> capitulo (so missoes principais)
local function node_titles()
    if TITLE then return TITLE end
    local api = (vise :: any).story
    if type(api) ~= "table" or type(api.list_missions) ~= "function" then return nil end
    local ok, list = pcall(api.list_missions)
    if not ok or type(list) ~= "table" then return nil end
    TITLE = {}
    for _, n in list do
        if type(n) == "table" and type(n.node) == "number" then
            local key = n.node % 4294967296
            if type(n.title) == "string" then TITLE[key] = n.title end
            local c = tonumber(n.chapter) or tonumber(string.match(tostring(n.chapter or ""), "%d+"))
            if c and n.category == "Story" then NODE_CH[key] = c end
        end
    end
    return TITLE
end

local logged_unknown = {}
-- Missoes do catalogo cujo no de historia esta ativo agora. nil = jogo nao respondeu.
local function available()
    local api = (vise :: any).story
    local titles = node_titles()
    if not titles or type(api.flow_active_count) ~= "function" then return nil end
    local okc, count = pcall(api.flow_active_count)
    if not okc or type(count) ~= "number" or count <= 0 then return nil end
    local seen, out = {}, {}
    for i = 0, count - 1 do
        local okn, node = pcall(api.flow_active_node, i)
        if okn and type(node) == "number" and node ~= 0 then
            local title = titles[node % 4294967296]
            if title then
                local m = BY_NAME[norm(title)]
                if not m then
                    -- tira sufixos tipo "Dubious Provenance (Search)"
                    m = BY_NAME[norm((string.gsub(title, "%s*%b()%s*$", "")))]
                end
                if m and not seen[m] then
                    seen[m] = true
                    table.insert(out, m)
                elseif not m and not logged_unknown[title] then
                    logged_unknown[title] = true
                    vise.log("GTA VI Story Mode: no ativo fora do catalogo: " .. title)
                end
            end
        end
    end
    -- principais primeiro (pela ordem da historia), depois opcionais
    local order = {}
    for i, m in M do order[m] = i end
    table.sort(out, function(a, b)
        if (a.n ~= nil) ~= (b.n ~= nil) then return a.n ~= nil end
        return order[a] < order[b]
    end)
    return out
end

local function in_mission()
    local api = (vise :: any).story
    if type(api) == "table" and type(api.is_mission_active) == "function" then
        local ok, active = pcall(api.is_mission_active)
        return ok and active == true
    end
    return false
end

---------------------------------------------------------------------------
-- Teleporte com carregamento do cenario (mesmo metodo do quick_bookmarks)
---------------------------------------------------------------------------
local warp = { phase = "idle" }

local function player_ped()
    local ok, ped = pcall(vise.native.call, "PLAYER::GET_PLAYER_PED", "i32->h", 0)
    if ok and vise.native.handle_valid(ped) then return ped end
    return nil
end

local function move_target(ped)
    local ok, veh = pcall(vise.native.call, "PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if ok and vise.native.handle_valid(veh) then
        local ok2, ex = pcall(vise.native.call, "ENTITY::DOES_ENTITY_EXIST", "h->b", veh)
        if ok2 and ex == true then return veh, true end
    end
    return ped, false
end

local function stop_streaming()
    if warp.scene then pcall(vise.native.call, "STREAMING::LOAD_SCENE_STOP", "->") end
    pcall(vise.native.call, "STREAMING::CLEAR_FOCUS", "->")
end

local function start_warp(m, idx)
    local pt = m.p[idx or 1]
    if not pt then say("Sem local fixo para " .. m.name) return end
    if in_mission() then say("Termine ou saia da missao atual antes de teleportar.") return end
    local ped = player_ped()
    if not ped then say("Personagem indisponivel agora.") return end
    local ok_sw, sw = pcall(vise.native.call, "STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b")
    if ok_sw and sw == true then say("Troca de personagem em andamento, tente de novo.") return end
    if warp.phase ~= "idle" then
        pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", warp.target, false)
        stop_streaming()
    end
    local okv, inveh = pcall(vise.native.call, "PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false)
    if okv and inveh == true then say("Saia do veiculo para teleportar (use 'Chamar meu carro' depois).") return end
    local target, is_veh = ped, false
    warp = { phase = "streaming", target = target, veh = is_veh, x = pt[1], y = pt[2], z = pt[3],
             t = 0, ready = 0, settle = 0, m = m }
    pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", target, true)
    pcall(vise.native.call, "STREAMING::SET_FOCUS_POS_AND_VEL", "v3,v3->", warp.x, warp.y, warp.z, 0.0, 0.0, 0.0)
    local ok_a, act = pcall(vise.native.call, "STREAMING::IS_LOAD_SCENE_ACTIVE", "->b")
    if ok_a and act == true then pcall(vise.native.call, "STREAMING::LOAD_SCENE_STOP", "->") end
    local ok_l, st = pcall(vise.native.call, "STREAMING::LOAD_SCENE_START_SPHERE", "v3,f32,i32->b", warp.x, warp.y, warp.z, 55.0, 0)
    warp.scene = ok_l and st == true
    pcall(vise.native.call, "STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", warp.x, warp.y, warp.z)
    if m.n and m.c then vise.storage.set("chapter", math.clamp(if m.c == 0 then 1 else m.c, 1, 5)) end
    say("Indo para: " .. m.name .. (if #m.p > 1 then string.format(" (ponto %d/%d)", idx or 1, #m.p) else ""))
end

local function tick_warp(dt)
    if warp.phase == "idle" then return end
    local tg = warp.target
    local ok_e, ex = pcall(vise.native.call, "ENTITY::DOES_ENTITY_EXIST", "h->b", tg)
    if not ok_e or ex ~= true then
        stop_streaming(); warp = { phase = "idle" }; say("Teleporte cancelado.") return
    end
    if warp.phase == "streaming" then
        warp.t += dt
        pcall(vise.native.call, "STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", warp.x, warp.y, warp.z)
        local scene_ok = true
        if warp.scene then
            local ok, l = pcall(vise.native.call, "STREAMING::IS_LOAD_SCENE_LOADED", "->b")
            scene_ok = ok and l == true
        end
        local ok_c, col = pcall(vise.native.call, "ENTITY::HAS_COLLISION_LOADED_AROUND_POSITION", "v3->b", warp.x, warp.y, warp.z)
        if scene_ok and ok_c and col == true then warp.ready += 1 else warp.ready = 0 end
        if (warp.t >= 0.6 and warp.ready >= 3) or warp.t >= 8.0 then
            local z = warp.z + (if warp.veh then 0.6 else 0.3)
            pcall(vise.native.call, "ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", tg, warp.x, warp.y, z, false, false, false, 0.0)
            if warp.veh then
                pcall(vise.native.call, "VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", tg, true, 0, true)
            else
                pcall(vise.native.call, "ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY", "h,b->b", tg, false)
            end
            pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", tg, false)
            warp.phase = "settling"
        end
    elseif warp.phase == "settling" then
        warp.settle += dt
        if warp.settle >= 0.5 then
            stop_streaming()
            vise.log(string.format("GTA VI Story Mode: chegou em '%s' (%.1f, %.1f, %.1f)", warp.m.name, warp.x, warp.y, warp.z))
            warp = { phase = "idle" }
        end
    end
end


---------------------------------------------------------------------------
-- Chamar carro (gratis, sem app): "meu carro" do personagem ou o ultimo usado.
-- Nunca cria carro novo: so traz um carro que ja existe no mundo.
---------------------------------------------------------------------------
local JASON_CAR = "0x65A46D35B8A9CFAD" -- '70 Vapid Ganado
local my_car = {}          -- [modelo do personagem] = handle do carro dele nesta sessao
local car = { phase = "idle" }
local watch_t = 0

local function exists(h)
    if h == nil or not vise.native.handle_valid(h) then return false end
    local ok, ex = pcall(vise.native.call, "ENTITY::DOES_ENTITY_EXIST", "h->b", h)
    return ok and ex == true
end

local function model_of(h)
    local ok, m = pcall(vise.native.call, "ENTITY::GET_ENTITY_MODEL", "h->u64", h)
    if ok and type(m) == "string" then
        local hex = string.match(m, "^0[xX](%x+)$")
        if hex then return "0x" .. string.upper(hex) end
    end
    return nil
end

local function same_model(a, b)
    return a ~= nil and b ~= nil and string.lower(tostring(a)) == string.lower(tostring(b))
end

local function ped_pos(ped)
    local ok, x, y, z = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
    if ok and type(x) == "number" then return x, y, z end
    return nil
end

local function current_vehicle(ped)
    local okv, inveh = pcall(vise.native.call, "PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false)
    if not (okv and inveh == true) then return nil end
    local ok, veh = pcall(vise.native.call, "PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    if ok and exists(veh) then return veh end
    return nil
end

-- cada personagem (Jason / Lucia) tem o seu carro guardado
local function char_key(ped)
    return model_of(ped) or "?"
end

local function saved_model(key)
    local m = vise.storage.get("car_" .. key)
    if type(m) == "string" then return m end
    local old = vise.storage.get("car_model")   -- marcado na versao anterior
    if type(old) == "string" then return old end
    return JASON_CAR
end

local function driver_free(veh)
    local ok, d = pcall(vise.native.call, "VEHICLE::GET_PED_IN_VEHICLE_SEAT", "h,i32->h", veh, -1)
    return not (ok and exists(d))
end

-- enquanto voce dirige o carro do modelo do personagem, ele vira "o seu carro"
local function watch_my_car(dt)
    watch_t += dt
    if watch_t < 1.0 then return end
    watch_t = 0
    local ped = player_ped()
    if not ped then return end
    local veh = current_vehicle(ped)
    if not veh then return end
    local key = char_key(ped)
    if same_model(model_of(veh), saved_model(key)) then my_car[key] = veh end
end

local function find_my_car(ped)
    local key = char_key(ped)
    local model = saved_model(key)
    if exists(my_car[key]) then return my_car[key] end
    local okl, last = pcall(vise.native.call, "PLAYER::GET_PLAYERS_LAST_VEHICLE", "->h")
    if okl and exists(last) and same_model(model_of(last), model) then
        my_car[key] = last
        return last
    end
    local x, y, z = ped_pos(ped)
    if x then
        for _, radius in { 150.0, 400.0, 1000.0 } do
            for _, flags in { 70, 0, 127 } do
                local okc, veh = pcall(vise.native.call, "VEHICLE::GET_CLOSEST_VEHICLE", "v3,f32,u64,i32->h", x, y, z, radius, model, flags)
                if okc and exists(veh) and same_model(model_of(veh), model) and driver_free(veh) then
                    my_car[key] = veh
                    return veh
                end
            end
        end
    end
    -- VISE mais novo: varre todos os veiculos do mundo
    local okr, res = pcall(vise.native.resolve, "VISE::_POOL_SNAPSHOT")
    if okr and res ~= nil then
        local okn, count = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT", "i32->i32", 1)
        if okn and type(count) == "number" then
            for i = 0, count - 1 do
                local oka, veh = pcall(vise.native.call, "VISE::_POOL_SNAPSHOT_AT", "i32,i32->h", 1, i)
                if oka and exists(veh) and same_model(model_of(veh), model) and driver_free(veh) then
                    my_car[key] = veh
                    return veh
                end
            end
        end
    end
    return nil
end

local function bring(veh, what)
    if car.phase ~= "idle" then say("Ja tem um carro a caminho.") return end
    if not driver_free(veh) then say("Tem alguem dirigindo esse carro agora.") return end
    car = { phase = "road", veh = veh, batch = 0, t = 0, what = what }
    say("Trazendo " .. what .. "...")
end

local function call_my_car()
    local ped = player_ped()
    if not ped then say("Personagem indisponivel agora.") return end
    if current_vehicle(ped) then say("Voce ja esta em um veiculo.") return end
    local veh = find_my_car(ped)
    if not veh then
        say("Seu carro nao esta carregado no mundo agora (longe ou guardado). Va ate ele uma vez, ou marque outro carro como seu.")
        return
    end
    bring(veh, "seu carro")
end

local function call_last_car()
    local ped = player_ped()
    if not ped then say("Personagem indisponivel agora.") return end
    if current_vehicle(ped) then say("Voce ja esta em um veiculo.") return end
    local okl, last = pcall(vise.native.call, "PLAYER::GET_PLAYERS_LAST_VEHICLE", "->h")
    if not (okl and exists(last)) then say("O ultimo carro que voce usou nao existe mais.") return end
    bring(last, "o ultimo carro")
end

-- ponto de rua perto do jogador (mesmo metodo do app de taxi do VODKA)
local function road_near(x, y, z, batch)
    for _, r in { 8, 12, 16, 22, 28, 35 } do
        for j = 0, 11 do
            local a = (j * 30 + batch * 7) * math.pi / 180
            local u, v = x + math.cos(a) * r, y + math.sin(a) * r
            local okh, h = pcall(vise.native.call, "PATH::GET_APPROX_HEIGHT_FOR_POINT", "f32,f32->f32", u, v)
            if okh and type(h) == "number" and math.abs(h - z) < 6 then
                local okr, on = pcall(vise.native.call, "PATH::IS_POINT_ON_ROAD", "v3->b", u, v, h)
                if okr and on == true then
                    local oko, occ = pcall(vise.native.call, "MISC::IS_POSITION_OCCUPIED",
                        "v3,f32,b,b,b,b,b,u64,u64,b->b", u, v, h, 4.0, false, true, true, false, false, 0, 0, false)
                    if not (oko and occ == true) then return u, v, h end
                end
            end
        end
    end
    return nil
end

local settle_car
local function tick_car(dt)
    watch_my_car(dt)
    if car.phase == "idle" then return end
    if car.phase == "settle" then
        if exists(car.veh) then settle_car(dt) else car = { phase = "idle" } end
        return
    end
    car.t += dt
    if car.t > 6 or not exists(car.veh) then
        car = { phase = "idle" }
        say("Nao achei uma rua livre aqui perto. Va para perto de uma rua e tente de novo.")
        return
    end
    local ped = player_ped()
    if not ped then return end
    local x, y, z = ped_pos(ped)
    if not x then return end
    local u, v, h = road_near(x, y, z, car.batch)
    if not u then
        car.batch += 1
        if car.batch >= 6 then car.t = 99 end
        return
    end
    local okh, hd = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEADING", "h->f32", ped)
    local veh = car.veh
    -- altura: a dos seus pes (a altura "aproximada" da rua pode pegar fios/arvores)
    local gz = z + 0.8
    pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", veh, false)
    pcall(vise.native.call, "ENTITY::SET_ENTITY_COORDS_NO_OFFSET", "h,v3,b,b,b,f32->", veh, u, v, gz, false, false, false, 0.0)
    pcall(vise.native.call, "ENTITY::SET_ENTITY_HEADING", "h,f32->", veh, if okh and type(hd) == "number" then hd else 0.0)
    pcall(vise.native.call, "ENTITY::SET_ENTITY_DYNAMIC", "h,b->", veh, true)
    pcall(vise.native.call, "ENTITY::SET_ENTITY_HAS_GRAVITY", "h,b->", veh, true)
    pcall(vise.native.call, "ENTITY::SET_ENTITY_COLLISION", "h,b,b->", veh, true, true)
    pcall(vise.native.call, "VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", veh, true, 0, true)
    pcall(vise.native.call, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", veh, 0.0, 0.0, -2.0)
    pcall(vise.native.call, "VEHICLE::SET_VEHICLE_DOORS_LOCKED", "h,i32->", veh, 1)
    car.phase = "settle"
    car.settle = 0
end

-- depois de posicionar: garante que o carro desceu ate o chao (fisica ativa)
function settle_car(dt)
    local veh = car.veh
    car.settle += dt
    pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", veh, false)
    local okg, hg = pcall(vise.native.call, "ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND", "h->f32", veh)
    if okg and type(hg) == "number" and hg > 1.2 then
        pcall(vise.native.call, "ENTITY::SET_ENTITY_VELOCITY", "h,v3->", veh, 0.0, 0.0, -6.0)
    elseif car.settle < 0.4 then
        pcall(vise.native.call, "VEHICLE::SET_VEHICLE_ON_GROUND_PROPERLY", "h,b,i32,b->b", veh, true, 0, true)
    end
    if car.settle < 1.5 then return end
    local what = car.what
    car = { phase = "idle" }
    what = what or "seu carro"
    say(string.upper(string.sub(what, 1, 1)) .. string.sub(what, 2) .. " esta na rua ao lado.")
end

local function mark_current_car()
    local ped = player_ped()
    if not ped then return end
    local veh = current_vehicle(ped)
    if not veh then say("Entre no carro que voce quer marcar como seu.") return end
    local m = model_of(veh)
    if not m then say("Nao consegui ler o modelo deste carro.") return end
    local key = char_key(ped)
    vise.storage.set("car_" .. key, m)
    my_car[key] = veh
    say("Este carro agora e o carro deste personagem. 'Chamar meu carro' vai trazer ele.")
end

local function ped_in_vehicle()
    local ped = player_ped()
    if not ped then return false end
    local ok, v = pcall(vise.native.call, "PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false)
    return ok and v == true
end

---------------------------------------------------------------------------
-- Menus (lista nativa do jogo, ate 12 linhas)
---------------------------------------------------------------------------
local view = nil      -- "list" | "points"
local actions = {}
local avail = {}
local cur_page, cur_m = 1, nil
local pending = nil   -- "menu" | "next": espera 1 tick depois do flow_refresh

local function open(rows, acts)
    actions = acts
    local ok, err = ListMenu.open(rows, { highlight = 1 })
    if not ok then say("Erro ao abrir a lista: " .. tostring(err)) end
end

local open_list, open_points

local function open_cars()
    view = "cars"
    open({ "CHAMAR MEU CARRO", "CHAMAR O ULTIMO CARRO", "VOLTAR" },
        { call_my_car, call_last_car, function() open_list() end })
end

-- capitulo atual = capitulo da primeira missao principal disponivel
-- (guardado, para quando nenhuma principal estiver ativa)
local function remember_chapter(c)
    c = math.clamp(if c == 0 then 1 else c, 1, 5)
    vise.storage.set("chapter", c)
    return c
end

-- capitulo pelos nos de historia ativos no jogo (o menor capitulo ativo)
local function chapter_from_flow()
    local api = (vise :: any).story
    if not node_titles() or type(api.flow_active_count) ~= "function" then return nil end
    local okc, count = pcall(api.flow_active_count)
    if not okc or type(count) ~= "number" then return nil end
    local best = nil
    for i = 0, count - 1 do
        local okn, node = pcall(api.flow_active_node, i)
        if okn and type(node) == "number" then
            local c = NODE_CH[node % 4294967296]
            if c and c >= 0 and c <= 5 and (best == nil or c < best) then best = c end
        end
    end
    return best
end

local function nearest_home()
    local ped = player_ped()
    if not ped then return nil end
    local ok, x, y = pcall(vise.native.call, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
    if not ok or type(x) ~= "number" then return nil end
    local best, bd = nil, math.huge
    for _, h in HOMES do
        local d = (h.p[1] - x) ^ 2 + (h.p[2] - y) ^ 2
        if d < bd then best, bd = h, d end
    end
    return best
end

-- capitulo atual: 1) primeira missao principal disponivel  2) guardado
-- 3) nos ativos da historia  4) casa mais perto de voce
local function home_for_now()
    for _, m in avail do
        if m.n then return HOMES[remember_chapter(m.c)] end
    end
    local saved = tonumber(vise.storage.get("chapter"))
    if saved then return HOMES[math.clamp(saved, 1, 5)] end
    local fc = chapter_from_flow()
    if fc then return HOMES[remember_chapter(fc)] end
    return nearest_home()
end

local function go_home(h)
    start_warp({ name = h.name, p = { h.p } }, 1)
end

function open_list()
    view = "list"
    local pages = math.max(1, math.ceil(#avail / PAGE))
    cur_page = math.clamp(cur_page, 1, pages)
    local rows, acts = {}, {}
    if ped_in_vehicle() then
        table.insert(rows, "MARCAR ESTE CARRO COMO MEU")
        table.insert(acts, mark_current_car)
    else
        table.insert(rows, "CHAMAR CARRO")
        table.insert(acts, function() open_cars() end)
    end
    local home = home_for_now()
    if home then
        table.insert(rows, "IR PARA CASA: " .. home.name)
        table.insert(acts, function() go_home(home) end)
    else
        table.insert(rows, { text = "IR PARA CASA (CAPITULO DESCONHECIDO)", enabled = false })
        table.insert(acts, false)
    end
    if #avail == 0 then
        table.insert(rows, { text = "NENHUMA MISSAO DISPONIVEL AGORA", enabled = false })
        table.insert(acts, false)
    end
    for i = (cur_page - 1) * PAGE + 1, math.min(#avail, cur_page * PAGE) do
        local m = avail[i]
        if #m.p == 0 then
            table.insert(rows, { text = label(m) .. " (SEM LOCAL)", enabled = false })
            table.insert(acts, false)
        else
            table.insert(rows, label(m))
            table.insert(acts, function()
                if #m.p > 1 then cur_m = m; open_points() else start_warp(m, 1) end
            end)
        end
    end
    if cur_page < pages then
        table.insert(rows, string.format("PROXIMA PAGINA (%d/%d)", cur_page + 1, pages))
        table.insert(acts, function() cur_page += 1; open_list() end)
    end
    if cur_page > 1 then
        table.insert(rows, string.format("PAGINA ANTERIOR (%d/%d)", cur_page - 1, pages))
        table.insert(acts, function() cur_page -= 1; open_list() end)
    end
    table.insert(rows, "FECHAR")
    table.insert(acts, function() view = nil end)
    open(rows, acts)
end

function open_points()
    view = "points"
    local rows, acts = {}, {}
    for i = 1, #cur_m.p do
        table.insert(rows, string.upper(string.format("%s - PONTO %d", cur_m.name, i)))
        table.insert(acts, function() start_warp(cur_m, i) end)
    end
    table.insert(rows, "VOLTAR")
    table.insert(acts, function() open_list() end)
    open(rows, acts)
end

local function request(kind)
    local api = (vise :: any).story
    if type(api) ~= "table" or type(api.flow_refresh) ~= "function" then
        say("Este VISE nao informa as missoes da historia (vise.story indisponivel).")
        return
    end
    pcall(api.flow_refresh)
    pending = kind
end

local function finish_request()
    local kind = pending
    pending = nil
    local list = available()
    if kind == "menu" then
        avail = list or {}
        if list == nil then say("O jogo ainda nao informou as missoes (espere o save carregar).") end
        cur_page = 1
        if ListMenu then open_list() end
    else
        if list == nil then say("O jogo ainda nao informou as missoes. Espere carregar o save e tente de novo.") return end
        avail = list
        for _, m in avail do
            if m.n and #m.p > 0 then
                if #m.p > 1 then cur_m = m; if ListMenu then open_points() end else start_warp(m, 1) end
                return
            end
        end
        say("Nenhuma missao principal com local disponivel agora.")
    end
end

---------------------------------------------------------------------------
vise.log(string.format("GTA VI Story Mode v1.0.0: %d missoes no catalogo (PAGEUP ou SETA ESQ + Y menu, PAGEDOWN principal)", #M))

vise.on_tick(function(dt)
    local safe_dt = if type(dt) == "number" and dt > 0 and dt < 1 then dt else 0.033
    tick_warp(safe_dt)
    tick_car(safe_dt)

    if ListMenu then
        local ev, row = ListMenu.update()
        if ev == "picked" then
            local act = actions[row]
            view = nil
            if act then act() end
        elseif ev == "back" then
            if view == "points" or view == "cars" then open_list() else view = nil end
        elseif ev == "blocked" then
            say("Essa opcao nao tem local fixo / esta indisponivel.")
        end
    end

    if pending then
        finish_request()
    elseif vise.input.just_pressed(KEY_MENU) or pad_combo() then
        if not ListMenu then say("Menu indisponivel (falta scripts/lib/list_menu_helpers.luau).")
        elseif ListMenu.is_open() then ListMenu.close(); view = nil
        else request("menu") end
    elseif vise.input.just_pressed(KEY_NEXT) then
        request("next")
    end
end)

pcall(function()
    vise.on_unload(function()
        if warp.phase ~= "idle" then
            pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", warp.target, false)
            stop_streaming()
        end
        if ListMenu and ListMenu.is_open() then ListMenu.close() end
    end)
end)
