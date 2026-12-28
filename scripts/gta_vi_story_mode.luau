--!nonstrict
-- GTA VI Story Mode v1.1.1 - missoes disponiveis, chamar carro e ir para casa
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
    { c = 1, key = "home1", p = { -2351.3, -5523.4, 6.0 } },
    { c = 2, key = "home2", p = { -5366.9, 3480.4, 66.8 } },
    { c = 3, key = "home3", p = { -475.1, 1236.5, 7.4 } },
    { c = 4, key = "home4", p = { 1953.4, 1573.6, 4.5 } },
    { c = 5, key = "home5", p = { -7.6, -918.3, 183.4 } },
}

local TEXT = {
    ["en"] = {
        call_car = "Call car",
        mark = "Mark this car as mine",
        my_car = "Call my car",
        last_car = "Call last car",
        home = "Go home: %s",
        home_unknown = "Go home (unknown chapter)",
        none = "No missions available right now",
        noloc = "%s (no location)",
        opt = "Opt: %s",
        next_page = "Next page (%d/%d)",
        prev_page = "Previous page (%d/%d)",
        close = "Close",
        back = "Back",
        point = "%s - point %d",
        home1 = "Jason's house (Ch. 1)",
        home2 = "Port Gellhorn motel (Ch. 2)",
        home3 = "Vice City apartment (Ch. 3)",
        home4 = "Ocean Beach house (Ch. 4)",
        home5 = "Penthouse (Ch. 5)",
        no_fixed = "No fixed location for %s.",
        in_mission = "Finish or quit the current mission before teleporting.",
        no_ped = "Character not available right now.",
        switching = "Character switch in progress, try again.",
        leave_vehicle = "Get out of the vehicle to teleport (use 'Call car' afterwards).",
        going = "Going to: %s",
        going_point = "Going to: %s (point %d/%d)",
        tp_cancel = "Teleport cancelled.",
        car_busy = "A car is already on its way.",
        car_driver = "Someone is driving that car right now.",
        bringing_mine = "Bringing your car...",
        bringing_last = "Bringing your last car...",
        in_vehicle = "You are already in a vehicle.",
        my_car_missing = "Your car isn't loaded in the world right now (too far or stored). Go to it once, or mark another car as yours.",
        last_missing = "The last car you used no longer exists.",
        no_road = "Couldn't find a free street nearby. Move closer to a road and try again.",
        mine_arrived = "Your car is on the street next to you.",
        last_arrived = "Your last car is on the street next to you.",
        mark_enter = "Get in the car you want to mark as yours.",
        mark_fail = "Couldn't read this car's model.",
        mark_done = "This is now this character's car. 'Call my car' will bring it.",
        menu_error = "Couldn't open the list: %s",
        no_story = "This VISE version doesn't report story missions (vise.story unavailable).",
        not_ready_menu = "The game hasn't reported the missions yet (wait for the save to load).",
        not_ready = "The game hasn't reported the missions yet. Wait for the save to load and try again.",
        no_main = "No main mission with a location available right now.",
        blocked = "This option has no fixed location / is unavailable.",
        no_lib = "Menu unavailable (scripts/lib/list_menu_helpers.luau is missing).",
    },
    ["pt"] = {
        call_car = "Chamar carro",
        mark = "Marcar este carro como meu",
        my_car = "Chamar meu carro",
        last_car = "Chamar o último carro",
        home = "Ir para casa: %s",
        home_unknown = "Ir para casa (capítulo desconhecido)",
        none = "Nenhuma missão disponível agora",
        noloc = "%s (sem local)",
        opt = "Opc: %s",
        next_page = "Próxima página (%d/%d)",
        prev_page = "Página anterior (%d/%d)",
        close = "Fechar",
        back = "Voltar",
        point = "%s - ponto %d",
        home1 = "Casa do Jason (Cap. 1)",
        home2 = "Motel em Port Gellhorn (Cap. 2)",
        home3 = "Apartamento em Vice City (Cap. 3)",
        home4 = "Casa em Ocean Beach (Cap. 4)",
        home5 = "Cobertura (Cap. 5)",
        no_fixed = "Sem local fixo para %s.",
        in_mission = "Termine ou saia da missão atual antes de teleportar.",
        no_ped = "Personagem indisponível agora.",
        switching = "Troca de personagem em andamento, tente de novo.",
        leave_vehicle = "Saia do veículo para teleportar (use 'Chamar carro' depois).",
        going = "Indo para: %s",
        going_point = "Indo para: %s (ponto %d/%d)",
        tp_cancel = "Teleporte cancelado.",
        car_busy = "Já tem um carro a caminho.",
        car_driver = "Tem alguém dirigindo esse carro agora.",
        bringing_mine = "Trazendo seu carro...",
        bringing_last = "Trazendo o último carro...",
        in_vehicle = "Você já está em um veículo.",
        my_car_missing = "Seu carro não está carregado no mundo agora (longe ou guardado). Vá até ele uma vez, ou marque outro carro como seu.",
        last_missing = "O último carro que você usou não existe mais.",
        no_road = "Não achei uma rua livre aqui perto. Vá para perto de uma rua e tente de novo.",
        mine_arrived = "Seu carro está na rua ao lado.",
        last_arrived = "O último carro está na rua ao lado.",
        mark_enter = "Entre no carro que você quer marcar como seu.",
        mark_fail = "Não consegui ler o modelo deste carro.",
        mark_done = "Este agora é o carro deste personagem. 'Chamar meu carro' vai trazer ele.",
        menu_error = "Erro ao abrir a lista: %s",
        no_story = "Este VISE não informa as missões da história (vise.story indisponível).",
        not_ready_menu = "O jogo ainda não informou as missões (espere o save carregar).",
        not_ready = "O jogo ainda não informou as missões. Espere o save carregar e tente de novo.",
        no_main = "Nenhuma missão principal com local disponível agora.",
        blocked = "Essa opção não tem local fixo / está indisponível.",
        no_lib = "Menu indisponível (falta scripts/lib/list_menu_helpers.luau).",
    },
    ["es"] = {
        call_car = "Llamar coche",
        mark = "Marcar este coche como mío",
        my_car = "Llamar a mi coche",
        last_car = "Llamar al último coche",
        home = "Ir a casa: %s",
        home_unknown = "Ir a casa (capítulo desconocido)",
        none = "No hay misiones disponibles ahora",
        noloc = "%s (sin ubicación)",
        opt = "Opc: %s",
        next_page = "Página siguiente (%d/%d)",
        prev_page = "Página anterior (%d/%d)",
        close = "Cerrar",
        back = "Volver",
        point = "%s - punto %d",
        home1 = "Casa de Jason (Cap. 1)",
        home2 = "Motel en Port Gellhorn (Cap. 2)",
        home3 = "Apartamento en Vice City (Cap. 3)",
        home4 = "Casa en Ocean Beach (Cap. 4)",
        home5 = "Ático (Cap. 5)",
        no_fixed = "Sin ubicación fija para %s.",
        in_mission = "Termina o abandona la misión actual antes de teletransportarte.",
        no_ped = "Personaje no disponible ahora.",
        switching = "Cambio de personaje en curso, inténtalo de nuevo.",
        leave_vehicle = "Bájate del vehículo para teletransportarte (usa 'Llamar coche' después).",
        going = "Yendo a: %s",
        going_point = "Yendo a: %s (punto %d/%d)",
        tp_cancel = "Teletransporte cancelado.",
        car_busy = "Ya hay un coche en camino.",
        car_driver = "Alguien está conduciendo ese coche ahora.",
        bringing_mine = "Trayendo tu coche...",
        bringing_last = "Trayendo el último coche...",
        in_vehicle = "Ya estás en un vehículo.",
        my_car_missing = "Tu coche no está cargado en el mundo ahora (lejos o guardado). Ve hasta él una vez o marca otro coche como tuyo.",
        last_missing = "El último coche que usaste ya no existe.",
        no_road = "No encontré una calle libre cerca. Acércate a una carretera e inténtalo de nuevo.",
        mine_arrived = "Tu coche está en la calle de al lado.",
        last_arrived = "El último coche está en la calle de al lado.",
        mark_enter = "Sube al coche que quieres marcar como tuyo.",
        mark_fail = "No pude leer el modelo de este coche.",
        mark_done = "Ahora este es el coche de este personaje. 'Llamar a mi coche' lo traerá.",
        menu_error = "Error al abrir la lista: %s",
        no_story = "Este VISE no informa las misiones de la historia (vise.story no disponible).",
        not_ready_menu = "El juego aún no ha informado las misiones (espera a que cargue la partida).",
        not_ready = "El juego aún no ha informado las misiones. Espera a que cargue la partida e inténtalo de nuevo.",
        no_main = "No hay ninguna misión principal con ubicación disponible ahora.",
        blocked = "Esta opción no tiene ubicación fija / no está disponible.",
        no_lib = "Menú no disponible (falta scripts/lib/list_menu_helpers.luau).",
    },
    ["fr"] = {
        call_car = "Appeler une voiture",
        mark = "Marquer cette voiture comme la mienne",
        my_car = "Appeler ma voiture",
        last_car = "Appeler la dernière voiture",
        home = "Rentrer : %s",
        home_unknown = "Rentrer (chapitre inconnu)",
        none = "Aucune mission disponible pour l'instant",
        noloc = "%s (sans lieu)",
        opt = "Opt : %s",
        next_page = "Page suivante (%d/%d)",
        prev_page = "Page précédente (%d/%d)",
        close = "Fermer",
        back = "Retour",
        point = "%s - point %d",
        home1 = "Maison de Jason (Ch. 1)",
        home2 = "Motel de Port Gellhorn (Ch. 2)",
        home3 = "Appartement à Vice City (Ch. 3)",
        home4 = "Maison à Ocean Beach (Ch. 4)",
        home5 = "Penthouse (Ch. 5)",
        no_fixed = "Pas de lieu fixe pour %s.",
        in_mission = "Terminez ou quittez la mission en cours avant de vous téléporter.",
        no_ped = "Personnage indisponible pour l'instant.",
        switching = "Changement de personnage en cours, réessayez.",
        leave_vehicle = "Sortez du véhicule pour vous téléporter (utilisez 'Appeler une voiture' ensuite).",
        going = "Direction : %s",
        going_point = "Direction : %s (point %d/%d)",
        tp_cancel = "Téléportation annulée.",
        car_busy = "Une voiture est déjà en route.",
        car_driver = "Quelqu'un conduit cette voiture en ce moment.",
        bringing_mine = "Votre voiture arrive...",
        bringing_last = "La dernière voiture arrive...",
        in_vehicle = "Vous êtes déjà dans un véhicule.",
        my_car_missing = "Votre voiture n'est pas chargée dans le monde (trop loin ou rangée). Allez-y une fois, ou marquez une autre voiture comme la vôtre.",
        last_missing = "La dernière voiture utilisée n'existe plus.",
        no_road = "Aucune rue libre à proximité. Approchez-vous d'une route et réessayez.",
        mine_arrived = "Votre voiture est dans la rue à côté.",
        last_arrived = "La dernière voiture est dans la rue à côté.",
        mark_enter = "Montez dans la voiture que vous voulez marquer comme la vôtre.",
        mark_fail = "Impossible de lire le modèle de cette voiture.",
        mark_done = "C'est maintenant la voiture de ce personnage. 'Appeler ma voiture' l'amènera.",
        menu_error = "Impossible d'ouvrir la liste : %s",
        no_story = "Cette version de VISE n'indique pas les missions de l'histoire (vise.story indisponible).",
        not_ready_menu = "Le jeu n'a pas encore indiqué les missions (attendez le chargement de la sauvegarde).",
        not_ready = "Le jeu n'a pas encore indiqué les missions. Attendez le chargement de la sauvegarde et réessayez.",
        no_main = "Aucune mission principale avec un lieu disponible pour l'instant.",
        blocked = "Cette option n'a pas de lieu fixe / est indisponible.",
        no_lib = "Menu indisponible (scripts/lib/list_menu_helpers.luau manquant).",
    },
    ["de"] = {
        call_car = "Auto rufen",
        mark = "Dieses Auto als meins markieren",
        my_car = "Mein Auto rufen",
        last_car = "Letztes Auto rufen",
        home = "Nach Hause: %s",
        home_unknown = "Nach Hause (Kapitel unbekannt)",
        none = "Gerade keine Missionen verfügbar",
        noloc = "%s (kein Ort)",
        opt = "Opt: %s",
        next_page = "Nächste Seite (%d/%d)",
        prev_page = "Vorherige Seite (%d/%d)",
        close = "Schließen",
        back = "Zurück",
        point = "%s - Punkt %d",
        home1 = "Jasons Haus (Kap. 1)",
        home2 = "Motel in Port Gellhorn (Kap. 2)",
        home3 = "Wohnung in Vice City (Kap. 3)",
        home4 = "Haus in Ocean Beach (Kap. 4)",
        home5 = "Penthouse (Kap. 5)",
        no_fixed = "Kein fester Ort für %s.",
        in_mission = "Beende oder verlasse die aktuelle Mission, bevor du dich teleportierst.",
        no_ped = "Figur gerade nicht verfügbar.",
        switching = "Figurenwechsel läuft, versuch es noch einmal.",
        leave_vehicle = "Steig aus dem Fahrzeug aus, um dich zu teleportieren (danach 'Auto rufen' nutzen).",
        going = "Unterwegs zu: %s",
        going_point = "Unterwegs zu: %s (Punkt %d/%d)",
        tp_cancel = "Teleport abgebrochen.",
        car_busy = "Ein Auto ist schon unterwegs.",
        car_driver = "Gerade fährt jemand dieses Auto.",
        bringing_mine = "Dein Auto kommt...",
        bringing_last = "Das letzte Auto kommt...",
        in_vehicle = "Du sitzt bereits in einem Fahrzeug.",
        my_car_missing = "Dein Auto ist gerade nicht in der Welt geladen (zu weit weg oder abgestellt). Geh einmal hin oder markiere ein anderes Auto als deins.",
        last_missing = "Das zuletzt benutzte Auto existiert nicht mehr.",
        no_road = "Keine freie Straße in der Nähe gefunden. Geh näher an eine Straße und versuch es erneut.",
        mine_arrived = "Dein Auto steht auf der Straße nebenan.",
        last_arrived = "Das letzte Auto steht auf der Straße nebenan.",
        mark_enter = "Steig in das Auto, das du als deins markieren willst.",
        mark_fail = "Das Modell dieses Autos konnte nicht gelesen werden.",
        mark_done = "Das ist jetzt das Auto dieser Figur. 'Mein Auto rufen' bringt es her.",
        menu_error = "Liste konnte nicht geöffnet werden: %s",
        no_story = "Diese VISE-Version meldet keine Story-Missionen (vise.story nicht verfügbar).",
        not_ready_menu = "Das Spiel hat die Missionen noch nicht gemeldet (warte, bis der Spielstand geladen ist).",
        not_ready = "Das Spiel hat die Missionen noch nicht gemeldet. Warte, bis der Spielstand geladen ist, und versuch es erneut.",
        no_main = "Gerade keine Hauptmission mit Ort verfügbar.",
        blocked = "Diese Option hat keinen festen Ort / ist nicht verfügbar.",
        no_lib = "Menü nicht verfügbar (scripts/lib/list_menu_helpers.luau fehlt).",
    },
    ["it"] = {
        call_car = "Chiama auto",
        mark = "Segna quest'auto come mia",
        my_car = "Chiama la mia auto",
        last_car = "Chiama l'ultima auto",
        home = "Torna a casa: %s",
        home_unknown = "Torna a casa (capitolo sconosciuto)",
        none = "Nessuna missione disponibile ora",
        noloc = "%s (senza luogo)",
        opt = "Opz: %s",
        next_page = "Pagina successiva (%d/%d)",
        prev_page = "Pagina precedente (%d/%d)",
        close = "Chiudi",
        back = "Indietro",
        point = "%s - punto %d",
        home1 = "Casa di Jason (Cap. 1)",
        home2 = "Motel a Port Gellhorn (Cap. 2)",
        home3 = "Appartamento a Vice City (Cap. 3)",
        home4 = "Casa a Ocean Beach (Cap. 4)",
        home5 = "Attico (Cap. 5)",
        no_fixed = "Nessun luogo fisso per %s.",
        in_mission = "Completa o abbandona la missione in corso prima di teletrasportarti.",
        no_ped = "Personaggio non disponibile ora.",
        switching = "Cambio personaggio in corso, riprova.",
        leave_vehicle = "Scendi dal veicolo per teletrasportarti (poi usa 'Chiama auto').",
        going = "Verso: %s",
        going_point = "Verso: %s (punto %d/%d)",
        tp_cancel = "Teletrasporto annullato.",
        car_busy = "Un'auto è già in arrivo.",
        car_driver = "Qualcuno sta guidando quell'auto in questo momento.",
        bringing_mine = "Arriva la tua auto...",
        bringing_last = "Arriva l'ultima auto...",
        in_vehicle = "Sei già su un veicolo.",
        my_car_missing = "La tua auto non è caricata nel mondo ora (troppo lontana o parcheggiata). Raggiungila una volta, o segna un'altra auto come tua.",
        last_missing = "L'ultima auto che hai usato non esiste più.",
        no_road = "Nessuna strada libera qui vicino. Avvicinati a una strada e riprova.",
        mine_arrived = "La tua auto è nella strada accanto.",
        last_arrived = "L'ultima auto è nella strada accanto.",
        mark_enter = "Sali sull'auto che vuoi segnare come tua.",
        mark_fail = "Impossibile leggere il modello di quest'auto.",
        mark_done = "Ora questa è l'auto di questo personaggio. 'Chiama la mia auto' la porterà qui.",
        menu_error = "Impossibile aprire l'elenco: %s",
        no_story = "Questa versione di VISE non indica le missioni della storia (vise.story non disponibile).",
        not_ready_menu = "Il gioco non ha ancora indicato le missioni (attendi il caricamento del salvataggio).",
        not_ready = "Il gioco non ha ancora indicato le missioni. Attendi il caricamento del salvataggio e riprova.",
        no_main = "Nessuna missione principale con un luogo disponibile ora.",
        blocked = "Questa opzione non ha un luogo fisso / non è disponibile.",
        no_lib = "Menu non disponibile (manca scripts/lib/list_menu_helpers.luau).",
    },
    ["pl"] = {
        call_car = "Wezwij auto",
        mark = "Oznacz to auto jako moje",
        my_car = "Wezwij moje auto",
        last_car = "Wezwij ostatnie auto",
        home = "Do domu: %s",
        home_unknown = "Do domu (nieznany rozdział)",
        none = "Brak dostępnych misji",
        noloc = "%s (brak miejsca)",
        opt = "Opc: %s",
        next_page = "Następna strona (%d/%d)",
        prev_page = "Poprzednia strona (%d/%d)",
        close = "Zamknij",
        back = "Wróć",
        point = "%s - punkt %d",
        home1 = "Dom Jasona (Rozdz. 1)",
        home2 = "Motel w Port Gellhorn (Rozdz. 2)",
        home3 = "Mieszkanie w Vice City (Rozdz. 3)",
        home4 = "Dom w Ocean Beach (Rozdz. 4)",
        home5 = "Penthouse (Rozdz. 5)",
        no_fixed = "Brak stałego miejsca dla %s.",
        in_mission = "Ukończ lub przerwij bieżącą misję przed teleportacją.",
        no_ped = "Postać jest teraz niedostępna.",
        switching = "Trwa zmiana postaci, spróbuj ponownie.",
        leave_vehicle = "Wysiądź z pojazdu, aby się teleportować (potem użyj 'Wezwij auto').",
        going = "Cel: %s",
        going_point = "Cel: %s (punkt %d/%d)",
        tp_cancel = "Teleportacja anulowana.",
        car_busy = "Auto jest już w drodze.",
        car_driver = "Ktoś teraz prowadzi to auto.",
        bringing_mine = "Twoje auto jedzie...",
        bringing_last = "Ostatnie auto jedzie...",
        in_vehicle = "Już jesteś w pojeździe.",
        my_car_missing = "Twoje auto nie jest teraz wczytane w świecie (za daleko lub w garażu). Podejdź do niego raz albo oznacz inne auto jako swoje.",
        last_missing = "Ostatnie użyte auto już nie istnieje.",
        no_road = "Nie znaleziono wolnej ulicy w pobliżu. Podejdź bliżej drogi i spróbuj ponownie.",
        mine_arrived = "Twoje auto stoi na ulicy obok.",
        last_arrived = "Ostatnie auto stoi na ulicy obok.",
        mark_enter = "Wsiądź do auta, które chcesz oznaczyć jako swoje.",
        mark_fail = "Nie udało się odczytać modelu tego auta.",
        mark_done = "To jest teraz auto tej postaci. 'Wezwij moje auto' je przyprowadzi.",
        menu_error = "Nie udało się otworzyć listy: %s",
        no_story = "Ta wersja VISE nie podaje misji fabularnych (vise.story niedostępne).",
        not_ready_menu = "Gra jeszcze nie podała misji (poczekaj na wczytanie zapisu).",
        not_ready = "Gra jeszcze nie podała misji. Poczekaj na wczytanie zapisu i spróbuj ponownie.",
        no_main = "Brak dostępnej misji głównej z miejscem.",
        blocked = "Ta opcja nie ma stałego miejsca / jest niedostępna.",
        no_lib = "Menu niedostępne (brak scripts/lib/list_menu_helpers.luau).",
    },
    ["ru"] = {
        call_car = "Вызвать машину",
        mark = "Отметить эту машину как мою",
        my_car = "Вызвать мою машину",
        last_car = "Вызвать последнюю машину",
        home = "Домой: %s",
        home_unknown = "Домой (глава неизвестна)",
        none = "Сейчас нет доступных миссий",
        noloc = "%s (нет места)",
        opt = "Доп.: %s",
        next_page = "Следующая страница (%d/%d)",
        prev_page = "Предыдущая страница (%d/%d)",
        close = "Закрыть",
        back = "Назад",
        point = "%s - точка %d",
        home1 = "Дом Джейсона (гл. 1)",
        home2 = "Мотель в Порт-Геллхорне (гл. 2)",
        home3 = "Квартира в Вайс-Сити (гл. 3)",
        home4 = "Дом в Оушен-Бич (гл. 4)",
        home5 = "Пентхаус (гл. 5)",
        no_fixed = "Для «%s» нет постоянного места.",
        in_mission = "Завершите или покиньте текущую миссию перед телепортом.",
        no_ped = "Персонаж сейчас недоступен.",
        switching = "Идёт смена персонажа, попробуйте ещё раз.",
        leave_vehicle = "Выйдите из транспорта, чтобы телепортироваться (потом используйте «Вызвать машину»).",
        going = "Направляемся: %s",
        going_point = "Направляемся: %s (точка %d/%d)",
        tp_cancel = "Телепорт отменён.",
        car_busy = "Машина уже едет.",
        car_driver = "Этой машиной сейчас кто-то управляет.",
        bringing_mine = "Ваша машина едет...",
        bringing_last = "Последняя машина едет...",
        in_vehicle = "Вы уже в транспорте.",
        my_car_missing = "Ваша машина сейчас не загружена в мире (далеко или в гараже). Подойдите к ней один раз или отметьте другую машину как свою.",
        last_missing = "Последней использованной машины больше нет.",
        no_road = "Поблизости нет свободной улицы. Подойдите ближе к дороге и попробуйте снова.",
        mine_arrived = "Ваша машина на соседней улице.",
        last_arrived = "Последняя машина на соседней улице.",
        mark_enter = "Сядьте в машину, которую хотите отметить как свою.",
        mark_fail = "Не удалось определить модель машины.",
        mark_done = "Теперь это машина этого персонажа. «Вызвать мою машину» пригонит её.",
        menu_error = "Не удалось открыть список: %s",
        no_story = "Эта версия VISE не сообщает сюжетные миссии (vise.story недоступен).",
        not_ready_menu = "Игра ещё не сообщила миссии (дождитесь загрузки сохранения).",
        not_ready = "Игра ещё не сообщила миссии. Дождитесь загрузки сохранения и попробуйте снова.",
        no_main = "Сейчас нет доступной основной миссии с местом.",
        blocked = "У этого пункта нет постоянного места / он недоступен.",
        no_lib = "Меню недоступно (нет scripts/lib/list_menu_helpers.luau).",
    },
    ["ja"] = {
        call_car = "車を呼ぶ",
        mark = "この車を自分の車に設定",
        my_car = "自分の車を呼ぶ",
        last_car = "最後に乗った車を呼ぶ",
        home = "家に帰る：%s",
        home_unknown = "家に帰る（チャプター不明）",
        none = "現在利用できるミッションはありません",
        noloc = "%s（場所なし）",
        opt = "任意：%s",
        next_page = "次のページ (%d/%d)",
        prev_page = "前のページ (%d/%d)",
        close = "閉じる",
        back = "戻る",
        point = "%s - 地点 %d",
        home1 = "ジェイソンの家（第1章）",
        home2 = "ポート・ゲルホーンのモーテル（第2章）",
        home3 = "バイスシティのアパート（第3章）",
        home4 = "オーシャンビーチの家（第4章）",
        home5 = "ペントハウス（第5章）",
        no_fixed = "%s には固定の場所がありません。",
        in_mission = "テレポートする前に現在のミッションを完了または中断してください。",
        no_ped = "現在キャラクターを利用できません。",
        switching = "キャラクター切り替え中です。もう一度お試しください。",
        leave_vehicle = "テレポートするには車両から降りてください（その後「車を呼ぶ」を使用）。",
        going = "移動先：%s",
        going_point = "移動先：%s（地点 %d/%d）",
        tp_cancel = "テレポートをキャンセルしました。",
        car_busy = "車はすでに向かっています。",
        car_driver = "その車は今誰かが運転しています。",
        bringing_mine = "自分の車を呼んでいます...",
        bringing_last = "最後に乗った車を呼んでいます...",
        in_vehicle = "すでに車両に乗っています。",
        my_car_missing = "自分の車が現在ワールドに読み込まれていません（遠すぎるか保管中）。一度車のところへ行くか、別の車を自分の車に設定してください。",
        last_missing = "最後に乗った車はもう存在しません。",
        no_road = "近くに空いている道路が見つかりません。道路の近くに移動して再度お試しください。",
        mine_arrived = "自分の車がすぐそばの道路にあります。",
        last_arrived = "最後に乗った車がすぐそばの道路にあります。",
        mark_enter = "自分の車に設定したい車に乗ってください。",
        mark_fail = "この車のモデルを読み取れませんでした。",
        mark_done = "この車をこのキャラクターの車に設定しました。「自分の車を呼ぶ」で呼べます。",
        menu_error = "リストを開けませんでした：%s",
        no_story = "このVISEはストーリーミッションを報告しません（vise.story が利用不可）。",
        not_ready_menu = "ゲームがまだミッションを報告していません（セーブの読み込みを待ってください）。",
        not_ready = "ゲームがまだミッションを報告していません。セーブの読み込みを待ってから再度お試しください。",
        no_main = "現在、場所のあるメインミッションはありません。",
        blocked = "この項目には固定の場所がないか、利用できません。",
        no_lib = "メニューを利用できません（scripts/lib/list_menu_helpers.luau がありません）。",
    },
    ["ko"] = {
        call_car = "차량 호출",
        mark = "이 차를 내 차로 지정",
        my_car = "내 차 호출",
        last_car = "마지막 차량 호출",
        home = "집으로: %s",
        home_unknown = "집으로 (챕터 알 수 없음)",
        none = "지금 진행할 수 있는 미션이 없습니다",
        noloc = "%s (위치 없음)",
        opt = "선택: %s",
        next_page = "다음 페이지 (%d/%d)",
        prev_page = "이전 페이지 (%d/%d)",
        close = "닫기",
        back = "뒤로",
        point = "%s - 지점 %d",
        home1 = "제이슨의 집 (1장)",
        home2 = "포트 겔혼 모텔 (2장)",
        home3 = "바이스 시티 아파트 (3장)",
        home4 = "오션 비치 집 (4장)",
        home5 = "펜트하우스 (5장)",
        no_fixed = "%s에는 고정 위치가 없습니다.",
        in_mission = "순간이동하기 전에 현재 미션을 완료하거나 중단하세요.",
        no_ped = "지금은 캐릭터를 사용할 수 없습니다.",
        switching = "캐릭터 전환 중입니다. 다시 시도하세요.",
        leave_vehicle = "순간이동하려면 차량에서 내리세요 (그다음 '차량 호출' 사용).",
        going = "이동 중: %s",
        going_point = "이동 중: %s (지점 %d/%d)",
        tp_cancel = "순간이동이 취소되었습니다.",
        car_busy = "차량이 이미 오고 있습니다.",
        car_driver = "지금 누군가 그 차를 운전하고 있습니다.",
        bringing_mine = "내 차를 부르는 중...",
        bringing_last = "마지막 차량을 부르는 중...",
        in_vehicle = "이미 차량에 타고 있습니다.",
        my_car_missing = "내 차가 지금 월드에 로드되어 있지 않습니다 (너무 멀거나 보관 중). 한 번 차로 가거나 다른 차를 내 차로 지정하세요.",
        last_missing = "마지막으로 사용한 차량이 더 이상 존재하지 않습니다.",
        no_road = "근처에 빈 도로가 없습니다. 도로 가까이 가서 다시 시도하세요.",
        mine_arrived = "내 차가 옆 도로에 있습니다.",
        last_arrived = "마지막 차량이 옆 도로에 있습니다.",
        mark_enter = "내 차로 지정할 차에 타세요.",
        mark_fail = "이 차의 모델을 읽을 수 없습니다.",
        mark_done = "이제 이 차가 이 캐릭터의 차입니다. '내 차 호출'로 불러올 수 있습니다.",
        menu_error = "목록을 열 수 없습니다: %s",
        no_story = "이 VISE 버전은 스토리 미션을 알려주지 않습니다 (vise.story 사용 불가).",
        not_ready_menu = "게임이 아직 미션을 알려주지 않았습니다 (세이브가 로드될 때까지 기다리세요).",
        not_ready = "게임이 아직 미션을 알려주지 않았습니다. 세이브가 로드된 뒤 다시 시도하세요.",
        no_main = "지금 위치가 있는 메인 미션이 없습니다.",
        blocked = "이 항목은 고정 위치가 없거나 사용할 수 없습니다.",
        no_lib = "메뉴를 사용할 수 없습니다 (scripts/lib/list_menu_helpers.luau 없음).",
    },
    ["zh-hans"] = {
        call_car = "叫车",
        mark = "将这辆车设为我的车",
        my_car = "叫来我的车",
        last_car = "叫来上一辆车",
        home = "回家：%s",
        home_unknown = "回家（章节未知）",
        none = "当前没有可用任务",
        noloc = "%s（无地点）",
        opt = "可选：%s",
        next_page = "下一页 (%d/%d)",
        prev_page = "上一页 (%d/%d)",
        close = "关闭",
        back = "返回",
        point = "%s - 地点 %d",
        home1 = "杰森的房子（第1章）",
        home2 = "盖尔霍恩港汽车旅馆（第2章）",
        home3 = "罪恶都市公寓（第3章）",
        home4 = "海洋海滩住宅（第4章）",
        home5 = "顶层公寓（第5章）",
        no_fixed = "%s 没有固定地点。",
        in_mission = "传送前请先完成或退出当前任务。",
        no_ped = "当前无法使用角色。",
        switching = "正在切换角色，请重试。",
        leave_vehicle = "请先下车再传送（之后可使用“叫车”）。",
        going = "前往：%s",
        going_point = "前往：%s（地点 %d/%d）",
        tp_cancel = "传送已取消。",
        car_busy = "已有车辆正在赶来。",
        car_driver = "现在有人正在驾驶那辆车。",
        bringing_mine = "正在叫来你的车...",
        bringing_last = "正在叫来上一辆车...",
        in_vehicle = "你已经在车上了。",
        my_car_missing = "你的车当前未加载在世界中（太远或已停放）。请先去车那里一次，或将另一辆车设为你的车。",
        last_missing = "你上一次使用的车辆已不存在。",
        no_road = "附近找不到空闲的道路。请靠近道路后重试。",
        mine_arrived = "你的车就在旁边的路上。",
        last_arrived = "上一辆车就在旁边的路上。",
        mark_enter = "请坐进你想设为自己车辆的车。",
        mark_fail = "无法读取这辆车的型号。",
        mark_done = "这辆车现在是该角色的车。“叫来我的车”会把它带来。",
        menu_error = "无法打开列表：%s",
        no_story = "此版本的 VISE 不提供剧情任务信息（vise.story 不可用）。",
        not_ready_menu = "游戏尚未提供任务信息（请等待存档加载）。",
        not_ready = "游戏尚未提供任务信息。请等待存档加载后重试。",
        no_main = "当前没有带地点的主线任务。",
        blocked = "此选项没有固定地点或不可用。",
        no_lib = "菜单不可用（缺少 scripts/lib/list_menu_helpers.luau）。",
    },
    ["zh-hant"] = {
        call_car = "叫車",
        mark = "將這輛車設為我的車",
        my_car = "叫來我的車",
        last_car = "叫來上一輛車",
        home = "回家：%s",
        home_unknown = "回家（章節未知）",
        none = "目前沒有可用任務",
        noloc = "%s（無地點）",
        opt = "可選：%s",
        next_page = "下一頁 (%d/%d)",
        prev_page = "上一頁 (%d/%d)",
        close = "關閉",
        back = "返回",
        point = "%s - 地點 %d",
        home1 = "傑森的房子（第1章）",
        home2 = "蓋爾霍恩港汽車旅館（第2章）",
        home3 = "罪惡城公寓（第3章）",
        home4 = "海洋海灘住宅（第4章）",
        home5 = "頂樓公寓（第5章）",
        no_fixed = "%s 沒有固定地點。",
        in_mission = "傳送前請先完成或退出目前任務。",
        no_ped = "目前無法使用角色。",
        switching = "正在切換角色，請重試。",
        leave_vehicle = "請先下車再傳送（之後可使用「叫車」）。",
        going = "前往：%s",
        going_point = "前往：%s（地點 %d/%d）",
        tp_cancel = "傳送已取消。",
        car_busy = "已有車輛正在趕來。",
        car_driver = "現在有人正在駕駛那輛車。",
        bringing_mine = "正在叫來你的車...",
        bringing_last = "正在叫來上一輛車...",
        in_vehicle = "你已經在車上了。",
        my_car_missing = "你的車目前未載入於世界中（太遠或已停放）。請先去車那裡一次，或將另一輛車設為你的車。",
        last_missing = "你上一次使用的車輛已不存在。",
        no_road = "附近找不到空的道路。請靠近道路後重試。",
        mine_arrived = "你的車就在旁邊的路上。",
        last_arrived = "上一輛車就在旁邊的路上。",
        mark_enter = "請坐進你想設為自己車輛的車。",
        mark_fail = "無法讀取這輛車的型號。",
        mark_done = "這輛車現在是該角色的車。「叫來我的車」會把它帶來。",
        menu_error = "無法開啟清單：%s",
        no_story = "此版本的 VISE 不提供劇情任務資訊（vise.story 無法使用）。",
        not_ready_menu = "遊戲尚未提供任務資訊（請等待存檔載入）。",
        not_ready = "遊戲尚未提供任務資訊。請等待存檔載入後重試。",
        no_main = "目前沒有帶地點的主線任務。",
        blocked = "此選項沒有固定地點或無法使用。",
        no_lib = "選單無法使用（缺少 scripts/lib/list_menu_helpers.luau）。",
    },
}
local LOCALE_NAMES = {
    ["en"] = { "en", "en-us", "en-gb", "en-au", "en-ca", "en-in", "en-ie", "en-nz", "en-za", "en-sg", "american", "english" },
    ["pt"] = { "pt", "pt-br", "pt-pt", "portuguese", "brazilian" },
    ["es"] = { "es", "es-es", "es-mx", "es-419", "es-ar", "es-co", "es-cl", "es-pe", "es-us", "es-ve", "spanish", "mexican" },
    ["fr"] = { "fr", "fr-fr", "fr-ca", "fr-be", "fr-ch", "french" },
    ["de"] = { "de", "de-de", "de-at", "de-ch", "german" },
    ["it"] = { "it", "it-it", "it-ch", "italian" },
    ["pl"] = { "pl", "pl-pl", "polish" },
    ["ru"] = { "ru", "ru-ru", "russian" },
    ["ja"] = { "ja", "ja-jp", "japanese" },
    ["ko"] = { "ko", "ko-kr", "korean" },
    ["zh-hans"] = { "zh", "zh-cn", "zh-hans", "zh-sg", "zh-hans-cn", "chs", "chinesesimp", "chinese_simplified" },
    ["zh-hant"] = { "zh-tw", "zh-hant", "zh-hk", "zh-mo", "zh-hant-tw", "cht", "chinese", "chinese_traditional" },
}

