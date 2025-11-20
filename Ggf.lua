-- =========================================================================
--             SCRIP LUA FINALIZADO COM LOGIN, TIMER E SUPORTE
-- =========================================================================

-- Variáveis Globais (PLACEHOLDERS para evitar erros no código)
local MAX_RETRIES = 5
local VERIFY_THRESHOLD = 2.0
local TAP_X = 500
local TAP_Y = 500
local MAX_LOOPS = 999
local isAutoFarming = false
local isInvincible = false
local isNoClipActive = false
local isPositionFrozen = false

-- No início do script (após as variáveis globais)
local function readPlayerCoords() end
local function setCoordinates() end
local function findTargetAddress() end

-- Resto do script...


-- Variáveis do Sistema de Login
local REQUIRED_KEY = "GGF-TEAM-2025" -- <-- CHAVE DE ACESSO AQUI
local LOGIN_DURATION_SECONDS = 300000 -- 5 minutos (5 * 60)
local ACCESS_EXPIRATION_TIME = 0   -- Guarda o tempo em segundos para expiração

-- Link de Suporte
local SUPPORT_LINK = "https://t.me/ggfchaeats"

-- Coordenadas e Pontos de Teleporte
local minePoints = {
  {x = 808.777, y = 23.405, z = 1009.424, delay = 27000}, -- P1 (1s)
  {x = 834.226, y = 21.318, z = 1012.063, delay = 400},  -- P2 (1s)
  {x = 831.588, y = 43.862, z = 1014.801, delay = 27000}, -- P3 (1s)
  {x = 834.226, y = 21.318, z = 1012.063, delay = 400},  -- P4 (1s)
  {x = 858.220, y = 19.414, z = 1012.000, delay = 27000}, -- P5 (1s)
  {x = 834.226, y = 21.318, z = 1012.063, delay = 400}   -- P6 (1s)
}

local minaCoord = {x = - 91.402, y = - 1575.128, z = 63.440} -- Coordenada principal da Mina
local saved_x = 0.0 -- Variável para Teleporte de Emergência
local saved_y = 0.0
local saved_z = 0.0
local newTeleportPoints = {
  {"🏥Hospital", 36.816, 895.596, 1012.000},
  {"⛰️Mina", - 91.402, - 1575.128, 63.440},
  {"🛵Ifood", - 1649.960, - 1243.700, 68.390},
  {"Condominio entrega assima de 100 do ifood", 32.995, -971.726, 23.775},
  {"🌽Fazenda", - 60.574,  83.356, 3.117},
  {"🚨Base militar", - 901.331, - 1154.650, 30.401},
  {"😶‍🌫️Cidade Nossa Senhora", - 997.400, - 2681.800, 32.812},
  {"Banco City Nossa Senhora", - 1205.513, - 2551.217, 33.343},
  {"Loja de Roupa City Nossa senhora", - 1015.260, - 2613.600, 32.851},
  {"🏪Nossa Senhora Lanchonete", 2603.596, - 968.134, 32.851}, 
  {"😶‍🌫️Nossa Senhora Casa Da prima Misao", - 1110.514, 753.191, 1926.751},
  {"Super Mercado City Nossa Senhora", - 1056.301, - 2622.030, 32.851},
  {"🏜️Cidade Maranhão", 274.392, - 79.305, 1.578},
  {"🏗️Obra", - 334.592, - 2220.825, 32.361},
  {"ARCADIA", 622.632, - 1837.307, 1.903}, 
  {"🏍️LOJA DE MOTO EM ARCADIA", 1074.188, - 1909.719, 1.903}, 
  {"NOUTURIA", 16.874, - 986.974, 23.775},
  {"BENGUEIΑ", - 1234.516, - 2088.332, 48.124},
  {"MER", - 1646.098, - 1183.814, 68.390},
  {"🎰Casino", 1294.922, - 1181.051, 8.889}, 
  {"🚢PORTO PERTO DO CASINO", 7.789, - 511.475, 7.789}, 
  {"CIDADE DE DEUS", 1357.010, 307.839, 19.750}, 
  {"FAVELA ANTES DA CIDADE DE DEUS", 619.184, 296.242, 20.264}, 
}

-- =========================================================================
--                       FUNÇÕES AUXILIARES DE BASE
-- =========================================================================

-- FUNÇÕES DE BUSCA DE ENDEREÇO
function findBaseAddressForHealth()
  gg.clearResults()
  gg.searchNumber("7.5F;0.10000000149", gg.TYPE_FLOAT)
  local results = gg.getResults(1)
  if #results > 0 then
    local base = results[0 + 1].address - 32
    gg.clearResults()
    return base
  else
    gg.clearResults()
    return nil
  end
