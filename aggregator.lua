--[[
  aggregator.lua
  --------------
  Acumula registros individuais em um buffer e emite um payload
  único (lote) quando um dos critérios de flush é atingido:

    • MAX_BATCH  → número máximo de registros no buffer
    • FLUSH_SECS → tempo máximo de espera sem flush

  Payload emitido:
  {
    "flush_at"  : "2026-05-16T23:59:45Z",
    "aplicacao" : "vcx-clearing",
    "total"     : 12,
    "registros" : [ { ... }, { ... }, ... ]
  }

  Códigos de retorno Fluent Bit:
    -1 → erro, descarta o registro
     0 → mantém o registro sem alteração
     1 → substitui o registro pelo retornado
]]

local buffer     = {}
local MAX_BATCH  = 50
local FLUSH_SECS = 30
local last_flush = 0

-------------------------------------------------------------------------------
-- Monta o payload de saída com os registros acumulados
-------------------------------------------------------------------------------
local function build_payload(agora)
    return {
        flush_at  = os.date("!%Y-%m-%dT%H:%M:%SZ", agora),
        aplicacao = "vcx-clearing",
        total     = #buffer,
        registros = buffer
    }
end

-------------------------------------------------------------------------------
-- Ponto de entrada chamado pelo Fluent Bit para cada registro
-------------------------------------------------------------------------------
function aggregate(tag, timestamp, record)

    -- Inicializa o timer na primeira execução
    if last_flush == 0 then
        last_flush = os.time()
    end

    -- Copia somente os campos relevantes para o buffer
    table.insert(buffer, {
        timestamp = record["timestamp"] or os.date("!%Y-%m-%dT%H:%M:%SZ"),
        level     = record["level"]     or "UNKNOWN",
        sistema   = record["sistema"]   or "",
        contexto  = record["contexto"]  or "",
        mensagem  = record["mensagem"]  or "",
        aplicacao = record["aplicacao"] or "vcx-clearing"
    })

    local agora        = os.time()
    local batch_cheio  = #buffer >= MAX_BATCH
    local tempo_passou = (agora - last_flush) >= FLUSH_SECS

    if batch_cheio or tempo_passou then
        local payload = build_payload(agora)

        -- Reseta estado
        buffer     = {}
        last_flush = agora

        -- Código 1: substitui o registro atual pelo payload agregado
        return 1, timestamp, payload
    end

    -- Código -1: descarta silenciosamente registros ainda no buffer
    -- (serão enviados no próximo flush junto com os demais)
    return -1, timestamp, record
end