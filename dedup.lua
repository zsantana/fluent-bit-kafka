--[[
  dedup.lua
  ---------
  Remove registros duplicados dentro de uma janela de tempo (TTL).

  Critério de duplicata: mesmo par (timestamp + mensagem).

  Códigos de retorno Fluent Bit:
    -1 → erro, descarta o registro
     0 → mantém o registro sem alteração
     1 → substitui o registro pelo retornado
     4 → descarta silenciosamente o registro atual
]]

local cache = {}        -- { chave = unix_time_da_primeira_ocorrencia }
local TTL   = 5         -- janela em segundos para considerar duplicata

-------------------------------------------------------------------------------
-- Limpa entradas antigas do cache para evitar crescimento indefinido de memória
-------------------------------------------------------------------------------
local function purge_cache(agora)
    for chave, registrado_em in pairs(cache) do
        if (agora - registrado_em) > TTL then
            cache[chave] = nil
        end
    end
end

-------------------------------------------------------------------------------
-- Ponto de entrada chamado pelo Fluent Bit para cada registro
-------------------------------------------------------------------------------
function dedup(tag, timestamp, record)
    local agora    = os.time()
    local ts       = record["timestamp"] or ""
    local mensagem = record["mensagem"]  or ""

    -- Chave composta: timestamp do log + conteúdo da mensagem
    local chave = ts .. "|" .. mensagem

    purge_cache(agora)

    if cache[chave] then
        -- Duplicata detectada: descarta silenciosamente
        return 4, timestamp, record
    end

    -- Primeira ocorrência: registra no cache e mantém o registro
    cache[chave] = agora
    return 0, timestamp, record
end