end

local function findTargetAddress()
  local patterns = {"999.765625", "7.5F;0.10000000149", "0.10000000149", "7.5", "33"}
  for _,pat in ipairs(patterns) do
    gg.searchNumber(pat, gg.TYPE_FLOAT)
    local results = gg.getResults(5)
    if #results > 0 then
      local addr = results[1].address
      local flags = results[1].flags
      gg.clearResults()
      return addr, flags
    end
    gg.clearResults()
  end
  return nil, nil
end

-- NOVO: MOVER JOGADOR (Cima/Baixo/Frente/Trás)
local function movePlayer(direction, distance)
    -- 1. Usa o endereço alvo, o mesmo que o teleporte usa.
    local targetAddress, flags = findTargetAddress()
    if not targetAddress then
        gg.alert("Não achei endereço alvo para movimento (ID do teleporte).")
        return
    end
    
    -- 2. Lê as coordenadas, usando o mesmo endereço.
    local x, y, z = readPlayerCoords(targetAddress, flags)
    
    if not (x and y and z) then
        -- Isso deve acontecer se readPlayerCoords falhar, o que indica que o
        -- offset de X, Y ou Z pode estar incorreto, ou o endereço 'targetAddress' é inválido.
        gg.alert("Falha ao ler coordenadas do jogador (Endereço: " .. tostring(targetAddress) .. ").")
        return
    end
    
    local new_x = x
    local new_y = y
    local new_z = z

    -- Lógica de Movimento
    if direction == "UP" then
        new_z = z + distance
    elseif direction == "DOWN" then
        new_z = z - distance
    elseif direction == "FORWARD" or direction == "BACKWARD" then
        local rot_val = gg.getValues({address = targetAddress + 112, flags = flags})
        local rotation = tonumber(rot_val[1].value) or 0.0

        local rad = math.rad(rotation)
        local sign = (direction == "FORWARD") and 1 or -1
        
        -- Calcula o novo X e Y (Horizontal)
        new_x = x + sign * distance * math.sin(rad)
        new_y = y + sign * distance * math.cos(rad)
    end
    
    -- 3. Escreve a nova posição, usando o mesmo setCoordinates do teleporte.
    setCoordinates(new_x, new_y, new_z, targetAddress, flags)
    gg.toast(string.format("Movido %s por %.1f unidades.", direction, distance))
end



-- Novo Submenu de Movimento
local function movementMenu()
    local move_distance = 5.0 -- Distância padrão para mover (pode ser ajustada)
    repeat
        local choice = gg.choice({
            "⬆️ MOVER PARA CIMA (Z: +" .. move_distance .. ")",
            "⬇️ MOVER PARA BAIXO (Z: -" .. move_distance .. ")",
            "➡️ MOVER PARA FRENTE",
            "⬅️ MOVER PARA TRÁS",
            "⚙️ DEFINIR DISTÂNCIA ATUAL (" .. move_distance .. ")",
            "⬅️ VOLTAR AO MENU ADM"
        }, nil, "MENU MOVIMENTO RÁPIDO - Distância: " .. move_distance)

        if not choice or choice == 6 then break end

        if choice == 1 then
            movePlayer("UP", move_distance)
        elseif choice == 2 then
            movePlayer("DOWN", move_distance)
        elseif choice == 3 then
            movePlayer("FORWARD", move_distance)
        elseif choice == 4 then
            movePlayer("BACKWARD", move_distance)
        elseif choice == 5 then
            local results = gg.prompt({"Nova distância para mover (ex: 10.0):"}, {tostring(move_distance)}, "number")
            local new_dist = results and tonumber(results[1])
            if new_dist and new_dist > 0 then
                move_distance = new_dist
                gg.toast("Distância de movimento definida para: " .. new_dist)
            else
                gg.toast("Valor inválido ou cancelado.")
            end
        end
    until false
end


-- FUNÇÕES DE COORDENADAS
local function readPlayerCoords(addr, flags)
  if not addr then return nil end
  local ok, vals = pcall(gg.getValues, {
    {address = addr + 96, flags = flags},
    {address = addr + 100, flags = flags},
    {address = addr + 104, flags = flags}
  })
  if not ok or not vals or #vals < 3 then return nil end
  return tonumber(vals[1].value), tonumber(vals[2].value), tonumber(vals[3].value)
end

local function setCoordinates(x, y, z, address, flags)
  gg.setValues({
    {address = address + 96, flags = flags, value = tostring(x)},
    {address = address + 100, flags = flags, value = tostring(y)},
    {address = address + 104, flags = flags, value = tostring(z)}
  })
  gg.clearResults()
