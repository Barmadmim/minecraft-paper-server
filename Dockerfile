# Imagen base de Java 21
FROM eclipse-temurin:21-jdk

WORKDIR /server
ENV PAPER_VERSION=1.21.8

# Instalar dependencias, ngrok y descargar Paper
RUN apt-get update && apt-get install -y curl jq unzip && \
    curl -s https://ngrok-agent.s3.amazonaws.com/ngrok.asc | tee /etc/apt/trusted.gpg.d/ngrok.asc >/dev/null && \
    echo "deb https://ngrok-agent.s3.amazonaws.com buster main" | tee /etc/apt/sources.list.d/ngrok.list && \
    apt-get update && apt-get install -y ngrok && \
    BUILD=$(curl -s https://api.papermc.io/v2/projects/paper/versions/${PAPER_VERSION} | jq -r '.builds[-1]') && \
    curl -o paperclip.jar https://api.papermc.io/v2/projects/paper/versions/${PAPER_VERSION}/builds/${BUILD}/downloads/paper-${PAPER_VERSION}-${BUILD}.jar

# Copiar plugins, configs y script de entrada
COPY ./plugins ./plugins
COPY ./eula.txt .
COPY ./server.properties .
COPY ./entrypoint.sh .

RUN chmod +x entrypoint.sh && echo "eula=true" > eula.txt

EXPOSE 25565

# Token de ngrok (si lo tienes)
ENV NGROK_AUTHTOKEN=34DBXc7esinxMw9lGCryw5pdxb4_koL17HUzLr3rJ3LxQMm8

ENTRYPOINT ["./entrypoint.sh"]