-- idioma do jogo: LOCALIZATION::GET_CURRENT_LANGUAGE devolve o JOAAT do nome
-- da localidade ("en", "pt-br", "fr-fr"...). Sem correspondencia: ingles.
local function joaat(s: string): number
    local h = 0
    for i = 1, #s do
        h = bit32.band(h + string.byte(string.lower(s), i), 0xFFFFFFFF)
        h = bit32.band(h + bit32.lshift(h, 10), 0xFFFFFFFF)
        h = bit32.bxor(h, bit32.rshift(h, 6))
    end
    h = bit32.band(h + bit32.lshift(h, 3), 0xFFFFFFFF)
    h = bit32.bxor(h, bit32.rshift(h, 11))
    h = bit32.band(h + bit32.lshift(h, 15), 0xFFFFFFFF)
    return h
end

local LANG_BY_HASH = {}
for lang, names in LOCALE_NAMES do
    for _, n in names do LANG_BY_HASH[joaat(n)] = lang end
end

local LANG = "en"
local lang_logged = nil
-- le o idioma do jogo; chamado ao carregar e sempre que o menu abre,
-- para acompanhar quando o jogador troca o idioma nas configuracoes
local function detect_lang()
    local ok, h = pcall(vise.native.call, "LOCALIZATION::GET_CURRENT_LANGUAGE", "->u32")
    if ok and type(h) == "number" then
        h = h % 4294967296
        LANG = LANG_BY_HASH[h] or "en"
        if lang_logged ~= h then
            lang_logged = h
            vise.log(string.format("GTA VI Story Mode: idioma do jogo 0x%08X -> %s", h, LANG))
        end
    elseif lang_logged ~= -1 then
        lang_logged = -1
        vise.log("GTA VI Story Mode: nao consegui ler o idioma do jogo, usando ingles")
    end