end

-- =========================================================================
--                             FUNÇÕES DE JOGADOR
-- =========================================================================

local function setHealthValue(baseAddress, value)
  if not baseAddress then return false end
  gg.setValues({{ address = baseAddress + 8, flags = gg.TYPE_FLOAT, value = tostring(value) }})
  gg.clearResults()
  return true
end

local function setArmorValue(baseAddress, value)
  if not baseAddress then return false end
  gg.setValues({{ address = baseAddress + 8, flags = gg.TYPE_FLOAT, value = tostring(value) }})
  gg.clearResults()
  return true
end

local function resetHealthAndArmorToDefaults(baseAddress)
  setHealthValue(baseAddress, 200.0)
  setArmorValue(baseAddress, 100.0)
end

local function toggleInvincibility()
    local base = findBaseAddressForHealth()
    if not base then
        gg.alert("Não encontrei o endereço base.")
        return
    end

    isInvincible = not isInvincible
    
    local value_to_write = isInvincible and 999.0 or 0.0 -- Valor 999.0 para "Invencível"
    local flags_to_use = gg.TYPE_FLOAT
    local offset = 20 -- Offset hipotético para Invencibilidade
    
    gg.setValues({{ address = base + offset, flags = flags_to_use, value = tostring(value_to_write) }})
    gg.clearResults()

    if isInvincible then
        gg.toast("🛡️ INVENCIBILIDADE ATIVADA!")
    else
        gg.toast("⚔️ INVENCIBILIDADE DESATIVADA.")
    end
end

-- =========================================================================
--                             FUNÇÕES DE ADM
-- =========================================================================

-- VELOCIDADE (Usa valor negativo)
local function setPlayerSpeedValue(baseAddress, value)
  if not baseAddress then return false end
  local negative_value = value * -1 
  gg.setValues({{ address = baseAddress + 120, flags = gg.TYPE_FLOAT, value = tostring(negative_value) }}) -- OFFSET +120
  gg.clearResults()
  return true
end

-- TAMANHO (Scale)
local function setPlayerScaleValue(baseAddress, value)
  if not baseAddress then return false end
  gg.setValues({{ address = baseAddress + 140, flags = gg.TYPE_FLOAT, value = tostring(value) }}) -- OFFSET +140
  gg.clearResults()
  return true
end

-- ROTAÇÃO (Yaw)
local function setPlayerRotation(address, flags, rotationValue)
  gg.setValues({
    {address = address + 112, flags = flags, value = tostring(rotationValue)} -- OFFSET +112
  })
  gg.clearResults()
end

-- NO-CLIP
local function toggleNoClip()
    local targetAddress, flags = findTargetAddress() 
    if not targetAddress then
        gg.alert("Não encontrei o endereço base para No-Clip.")
        return
    end

    isNoClipActive = not isNoClipActive
    local value_to_write = isNoClipActive and 1 or 0 
    local flags_to_use = gg.TYPE_BYTE
    local offset = 24 -- OFFSET +24

    gg.setValues({{ address = targetAddress + offset, flags = flags_to_use, value = tostring(value_to_write) }})
    gg.clearResults()

    if isNoClipActive then
        gg.toast("👻 NO-CLIP ATIVADO! (Modo Voar/Fantasma)")
    else
        gg.toast("🚶‍♂️ NO-CLIP DESATIVADO! (Colisão Restaurada)")
    end
end

-- GRAVIDADE
local function setGravityValue(baseAddress, value)
  if not baseAddress then return false end
  gg.setValues({{ address = baseAddress + 150, flags = gg.TYPE_FLOAT, value = tostring(value) }}) -- OFFSET +150
  gg.clearResults()
  return true
end

-- ESCALA DE TEMPO (Time Scale)
local function setTimeScaleValue(baseAddress, value)
  if not baseAddress then return false end
  gg.setValues({{ address = baseAddress + 160, flags = gg.TYPE_FLOAT, value = tostring(value) }}) -- OFFSET +160
  gg.clearResults()
  return true
end

-- CONGELAR POSIÇÃO
local function toggleFreezePosition()
    local targetAddress, flags = findTargetAddress()
    if not targetAddress then
        gg.alert("Não achei endereço alvo para congelar a posição.")
        return
    end

    isPositionFrozen = not isPositionFrozen

    if isPositionFrozen then
        local x, y, z = readPlayerCoords(targetAddress, flags)
        
        -- Congela (freeze = true)
        gg.setValues({
            {address = targetAddress + 96, flags = flags, value = tostring(x), freeze = true},  -- X
            {address = targetAddress + 100, flags = flags, value = tostring(y), freeze = true}, -- Y
            {address = targetAddress + 104, flags = flags, value = tostring(z), freeze = true}  -- Z
        })
        
        gg.toast("❄️ POSIÇÃO CONGELADA!")
        
    else
        gg.removeFreeze() -- Remove todos os congelamentos
        gg.toast("🔥 POSIÇÃO DESCONGELADA!")
    end
