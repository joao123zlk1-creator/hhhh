--[[
    Script Furtivo: Auto Copy Anúncios - Steal a Brainrot
    Objetivo: Detectar e copiar o texto de anúncios de forma discreta.
    Atalho: Pressione F8 para ativar/desativar.
]]

local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Variável de controle (ativado por padrão)
local ativado = true

-- Função para copiar texto (usa pcall para evitar erros)
local function copiarTexto(texto)
    if texto and texto ~= "" then
        local sucesso, erro = pcall(function()
            setclipboard(texto)  -- Tenta copiar para o clipboard
            print("📢 Anúncio detectado e copiado!")
        end)
        if not sucesso then
            -- Fallback para outros métodos de cópia, se necessário
            pcall(function() toclipboard(texto) end)
        end
    end
end

-- Função que verifica se um elemento parece ser um anúncio
local function isAnuncio(gui)
    if not gui or not gui:IsA("GuiObject") then
        return false
    end

    -- Lista de palavras-chave (em minúsculo para facilitar a busca)
    local palavrasChave = {
        "ad", "anuncio", "anúncio", "reward", "recompensa",
        "promo", "patrocinado", "offer", "oferta", "video",
        "sponsor", "patrocinio", "publicidade", "propaganda"
    }

    local nome = gui.Name:lower()
    local classe = gui.ClassName:lower()

    -- Verifica se o nome ou a classe do objeto contém alguma palavra-chave
    for _, palavra in ipairs(palavrasChave) do
        if nome:find(palavra) or classe:find(palavra) then
            return true
        end
    end

    -- Se for um texto, verifica se o conteúdo tem alguma palavra-chave
    if gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox") then
        local texto = gui.Text:lower()
        for _, palavra in ipairs(palavrasChave) do
            if texto:find(palavra) then
                return true
            end
        end
    end

    return false
end

-- Função para escanear a interface em busca de anúncios (recursiva)
local function escanearGUI(gui)
    if not ativado then return end

    if isAnuncio(gui) then
        local texto = ""
        if gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox") then
            texto = gui.Text
        elseif gui:IsA("ImageLabel") or gui:IsA("ImageButton") then
            -- Se for uma imagem, tenta buscar texto nos filhos
            for _, filho in ipairs(gui:GetChildren()) do
                if filho:IsA("TextLabel") or filho:IsA("TextButton") then
                    texto = texto .. filho.Text .. " "
                end
            end
        end
        copiarTexto(texto)
        return  -- Interrompe a busca após encontrar o anúncio
    end

    -- Escaneia os filhos do GUI
    for _, filho in ipairs(gui:GetChildren()) do
        if filho:IsA("GuiObject") then
            escanearGUI(filho)
        end
    end
end

-- Inicia o monitoramento com um intervalo de tempo aleatório
local function iniciarMonitoramento()
    print("🔍 Monitorando anúncios de forma furtiva... (Pressione F8 para ativar/desativar)")
    spawn(function()
        while true do
            if ativado then
                pcall(function()
                    escanearGUI(playerGui)
                end)
            end
            -- Aguarda um tempo aleatório entre 0.5 e 1.5 segundos para evitar padrões
            wait(math.random(5, 15) / 10)
        end
    end)
end

-- Detecta a tecla F8 para ativar/desativar
local function configurarAtalho()
    local userInputService = game:GetService("UserInputService")
    userInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.F8 then
            ativado = not ativado
            print(ativado and "✅ Script ATIVADO" or "❌ Script DESATIVADO")
        end
    end)
end

-- Inicia o script
configurarAtalho()
iniciarMonitoramento()
