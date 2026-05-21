#!/bin/bash

# Controlla che la cartella .devcontainer sia presente qui
if [ ! -d ".devcontainer" ]; then
    echo "❌ Errore: la cartella .devcontainer non è in questa posizione!"
    echo "Assicurati di lanciare lo script dall'interno della cartella 'products'."
    exit 1
fi

echo "🔄 1. Reset dell'ambiente in corso (pulizia vecchi container)..."
docker compose -f .devcontainer/docker-compose.yml down > /dev/null 2>&1

echo "🚀 2. Avvio dei servizi (PHP, MySQL, phpMyAdmin)..."
docker compose -f .devcontainer/docker-compose.yml up -d

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 AMBIENTE CODESPACES PRONTO E ATTIVO!"
    echo "--------------------------------------------------------"
    echo "🖥️  Interfaccia phpMyAdmin : Porta 8080"
    echo "🌐 Server Web (La tua API)  : Porta 8000"
    echo "--------------------------------------------------------"
    echo "🔑 Credenziali phpMyAdmin:"
    echo "   Username: root | Password: (lascia vuoto)"
    echo "--------------------------------------------------------"
    echo "👉 Controlla la scheda 'Ports' in basso in VS Code e apri"
    echo "   le porte nel browser cliccando sull'icona del mappamondo."
    echo ""
    echo "📝 Nota per i test dell'API: l'URL base sarà:"
    echo "   https://<tuo-codespace>-8000.app.githubpreview.dev/products/api.php"
else
    echo "❌ Errore durante l'avvio di Docker Compose. Controlla la sintassi del file .yml"
fi