end

-- =========================================================================
--                           FUNÇÕES DE TELEPORTE
-- =========================================================================

local function saveCurrentPosition()
    local targetAddress, flags = findTargetAddress()
    if not targetAddress then return false end
    
    local x, y, z = readPlayerCoords(targetAddress, flags)
    
    if x and y and z then
        saved_x = x
        saved_y = y
        saved_z = z
        return true
    else
        return false
    end
end

-- Local onde a função saveCurrentPosition deve estar ANTES de ser chamada aqui.
local function teleportToCoords(x, y, z)
  -- 🚨 CORREÇÃO: A função deve ter sido definida antes.
  saveCurrentPosition() 
  
  local targetAddress, flags = findTargetAddress()
  if not targetAddress then
    gg.alert("Não achei endereço alvo para teleporte.")
    return
  end
  setCoordinates(x, y, z, targetAddress, flags)
  gg.toast(string.format("Teleportado para (%.0f, %.0f, %.0f)!", x, y, z))
end



local function teleportEmergency()
    if saved_x == 0.0 and saved_y == 0.0 and saved_z == 0.0 then
        gg.alert("Nenhuma posição foi salva ainda. Teleporte primeiro.")
        return
    end
    teleportToCoords(saved_x, saved_y, saved_z)
    gg.toast("✅ Teleporte de Emergência concluído.")
end

local function getAndDisplayPosition()
  local targetAddress, flags = findTargetAddress()
  if not targetAddress then
    gg.alert("Não achei endereço alvo para ler as coordenadas.")
    return
  end
  local x, y, z = readPlayerCoords(targetAddress, flags)
  if x and y and z then
    local display_x = string.format("%.3f", x)
    local display_y = string.format("%.3f", y)
    local display_z = string.format("%.3f", z)
    gg.alert("📍 POSIÇÃO ATUAL DO JOGADOR:\n\nX: " .. display_x .. "\nY: " .. display_y .. "\nZ: " .. display_z)
  else
    gg.alert("Falha ao ler as coordenadas do jogador. Tente novamente.")
  end
end

local function saveCoordsToFile()
    local targetAddress, flags = findTargetAddress()
    
    if not targetAddress then
        gg.alert("Não achei endereço alvo para ler as coordenadas.")
        return
    end
    
    local x, y, z = readPlayerCoords(targetAddress, flags)
    
    if x and y and z then
        local content = string.format("{\"Novo Ponto\", %.3f, %.3f, %.3f}", x, y, z)
        local ok = gg.writeFile("ggf_coords.txt", content .. "\n", true)
        
        if ok then
            gg.alert("✅ Coordenadas salvas em:\nggf_coords.txt\n\nConteúdo Salvo:\n" .. content)
        else
            gg.alert("❌ Erro ao salvar o arquivo.")
        end
    else
        gg.alert("Falha ao ler as coordenadas do jogador.")
    end
end

-- =========================================================================
--                            FUNÇÕES DE AUTO FARM
-- =========================================================================

local function distance(ax, ay, az, bx, by, bz)
  return math.sqrt((ax-bx)^2 + (ay-by)^2 + (az-bz)^2)
end

local function doCollect()
  for i=1,6 do
    pcall(os.execute, string.format("input tap %d %d", TAP_X, TAP_Y))
    gg.sleep(300)
  end
end

