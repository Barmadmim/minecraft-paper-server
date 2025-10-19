#!/bin/bash
# Inicia el túnel Ngrok y luego el servidor Paper

# Arrancar ngrok en segundo plano (TCP al puerto 25565)
ngrok tcp 25565 --log=stdout > /server/ngrok.log &

# Espera unos segundos para que el túnel se cree
sleep 5

# Mostrar la URL del túnel (útil para ver en logs)
echo "==============================="
echo " TÚNEL NGROK ACTIVO:"
grep -o "tcp://[0-9a-zA-Z\.\:]*" /server/ngrok.log | head -n 1
echo "==============================="

# Iniciar Minecraft
exec java -Xmx4G -jar paperclip.jar --nogui
