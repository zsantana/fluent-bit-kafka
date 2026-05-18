#!/bin/bash

# Script para reiniciar os containers Docker

set -e

echo "Parando e removendo containers e volumes..."
docker compose down -v

echo "Iniciando containers com recriação forçada..."
docker compose up -d --force-recreate

echo "✓ Containers reiniciados com sucesso!"

docker compose logs fluent-bit -f
