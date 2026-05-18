#!/bin/bash
# setup.sh - Rodar na raiz do projeto

echo "🗑️  Limpando ambiente anterior..."
docker compose down -v
docker rm -f grafana 2>/dev/null

echo "📁 Criando estrutura de pastas..."
mkdir -p provisioning/datasources
mkdir -p provisioning/dashboards
mkdir -p dashboards

# ============================================
echo "⚙️  Criando datasources.yaml..."
# ============================================
cat > provisioning/datasources/datasources.yaml << 'EOF'
apiVersion: 1

datasources:
  - name: Static-Cartoes
    type: marcusolsson-static-datasource
    uid: static-cartoes-uid-001
    access: proxy
    isDefault: true
    editable: true
    orgId: 1
    version: 1   # adicione isso
EOF

# ============================================
echo "⚙️  Criando dashboards.yaml..."
# ============================================
cat > provisioning/dashboards/dashboards.yaml << 'EOF'
apiVersion: 1

providers:
  - name: cartoes-provider
    orgId: 1
    folder: Monitoramento
    folderUid: monitoramento-uid
    type: file
    disableDeletion: false
    updateIntervalSeconds: 10
    allowUiUpdates: true
    options:
      path: /var/lib/grafana/dashboards
      foldersFromFilesStructure: false
EOF

