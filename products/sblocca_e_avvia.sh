#!/bin/bash

echo "🕵️‍♂️ 1. Ricerca di server fantasma sulla porta 8000..."
PID_PORTA=$(lsof -t -i:8000)

if [ -z "$PID_PORTA" ]; then
    echo "✅ La porta 8000 è già libera."
else
    echo "⚠️ Trovato processo fantasma (PID: $PID_PORTA) che blocca la porta 8000."
    echo "💥 Uccisione del processo in corso..."
    kill -9 $PID_PORTA 2>/dev/null
    killall php 2>/dev/null
    sleep 2
    echo "✅ Porta 8000 liberata con successo!"
fi

echo "🔄 2. Pulizia preventiva dei container Docker..."
if [ -d ".devcontainer" ]; then
    docker compose -f .devcontainer/docker-compose.yml down > /dev/null 2>&1
else
    echo "❌ Errore: Assicurati di lanciare lo script dall'interno della cartella 'products'!"
    exit 1
fi

echo "🚀 3. Avvio dell'ambiente Docker (PHP + MySQL + phpMyAdmin)..."
docker compose -f .devcontainer/docker-compose.yml up -d

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 AMBIENTE RIPRISTINATO E ATTIVO!"
    echo "--------------------------------------------------------"
    echo "🖥️  phpMyAdmin : Porta 8080"
    echo "🌐 API PHP     : Porta 8000"
    echo "--------------------------------------------------------"
else
    echo "❌ Errore critico durante l'avvio di Docker."
fi