local function teleportAndVerify(pt, targetAddress, flags)
  local offsets = {0, 0.5, -0.5, 1.0, -1.0}
  for attempt=1,MAX_RETRIES do
    local ox = offsets[(attempt-1) % #offsets + 1]
    local oy = offsets[((attempt-1) + 2) % #offsets + 1] * 0.5
    local tx = pt.x + ox
    local ty = pt.y + oy
    local tz = pt.z
    setCoordinates(tx, ty, tz, targetAddress, flags)
    gg.sleep(1200)
    local cx,cy,cz = readPlayerCoords(targetAddress, flags)
    if cx then
      local d = distance(cx,cy,cz, tx,ty,tz)
      if d <= VERIFY_THRESHOLD then
        gg.toast(string.format("Chegou no ponto (%.3f, %.3f, %.3f)", tx,ty,tz))
        return true
      end
    end
    gg.sleep(500)
  end
  gg.toast(string.format("Falha ao alcançar ponto (%.3f, %.3f, %.3f)", pt.x, pt.y, pt.z))
  return false
end

-- Função para teleportar para a mina (usada no menu)
local function teleportMina()
  teleportToCoords(minaCoord.x, minaCoord.y, minaCoord.z)
  gg.toast("Teleportado para a Mina!")
end

local function startAutoFarm()
  local targetAddress, flags = findTargetAddress()
  if not targetAddress then
    gg.alert("Não achei endereço alvo.")
    return
  end
  isAutoFarming = true
  for loop=1,MAX_LOOPS do
    if not isAutoFarming then break end
    for _,pt in ipairs(minePoints) do
      if not isAutoFarming then break end
      teleportAndVerify(pt, targetAddress, flags)
      doCollect()
      local waited = 0
      while waited < pt.delay do
        if not isAutoFarming then break end
        gg.sleep(500)
        waited = waited + 500
      end
    end
  end
  isAutoFarming = false
  gg.toast("Auto-farm finalizado.")
end

-- =========================================================================
--                           FUNÇÕES DE SUPORTE/LOGIN
-- =========================================================================

local function showSupportLink()
  gg.alert("👉 Suporte/Contato:\n\n" .. SUPPORT_LINK)
end

local function checkExpiration()
    if ACCESS_EXPIRATION_TIME == 0 then
        return false 
    end
    
    local time_remaining = ACCESS_EXPIRATION_TIME - os.time()
    
    if time_remaining <= 0 then
        ACCESS_EXPIRATION_TIME = 0 
        gg.toast("⏳ Tempo Esgotado. O login expirou.")
        return false
    else
        return true
    end
end

local function promptForLogin()
    local access_granted = false
    local attempts = 3
    local required_key_internal = REQUIRED_KEY 
    
    while not access_granted do
        local choice = gg.choice({
            "🔑 ENTRAR COM CHAVE DE ACESSO",
            "💬 SUPORTE / OBTENHA A CHAVE",
            "❌ SAIR"
        }, nil, "🛡️ GGF-TEAM ACESSO RÁPIDO 🇧🇷")

        if not choice or choice == 3 then
            return false
        
        elseif choice == 2 then
            showSupportLink()
            
        elseif choice == 1 then
            while attempts > 0 do
                local results = gg.prompt({
                    "🔑 CHAVE DE ACESSO NECESSÁRIA:", 
                    "\n\nTentativas Restantes: " .. attempts,
                    "\nDigite a chave para continuar o uso."
                }, {required_key_internal}, nil, {""})
                
                local input_key = results and results[1]
                
                if not input_key or results.button == 2 then
                    break 
                end

                if input_key == required_key_internal then
                    gg.toast("✅ Chave Válida! Acesso Concedido.")
                    ACCESS_EXPIRATION_TIME = os.time() + LOGIN_DURATION_SECONDS
                    return true
                else
                    attempts = attempts - 1
                    if attempts > 0 then
                        gg.alert("❌ Chave Incorreta! Tente novamente.")
                    else
                        gg.toast("🔒 Acesso Bloqueado. Máximo de tentativas alcançado.")
                        return false
                    end
                end
            end
        end
    end
    
    return access_granted
end


-- =========================================================================
--                            MENUS
-- =========================================================================

-- Submenu Velocidade
local function speedMenu()
  -- ... (Função speedMenu - Usa setPlayerSpeedValue(base, value) ) ...
  local choice = gg.choice({
    "🏃 VELOCIDADE NORMAL (0.7)", 
    "⚡ VELOCIDADE RÁPIDA (5.0)",
    "🚀 SUPER VELOCIDADE (20.0)",
    "🐌 LENTO (0.1)",
    "🔢 DEFINIR VALOR MANUALMENTE", 
    "VOLTAR"
  }, nil, "MENU VELOCIDADE - selecione uma opção:")

  if not choice then return end

  local base = findBaseAddressForHealth() 
  if not base then gg.alert("Não encontrei o endereço base.") return end
  
  local speedValue = 0.0

  if choice == 1 then speedValue = 0.7  
  elseif choice == 2 then speedValue = 5.0  
  elseif choice == 3 then speedValue = 20.0 
  elseif choice == 4 then speedValue = 0.1  
  elseif choice == 5 then
    local results = gg.prompt({"Digite o valor da velocidade (ex: 1.5):"}, {0.7}, "number")
    local manual_value = results and tonumber(results[1])
    if manual_value and manual_value >= 0 then
        speedValue = manual_value
    else
        gg.toast("Valor inválido ou cancelado.")
        return
    end
  end

  if speedValue ~= 0.0 then
    if setPlayerSpeedValue(base, speedValue) then
      gg.toast(string.format("Velocidade ativada (Valor: %.2f)", speedValue))
    else
      gg.alert("Erro ao definir a velocidade.")
    end
  end
end

-- Submenu Tamanho
local function scaleMenu()
  local choice = gg.choice({
    "🧍 TAMANHO NORMAL (1.0)",
    "Giant 🐘 (5.0)",
    "Microbe 🐜 (0.1)",
    "VOLTAR"
  }, nil, "MENU TAMANHO - selecione uma opção:")

  if not choice then return end

  local base = findBaseAddressForHealth() 
  if not base then gg.alert("Não encontrei o endereço base.") return end
  
  local scaleValue = 0.0
  if choice == 1 then scaleValue = 1.0
  elseif choice == 2 then scaleValue = 5.0
  elseif choice == 3 then scaleValue = 0.1
  end

  if scaleValue ~= 0.0 then
    if setPlayerScaleValue(base, scaleValue) then
      gg.toast("Tamanho definido para: " .. scaleValue)
    else
      gg.alert("Erro ao definir o tamanho.")
    end
  end
end

-- Submenu Rotação
local function rotateMenu()
  local choice = gg.choice({
    "🔄 VIRAR PARA FRENTE (0.0)",
    "🔄 VIRAR PARA TRÁS (180.0)",
    "🔄 VIRAR PARA PAREDE (90.0)",
    "🔄 VIRAR PARA O LADO (-90.0)",
    "VOLTAR"
  }, nil, "MENU ROTAÇÃO - selecione a direção:")

  if not choice then return end

  local targetAddress, flags = findTargetAddress()
  if not targetAddress then gg.alert("Não achei endereço alvo para rotação.") return end
  
  local rot = 0.0
  if choice == 1 then rot = 0.0
  elseif choice == 2 then rot = 180.0
  elseif choice == 3 then rot = 90.0
  elseif choice == 4 then rot = -90.0
  end

  setPlayerRotation(targetAddress, flags, rot)
  gg.toast("Rotação definida para: " .. rot)
end

-- Submenu Gravidade
local function gravityMenu()
  local choice = gg.choice({
    "🌍 GRAVIDADE NORMAL (9.8)",
    "🪐 GRAVIDADE ZERO (0.0)", 
    "🪨 GRAVIDADE PESADA (50.0)",
    "VOLTAR"
  }, nil, "MENU GRAVIDADE - selecione uma opção:")

  if not choice then return end

  local base = findBaseAddressForHealth()
  if not base then gg.alert("Não encontrei o endereço base.") return end
  
  local gravityValue = 0.0
  if choice == 1 then gravityValue = 9.8 
  elseif choice == 2 then gravityValue = 0.0 
  elseif choice == 3 then gravityValue = 50.0
  end

  if setGravityValue(base, gravityValue) then
    gg.toast("Gravidade definida para: " .. gravityValue)
  else
    gg.alert("Erro ao definir a gravidade.")
  end
end

-- Submenu Escala de Tempo
local function timeScaleMenu()
  local choice = gg.choice({
    "⏱️ TEMPO NORMAL (1.0)",
    "🐢 CÂMERA LENTA (0.1)",
    "🐇 TEMPO RÁPIDO (5.0)",
    "STOP ⏸️ (0.0)",
    "VOLTAR"
  }, nil, "MENU ESCALA DE TEMPO - selecione uma opção:")

  if not choice then return end

  local base = findBaseAddressForHealth()
  if not base then gg.alert("Não encontrei o endereço base.") return end
  
  local scaleValue = 0.0
  if choice == 1 then scaleValue = 1.0 
  elseif choice == 2 then scaleValue = 0.1 
  elseif choice == 3 then scaleValue = 5.0
  elseif choice == 4 then scaleValue = 0.0
  end

  if setTimeScaleValue(base, scaleValue) then
    gg.toast("Escala de tempo definida para: " .. scaleValue)
  else
    gg.alert("Erro ao definir a Escala de Tempo.")
  end
end

-- Menu Moderação ADM
-- Menu Moderação ADM (ATUALIZADO)
local function adminMenu()
  repeat
    local choice = gg.choice({
      "⚡ MENU VELOCIDADE",
      "🐘 MENU TAMANHO (Scale)",
      "🔄 MENU ROTAÇÃO",
      "🧭 MENU MOVIMENTO RÁPIDO (Cima/Baixo/Frente/Trás)", -- NOVA OPÇÃO
      "👻 NO-CLIP (Toggle)",      
      "🌎 MENU GRAVIDADE",       
      "⏱️ MENU ESCALA DE TEMPO",   
      "❄️ CONGELAR POSIÇÃO (Toggle)", 
      "⬅️ VOLTAR AO MENU PRINCIPAL"
    }, nil, "🥷🇧🇷GGF-TEAM > MODERAÇÃO ADM")

    if not choice or choice == 9 then break end -- Ajustado para 9 opções

    if choice == 1 then
      speedMenu()
    elseif choice == 2 then
      scaleMenu()
    elseif choice == 3 then
      rotateMenu()
    elseif choice == 4 then -- O NOVO ITEM está na posição 4
      movementMenu()
    elseif choice == 5 then
      toggleNoClip()
    elseif choice == 6 then
      gravityMenu()
    elseif choice == 7 then
      timeScaleMenu()
    elseif choice == 8 then
      toggleFreezePosition()
    end
  until false
end



-- Submenu Vida
local function healthMenu()
  local choice = gg.choice({
    "COMBATE MODE",
    "REGENERAR",
    "🩸99999 VIDA",
    "🩸200 VIDA",
    "🩸100 VIDA",
    "🩸20 VIDA",
    "0 VIDA",
    "VOLTAR"
  }, nil, "MENU VIDA - selecione uma opção:")

  if not choice then return end

  local base = findBaseAddressForHealth()
  if not base then gg.alert("Não encontrei o endereço base para VIDA.") return end

  if choice == 1 then
    resetHealthAndArmorToDefaults(base)
    gg.toast("COMBATE MODE ativado: vida/coleto restaurados.")
  elseif choice == 2 then
    resetHealthAndArmorToDefaults(base)
    gg.toast("Vida e colete regenerados.")
  elseif choice == 3 then
    setHealthValue(base, 99999.0)
    gg.toast("Vida definida para 99999.")
  elseif choice == 4 then
    setHealthValue(base, 200.0)
    gg.toast("Vida definida para 200.")
  elseif choice == 5 then
    setHealthValue(base, 100.0)
    gg.toast("Vida definida para 100.")
  elseif choice == 6 then
    setHealthValue(base, 20.0)
    gg.toast("Vida definida para 20.")
  elseif choice == 7 then
    setHealthValue(base, 0.0)
    gg.toast("Vida definida para 0.")
  end
end

-- Submenu Colete
local function armorMenu()
  local choice = gg.choice({
    "🛡️99999 COLETE",
    "🛡️200 COLETE",
    "🛡️100 COLETE",
    "VOLTAR"
  }, nil, "MENU COLETE - selecione uma opção:")

  if not choice then return end

  local base = findBaseAddressForHealth()
  if not base then gg.alert("Não encontrei o endereço base para COLETE.") return end

  if choice == 1 then
    setArmorValue(base, 99999.0)
    gg.toast("Colete definido para 99999.")
  elseif choice == 2 then
    setArmorValue(base, 200.0)
    gg.toast("Colete definido para 200.")
  elseif choice == 3 then
    setArmorValue(base, 100.0)
    gg.toast("Colete definido para 100.")
  end
end

-- Menu Jogador
local function playerMenu()
  local choice = gg.choice({
    "🩸MENU VIDA",
    "🛡️MENU COLETE",
    "⭐ INVENCIBILIDADE (ON/OFF)", 
    "VOLTAR"
  }, nil, "🥷🇧🇷GGF-TEAM > JOGADOR")

  if choice == 1 then
    healthMenu()
  elseif choice == 2 then
    armorMenu()
  elseif choice == 3 then
    toggleInvincibility()
  end
end

-- Menu Auto Farm
local function autoFarmMenu()
  local choice = gg.choice({
    "💸FARM-MiNA",
    "❌PARAR-FARM",
    "⛏️IR-PRA-MINA",
    "VOLTAR"
  }, nil, "🥷🇧🇷GGF-TEAM > AUTO FARM")

  if choice == 1 then
    if not isAutoFarming then
      pcall(startAutoFarm)
    end
  elseif choice == 2 then
    isAutoFarming = false
  elseif choice == 3 then
    teleportMina()
  end
end

-- Menu Teleporte
local function teleportMenu()
  local options = {}
  for _, pt in ipairs(newTeleportPoints) do
    table.insert(options, pt[1])
  end
  
  table.insert(options, "📌 MINHA POSIÇÃO (X,Y,Z)")
  table.insert(options, "↩️ VOLTAR ÚLTIMO PONTO")
  table.insert(options, "💾 SALVAR COORDENADAS PARA ADM")
  table.insert(options, "VOLTAR")

  local choice = gg.choice(options, nil, "🥷🇧🇷GGF-TEAM > TELEPORT")
  
  local num_points = #newTeleportPoints
  local position_option_index = num_points + 1
  local emergency_option_index = num_points + 2 
  local save_adm_option_index = num_points + 3

  if choice and choice <= num_points then
    local pt = newTeleportPoints[choice]
    teleportToCoords(pt[2], pt[3], pt[4])
  elseif choice == position_option_index then
    getAndDisplayPosition()
  elseif choice == emergency_option_index then
    teleportEmergency()
  elseif choice == save_adm_option_index then
    saveCoordsToFile()
  end
end

local function setupGGForScriptOnly()
    -- 1. Esconde o menu nativo do GG (a lista de pesquisas, etc.)
    -- Isso faz com que a única coisa que o GG "pode" fazer seja interagir 
    -- com o script (se ele estiver rodando).
    gg.setMenuVisibility(false)

    -- 2. Torna o ícone do script visível.
    -- Quando o usuário clica no ícone do GG, o 'if gg.isVisible() then' 
    -- detecta e executa o código abaixo.
    gg.setVisible(true) 
    
    gg.toast("Menu principal do script pronto para uso.")
end

-- ===================================
-- Nova Estrutura para a Função Principal
-- ===================================

local function mainMenu()
    -- ********** NOVO COMANDO AQUI **********
    setupGGForScriptOnly() 
    -- ***************************************
    
    -- Resto da sua lógica de login
    -- ...
    
    -- Resto do seu loop principal (aquele que usa 'if gg.isVisible() then')
    while true do
        -- ...
        if gg.isVisible() then
            repeat
                -- ... Seu gg.choice() ...
            until false
        end
        gg.sleep(80)
    end
end



-- =========================================================================
--                       LOOP ETERNO DO SCRIPT
-- =========================================================================

local isFirstRun = true -- Variável para garantir que o login seja feito apenas na primeira vez

while true do
    -- 1. VERIFICAÇÃO DE LOGIN
    if isFirstRun then
        local access_granted = false
        
        if ACCESS_EXPIRATION_TIME == 0 or os.time() >= ACCESS_EXPIRATION_TIME then
            access_granted = promptForLogin()
        else
            access_granted = true
        end

        if not access_granted then
            gg.toast("Script Encerrado. Falha na autenticação.")
            -- Se falhar o login, paramos o script.
            break 
        end
        isFirstRun = false
    end

    -- 2. VERIFICAÇÃO DE EXPIRAÇÃO DE TEMPO (Roda a cada iteração)
    if not checkExpiration() then
        -- Se o tempo expirar, forçamos o script a voltar para o login
        isFirstRun = true 
        gg.sleep(100)
        goto continue_loop -- Volta para o topo do 'while true' para fazer o login novamente
    end
    
    -- 3. INTERAÇÃO DO USUÁRIO E REABERTURA DE MENU
    if gg.isVisible() then
        -- O 'repeat...until false' é a chave para REABRIR O MENU
        -- automaticamente após a execução de qualquer função/submenu.
        repeat
            local choice = gg.choice({
              "🎮 JOGADOR (VIDA/COLETE)",
              "🗺️ TELEPORTE",
              "🚜 AUTO FARM",
              "🛡️ MODERAÇÃO ADM",   
              "💬 SUPORTE", 
              "🚪 FECHAR-MENU" -- Opção para fechar a interface do GG
            }, nil, "🥷🇧🇷GGF-TEAM - MENU PRINCIPAL")

            if not choice or choice == 6 then -- 'FECHAR-MENU' ou cancelar
                gg.setVisible(false) -- Esconde a interface do GG
                break -- Sai do loop 'repeat' e volta para o 'while true'
            elseif choice == 1 then
                playerMenu()
            elseif choice == 2 then
                teleportMenu()
            elseif choice == 3 then
                autoFarmMenu()
            elseif choice == 4 then
                adminMenu()
            elseif choice == 5 then 
                showSupportLink()
            end
            
        until false
    end

    -- 4. FUNÇÕES DE BACKGROUND
    if isAutoFarming then
        -- Aqui entraria a lógica que precisa rodar em segundo plano,
        -- mas como 'startAutoFarm' usa pcall() e gg.sleep() ele já está
        -- gerenciado pela forma como o script é executado.
        -- Se você precisar de lógica de background *ativa* fora do menu,
        -- ela entraria aqui.
    end

    ::continue_loop:: -- Label para o goto

    gg.sleep(80) -- Pausa crucial para o script não consumir 100% da CPU e travar o jogo.
end

-- Se o loop 'while true' for quebrado (apenas se falhar o login), 
-- o script encerra aqui. Caso contrário, ele roda para sempre.
gg.toast("Script GGF-TEAM Encerrado.")