end

local function tr(key: string, ...): string
    local s = (TEXT[LANG] or TEXT.en)[key] or TEXT.en[key] or key
    if select("#", ...) > 0 then return string.format(s, ...) end
    return s
end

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
    return if m.n then string.format("%d. %s", m.n, m.name) else tr("opt", m.name)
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
    if not pt then say(tr("no_fixed", m.name)) return end
    if in_mission() then say(tr("in_mission")) return end
    local ped = player_ped()
    if not ped then say(tr("no_ped")) return end
    local ok_sw, sw = pcall(vise.native.call, "STREAMING::IS_PLAYER_SWITCH_IN_PROGRESS", "->b")
    if ok_sw and sw == true then say(tr("switching")) return end
    if warp.phase ~= "idle" then
        pcall(vise.native.call, "ENTITY::FREEZE_ENTITY_POSITION", "h,b->", warp.target, false)
        stop_streaming()
    end
    local okv, inveh = pcall(vise.native.call, "PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false)
    if okv and inveh == true then say(tr("leave_vehicle")) return end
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
    say(if #m.p > 1 then tr("going_point", m.name, idx or 1, #m.p) else tr("going", m.name))
end

local function tick_warp(dt)
    if warp.phase == "idle" then return end
    local tg = warp.target
    local ok_e, ex = pcall(vise.native.call, "ENTITY::DOES_ENTITY_EXIST", "h->b", tg)
    if not ok_e or ex ~= true then
        stop_streaming(); warp = { phase = "idle" }; say(tr("tp_cancel")) return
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
    if car.phase ~= "idle" then say(tr("car_busy")) return end
    if not driver_free(veh) then say(tr("car_driver")) return end
    car = { phase = "road", veh = veh, batch = 0, t = 0, what = what }
    say(tr(if what == "last" then "bringing_last" else "bringing_mine"))
end

local function call_my_car()
    local ped = player_ped()
    if not ped then say(tr("no_ped")) return end
    if current_vehicle(ped) then say(tr("in_vehicle")) return end
    local veh = find_my_car(ped)
    if not veh then
        say(tr("my_car_missing"))
        return
    end
    bring(veh, "mine")
end

local function call_last_car()
    local ped = player_ped()
    if not ped then say(tr("no_ped")) return end
    if current_vehicle(ped) then say(tr("in_vehicle")) return end
    local okl, last = pcall(vise.native.call, "PLAYER::GET_PLAYERS_LAST_VEHICLE", "->h")
    if not (okl and exists(last)) then say(tr("last_missing")) return end
    bring(last, "last")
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
        say(tr("no_road"))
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
    say(tr(if what == "last" then "last_arrived" else "mine_arrived"))
end

local function mark_current_car()
    local ped = player_ped()
    if not ped then return end
    local veh = current_vehicle(ped)
    if not veh then say(tr("mark_enter")) return end
    local m = model_of(veh)
    if not m then say(tr("mark_fail")) return end
    local key = char_key(ped)
    vise.storage.set("car_" .. key, m)
    my_car[key] = veh
    say(tr("mark_done"))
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
    if not ok then say(tr("menu_error", tostring(err))) end
end

local open_list, open_points

local function open_cars()
    view = "cars"
    open({ tr("my_car"), tr("last_car"), tr("back") },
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
    start_warp({ name = tr(h.key), p = { h.p } }, 1)
end

function open_list()
    view = "list"
    local pages = math.max(1, math.ceil(#avail / PAGE))
    cur_page = math.clamp(cur_page, 1, pages)
    local rows, acts = {}, {}
    if ped_in_vehicle() then
        table.insert(rows, tr("mark"))
        table.insert(acts, mark_current_car)
    else
        table.insert(rows, tr("call_car"))
        table.insert(acts, function() open_cars() end)
    end
    local home = home_for_now()
    if home then
        table.insert(rows, tr("home", tr(home.key)))
        table.insert(acts, function() go_home(home) end)
    else
        table.insert(rows, { text = tr("home_unknown"), enabled = false })
        table.insert(acts, false)
    end
    if #avail == 0 then
        table.insert(rows, { text = tr("none"), enabled = false })
        table.insert(acts, false)
    end
    for i = (cur_page - 1) * PAGE + 1, math.min(#avail, cur_page * PAGE) do
        local m = avail[i]
        if #m.p == 0 then
            table.insert(rows, { text = tr("noloc", label(m)), enabled = false })
            table.insert(acts, false)
        else
            table.insert(rows, label(m))
            table.insert(acts, function()
                if #m.p > 1 then cur_m = m; open_points() else start_warp(m, 1) end
            end)
        end
    end
    if cur_page < pages then
        table.insert(rows, tr("next_page", cur_page + 1, pages))
        table.insert(acts, function() cur_page += 1; open_list() end)
    end
    if cur_page > 1 then
        table.insert(rows, tr("prev_page", cur_page - 1, pages))
        table.insert(acts, function() cur_page -= 1; open_list() end)
    end
    table.insert(rows, tr("close"))
    table.insert(acts, function() view = nil end)
    open(rows, acts)
end

function open_points()
    view = "points"
    local rows, acts = {}, {}
    for i = 1, #cur_m.p do
        table.insert(rows, tr("point", cur_m.name, i))
        table.insert(acts, function() start_warp(cur_m, i) end)
    end
    table.insert(rows, tr("back"))
    table.insert(acts, function() open_list() end)
    open(rows, acts)
end

local function request(kind)
    detect_lang()
    local api = (vise :: any).story
    if type(api) ~= "table" or type(api.flow_refresh) ~= "function" then
        say(tr("no_story"))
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
        if list == nil then say(tr("not_ready_menu")) end
        cur_page = 1
        if ListMenu then open_list() end
    else
        if list == nil then say(tr("not_ready")) return end
        avail = list
        for _, m in avail do
            if m.n and #m.p > 0 then
                if #m.p > 1 then cur_m = m; if ListMenu then open_points() end else start_warp(m, 1) end
                return
            end
        end
        say(tr("no_main"))
    end
end

---------------------------------------------------------------------------
vise.log(string.format("GTA VI Story Mode v1.1.1: %d missoes no catalogo (PAGEUP ou SETA ESQ + Y menu, PAGEDOWN principal)", #M))

vise.on_tick(function(dt)
    if lang_logged == nil then detect_lang() end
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
            say(tr("blocked"))
        end
    end

    if pending then
        finish_request()
    elseif vise.input.just_pressed(KEY_MENU) or pad_combo() then
        if not ListMenu then say(tr("no_lib"))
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
