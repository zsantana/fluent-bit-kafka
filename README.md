# Fluent Bit + Kafka + Prometheus + Grafana

Este repositório mostra uma stack de observabilidade e roteamento de logs com:

- Fluent Bit capturando arquivos de log via `tail`
- Kafka como destino principal dos eventos
- Prometheus coletando métricas do Fluent Bit
- Grafana para visualização e dashboards

## Componentes

- `docker-compose.yml`: define os serviços `zookeeper`, `kafka`, `fluent-bit`, `prometheus` e `grafana`
- `fluent-bit.yaml`: configuração do Fluent Bit
- `prometheus.yml`: configuração do Prometheus para coletar métricas do Fluent Bit
- `fluentbit-grafana-dashboard_v2.json`: dashboard Grafana opcional para importar visualizações

## Como usar

### Requisitos

- Docker
- Docker Compose
- Linux (a configuração atual monta ` /home/tmp/log` para os logs de entrada)

### Iniciar a stack

No diretório do projeto, execute:

```bash
docker compose up -d
```

### Parar e remover os containers

```bash
docker compose down
```

## Arquitetura do fluxo

1. O Fluent Bit lê logs de `/home/tmp/log/*.log`
2. Os filtros `rewrite_tag` reclassificam eventos com base no conteúdo do campo `log`
3. Os eventos são enviados para tópicos Kafka separados:
   - `vcx-errors`
   - `vcx-fatals`
   - `vcx-timeouts`
   - `vcx-warns`
4. O Fluent Bit expõe métricas em `http://localhost:2020`
5. O Prometheus coleta essas métricas
6. O Grafana pode usar o Prometheus como fonte de dados

## Endpoints úteis

- Kafka: `localhost:9092`
- Fluent Bit metrics: `http://localhost:2020/api/v1/metrics/prometheus`
- Prometheus: `http://localhost:9090`
- Grafana: `http://localhost:3000`

## Dashboard Grafana

O arquivo `fluentbit-grafana-dashboard_v2.json` está disponível como dashboard de exemplo.

Para importar no Grafana:

1. Acesse `http://localhost:3000`
2. Login padrão: `admin` / `admin`
3. Vá em `Create` > `Import`
4. Cole o JSON ou selecione o arquivo

## Ajustes possíveis

- Atualizar o caminho de leitura no `fluent-bit.yaml` se os logs não estiverem em `/home/tmp/log`
- Modificar tópicos Kafka ou regras de filtro conforme a necessidade
- Adicionar novos targets Prometheus em `prometheus.yml`

## Observações

- O serviço Kafka depende do Zookeeper
- O serviço Fluent Bit depende do Kafka estar saudável antes de iniciar
- A porta de métricas do Fluent Bit está exposta como `2020`

---

Esse README fornece uma visão geral prática da stack e os passos básicos para colocá-la em funcionamento.