# ============================================
echo "📊 Criando dashboard JSON..."
# ============================================
cat > dashboards/cartoes-mundo.json << 'DASHBOARD_EOF'
{
  "title": "Monitoramento Global de Bandeiras",
  "uid": "cartoes-mundo-001",
  "schemaVersion": 36,
  "version": 1,
  "style": "dark",
  "tags": ["cartoes", "visa", "mastercard", "amex"],
  "time": { "from": "now-24h", "to": "now" },
  "timezone": "browser",
  "refresh": "30s",
  "panels": [
    {
      "id": 1,
      "title": "Monitoramento Visa | MasterCard | Amex por Pais",
      "type": "table",
      "gridPos": { "h": 18, "w": 24, "x": 0, "y": 0 },
      "datasource": {
        "type": "marcusolsson-static-datasource",
        "uid": "static-cartoes-uid-001"
      },
      "targets": [
        {
          "refId": "A",
          "schema": {
            "fields": [
              { "name": "pais",           "type": "string" },
              { "name": "bandeira",       "type": "string" },
              { "name": "lat",            "type": "number" },
              { "name": "lon",            "type": "number" },
              { "name": "taxa_aprovacao", "type": "number" },
              { "name": "taxa_recusa",    "type": "number" },
              { "name": "transacoes_dia", "type": "number" },
              { "name": "volume_usd",     "type": "number" },
              { "name": "latencia_ms",    "type": "number" },
              { "name": "uptime",         "type": "number" },
              { "name": "status",         "type": "string" }
            ]
          },
          "frame": {
            "name": "CartoesMundo",
            "data": {
              "values": [
                ["Brasil","Brasil","Brasil","Argentina","Argentina","Argentina","Chile","Chile","Chile","Mexico","Mexico","Mexico","Espanha","Espanha","Espanha","Portugal","Portugal","Portugal","Reino Unido","Reino Unido","Reino Unido"],
                ["Visa","MasterCard","Amex","Visa","MasterCard","Amex","Visa","MasterCard","Amex","Visa","MasterCard","Amex","Visa","MasterCard","Amex","Visa","MasterCard","Amex","Visa","MasterCard","Amex"],
                [-15.7801,-15.7801,-15.7801,-34.6037,-34.6037,-34.6037,-33.4489,-33.4489,-33.4489,19.4326,19.4326,19.4326,40.4168,40.4168,40.4168,38.7169,38.7169,38.7169,51.5074,51.5074,51.5074],
                [-47.9292,-47.9292,-47.9292,-58.3816,-58.3816,-58.3816,-70.6693,-70.6693,-70.6693,-99.1332,-99.1332,-99.1332,-3.7038,-3.7038,-3.7038,-9.1399,-9.1399,-9.1399,-0.1278,-0.1278,-0.1278],
                [91.5,89.3,96.8,86.2,84.7,93.1,90.4,88.9,95.3,87.6,85.4,94.2,93.7,92.1,97.4,92.8,91.5,96.1,78.3,76.9,88.5],
                [8.5,10.7,3.2,13.8,15.3,6.9,9.6,11.1,4.7,12.4,14.6,5.8,6.3,7.9,2.6,7.2,8.5,3.9,21.7,23.1,11.5],
                [1850000,1620000,320000,540000,480000,95000,410000,375000,68000,980000,850000,145000,760000,690000,210000,320000,285000,72000,1250000,1100000,380000],
                [95400000,83700000,48200000,18300000,15900000,12400000,22100000,19800000,9700000,54600000,47200000,31800000,68400000,61500000,45300000,28700000,25400000,14800000,142000000,128500000,87600000],
                [145,162,198,210,235,188,175,192,165,220,248,195,128,142,115,135,148,122,412,438,285],
                [99.95,99.87,99.99,99.72,99.61,99.90,99.88,99.81,99.97,99.74,99.65,99.91,99.96,99.93,99.99,99.94,99.90,99.98,98.41,98.12,99.45],
                ["Operacional","Operacional","Operacional","Alerta","Alerta","Operacional","Operacional","Operacional","Operacional","Alerta","Alerta","Operacional","Operacional","Operacional","Operacional","Operacional","Operacional","Operacional","Critico","Critico","Alerta"]
              ]
            }
          }
        }
      ],
      "fieldConfig": {
        "defaults": {
          "color": { "mode": "thresholds" },
          "thresholds": {
            "mode": "absolute",
            "steps": [
              { "color": "#73BF69", "value": null }
            ]
          },
          "custom": {
            "align": "center",
            "displayMode": "auto",
            "filterable": true
          }
        },
        "overrides": [
          {
            "matcher": { "id": "byName", "options": "pais" },
            "properties": [
              { "id": "displayName", "value": "Pais" },
              { "id": "custom.width", "value": 140 }
            ]
          },
          {
            "matcher": { "id": "byName", "options": "bandeira" },
            "properties": [
              { "id": "displayName", "value": "Bandeira" },
              { "id": "custom.width", "value": 120 }
            ]
          },
          {
            "matcher": { "id": "byName", "options": "lat" },
            "properties": [{ "id": "custom.hidden", "value": true }]
          },
          {
            "matcher": { "id": "byName", "options": "lon" },
            "properties": [{ "id": "custom.hidden", "value": true }]
          },
          {
            "matcher": { "id": "byName", "options": "taxa_aprovacao" },
            "properties": [
              { "id": "displayName", "value": "Aprovacao %" },
              { "id": "unit", "value": "percent" },
              { "id": "custom.width", "value": 130 },
              { "id": "custom.displayMode", "value": "color-background" },
              {
                "id": "thresholds",
                "value": {
                  "mode": "absolute",
                  "steps": [
                    { "color": "#F15B26", "value": null },
                    { "color": "#F2CC0C", "value": 80 },
                    { "color": "#73BF69", "value": 90 }
                  ]
                }
              }
            ]
          },
          {
            "matcher": { "id": "byName", "options": "taxa_recusa" },
            "properties": [
              { "id": "displayName", "value": "Recusa %" },
              { "id": "unit", "value": "percent" },
              { "id": "custom.width", "value": 110 },
              { "id": "custom.displayMode", "value": "color-background" },
              {
                "id": "thresholds",
                "value": {
                  "mode": "absolute",
                  "steps": [
                    { "color": "#73BF69", "value": null },
                    { "color": "#F2CC0C", "value": 10 },
                    { "color": "#F15B26", "value": 20 }
                  ]
                }
              }
            ]
          },
          {
            "matcher": { "id": "byName", "options": "transacoes_dia" },
            "properties": [
              { "id": "displayName", "value": "Transacoes/Dia" },
              { "id": "unit", "value": "short" },
              { "id": "custom.width", "value": 140 }
            ]
          },
          {
            "matcher": { "id": "byName", "options": "volume_usd" },
            "properties": [
              { "id": "displayName", "value": "Volume USD" },
              { "id": "unit", "value": "currencyUSD" },
              { "id": "custom.width", "value": 150 }
            ]
          },
          {
            "matcher": { "id": "byName", "options": "latencia_ms" },
            "properties": [
              { "id": "displayName", "value": "Latencia ms" },
              { "id": "unit", "value": "ms" },
              { "id": "custom.width", "value": 120 },
              { "id": "custom.displayMode", "value": "color-background" },
              {
                "id": "thresholds",
                "value": {
                  "mode": "absolute",
                  "steps": [
                    { "color": "#73BF69", "value": null },
                    { "color": "#F2CC0C", "value": 200 },
                    { "color": "#F15B26", "value": 400 }
                  ]
                }
              }
            ]
          },
          {
            "matcher": { "id": "byName", "options": "uptime" },
            "properties": [
              { "id": "displayName", "value": "Uptime %" },
              { "id": "unit", "value": "percent" },
              { "id": "custom.width", "value": 110 },
              { "id": "custom.displayMode", "value": "color-background" },
              {
                "id": "thresholds",
                "value": {
                  "mode": "absolute",
                  "steps": [
                    { "color": "#F15B26", "value": null },
                    { "color": "#F2CC0C", "value": 99.5 },
                    { "color": "#73BF69", "value": 99.9 }
                  ]
                }
              }
            ]
          },
          {
            "matcher": { "id": "byName", "options": "status" },
            "properties": [
              { "id": "displayName", "value": "Status" },
              { "id": "custom.width", "value": 130 },
              { "id": "custom.displayMode", "value": "color-background" },
              {
                "id": "mappings",
                "value": [
                  {
                    "type": "value",
                    "options": {
                      "Operacional": { "color": "#73BF69", "index": 0, "text": "Operacional" }
                    }
                  },
                  {
                    "type": "value",
                    "options": {
                      "Alerta": { "color": "#F2CC0C", "index": 1, "text": "Alerta" }
                    }
                  },
                  {
                    "type": "value",
                    "options": {
                      "Critico": { "color": "#F15B26", "index": 2, "text": "Critico" }
                    }
                  }
                ]
              }
            ]
          }
        ]
      },
      "options": {
        "cellHeight": "md",
        "showHeader": true,
        "sortBy": [{ "desc": false, "displayName": "Pais" }],
        "footer": {
          "show": true,
          "reducer": ["sum"],
          "fields": ["transacoes_dia", "volume_usd"]
        }
      }
    },
    {
      "id": 2,
      "title": "Mapa Mundi - Taxa de Aprovacao por Bandeira",
      "type": "geomap",
      "gridPos": { "h": 16, "w": 24, "x": 0, "y": 18 },
      "datasource": {
        "type": "marcusolsson-static-datasource",
        "uid": "static-cartoes-uid-001"
      },
      "targets": [
        {
          "refId": "A",
          "schema": {
            "fields": [
              { "name": "pais",           "type": "string" },
              { "name": "bandeira",       "type": "string" },
              { "name": "lat",            "type": "number" },
              { "name": "lon",            "type": "number" },
              { "name": "taxa_aprovacao", "type": "number" },
              { "name": "status",         "type": "string" }
            ]
          },
          "frame": {
            "name": "MapaCartoes",
            "data": {
              "values": [
                ["Brasil","Brasil","Brasil","Argentina","Argentina","Argentina","Chile","Chile","Chile","Mexico","Mexico","Mexico","Espanha","Espanha","Espanha","Portugal","Portugal","Portugal","Reino Unido","Reino Unido","Reino Unido"],
                ["Visa","MasterCard","Amex","Visa","MasterCard","Amex","Visa","MasterCard","Amex","Visa","MasterCard","Amex","Visa","MasterCard","Amex","Visa","MasterCard","Amex","Visa","MasterCard","Amex"],
                [-15.7801,-15.7801,-15.7801,-34.6037,-34.6037,-34.6037,-33.4489,-33.4489,-33.4489,19.4326,19.4326,19.4326,40.4168,40.4168,40.4168,38.7169,38.7169,38.7169,51.5074,51.5074,51.5074],
                [-47.9292,-47.9292,-47.9292,-58.3816,-58.3816,-58.3816,-70.6693,-70.6693,-70.6693,-99.1332,-99.1332,-99.1332,-3.7038,-3.7038,-3.7038,-9.1399,-9.1399,-9.1399,-0.1278,-0.1278,-0.1278],
                [91.5,89.3,96.8,86.2,84.7,93.1,90.4,88.9,95.3,87.6,85.4,94.2,93.7,92.1,97.4,92.8,91.5,96.1,78.3,76.9,88.5],
                ["Operacional","Operacional","Operacional","Alerta","Alerta","Operacional","Operacional","Operacional","Operacional","Alerta","Alerta","Operacional","Operacional","Operacional","Operacional","Operacional","Operacional","Operacional","Critico","Critico","Alerta"]
              ]
            }
          }
        }
      ],
      "fieldConfig": {
        "defaults": {
          "color": { "mode": "thresholds" },
          "thresholds": {
            "mode": "absolute",
            "steps": [
              { "color": "#F15B26", "value": null },
              { "color": "#F2CC0C", "value": 80 },
              { "color": "#73BF69", "value": 90 }
            ]
          },
          "unit": "percent"
        },
        "overrides": []
      },
      "options": {
        "basemap": { "config": {}, "name": "Layer 0", "type": "default" },
        "controls": {
          "mouseWheelZoom": true,
          "showAttribution": true,
          "showScale": true,
          "showZoom": true
        },
        "layers": [
          {
            "config": {
              "showLegend": true,
              "size": { "fixed": 12, "max": 20, "min": 5, "mode": "fixed" },
              "style": {
                "color": { "field": "taxa_aprovacao", "mode": "field" },
                "opacity": 0.85,
                "symbol": { "fixed": "img/icons/marker/circle.svg", "mode": "fixed" },
                "text": { "field": "bandeira", "mode": "field" },
                "textConfig": {
                  "fontSize": 10,
                  "offsetX": 0,
                  "offsetY": -18,
                  "textAlign": "center",
                  "textBaseline": "bottom"
                }
              }
            },
            "location": { "latitude": "lat", "longitude": "lon", "mode": "coords" },
            "name": "Bandeiras",
            "tooltip": true,
            "type": "markers"
          }
        ],
        "tooltip": { "mode": "details" },
        "view": { "allLayers": true, "id": "zero", "lat": 20, "lon": -20, "zoom": 2 }
      }
    }
  ]
}
DASHBOARD_EOF

echo ""
echo "✅ Arquivos criados com sucesso!"
echo ""
echo "📁 Estrutura:"
find . -not -path '*/\.*' -not -path '*/node_modules/*' | head -20