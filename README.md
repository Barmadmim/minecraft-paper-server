

# 🧱 Servidor de Minecraft Paper 1.21.8 con Docker y Plugins

Este proyecto te permite crear un **servidor de Minecraft 1.21.8 (PaperMC)** completamente funcional dentro de **Docker**, con soporte para **plugins** (como PlayerKits 2), **acceso LAN**, y configuración persistente.

---

## 🧩 Características

- ⚙️ Basado en **PaperMC 1.21.8** (compatible con Bukkit/Spigot)
- 🧰 Soporte completo para **plugins**
- 🌐 Acceso **LAN** o remoto (puerto 25565)
- 🐳 Totalmente **contenedorizado con Docker**
- 💾 **Persistencia** de mundos, logs y configuraciones
- 🔁 Reinicio automático (con `docker-compose`)
- ⏱ Compatible con **mods tipo híbrido** (usando Mohist/Arclight opcional)

---

## 📂 Estructura del proyecto

```

minecraft-server/
├── Dockerfile
├── docker-compose.yml
├── eula.txt
├── server.properties
├── plugins/
│   └── PlayerKits-2.0.jar
├── world/
├── logs/
└── README.md

````

---

## ⚙️ Requisitos previos

- 🧠 Conocimientos básicos de línea de comandos
- 💻 Tener **Docker** y **Docker Compose** instalados  
  Descarga desde: [https://www.docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop)

Verifica que Docker funcione:
```bash
docker -v
````

---

## 🚀 Instalación paso a paso

### 1️⃣ Clona o crea la carpeta del servidor

```bash
mkdir minecraft-server
cd minecraft-server
mkdir plugins
```

> Aquí se guardarán el mundo, logs y tus plugins.

---

### 2️⃣ Crea el archivo `Dockerfile`

```dockerfile
# ruta/Dockerfile
FROM eclipse-temurin:21-jdk
WORKDIR /server

# Variables de versión
ENV PAPER_VERSION=1.21.8
ENV PAPER_BUILD=5

# Instala herramientas y descarga PaperMC
RUN apt-get update && apt-get install -y curl && \
    curl -L -o paperclip.jar \
    https://api.papermc.io/v2/projects/paper/versions/${PAPER_VERSION}/builds/${PAPER_BUILD}/downloads/paper-${PAPER_VERSION}-${PAPER_BUILD}.jar

# Copia plugins y configuraciones
COPY ./plugins ./plugins
COPY ./eula.txt .
COPY ./server.properties .

# Aceptar EULA
RUN echo "eula=true" > eula.txt

EXPOSE 25565

# Inicia el servidor
CMD ["java", "-Xmx4G", "-jar", "paperclip.jar", "--nogui"]
```

> 🔁 Si sale error de build, cambia `PAPER_BUILD` por el último disponible desde [https://papermc.io/downloads](https://papermc.io/downloads).

---

### 3️⃣ Crea el archivo `docker-compose.yml`

```yaml
# ruta/docker-compose.yml
version: '3.8'

services:
  minecraft:
    build: .
    container_name: minecraft-paper
    restart: unless-stopped
    ports:
      - "25565:25565"
    volumes:
      - ./plugins:/server/plugins
      - ./world:/server/world
      - ./logs:/server/logs
    environment:
      - TZ=America/Bogota
    stdin_open: true
    tty: true
```

---

### 4️⃣ Acepta el EULA

```txt
# ruta/eula.txt
eula=true
```

---

### 5️⃣ Configura tu servidor (`server.properties`)

```properties
# ruta/server.properties
server-port=25565
motd=Minecraft Server with PlayerKits 2
enable-command-block=true
online-mode=false
allow-flight=true
max-players=10
spawn-protection=0
view-distance=10
```

> ⚠️ `online-mode=false` permite jugar en LAN sin cuenta Mojang.
> Cambia a `true` si vas a usarlo públicamente.

---

### 6️⃣ Agrega tus plugins

Descarga plugins `.jar` (por ejemplo, [PlayerKits 2](https://modrinth.com/project/playerkits-2))
y colócalos dentro de la carpeta:

```
minecraft-server/plugins/
```

---

### 7️⃣ Construye la imagen Docker

```bash
docker build -t minecraft-paper:1.21.8 .
```

Esto descargará Java, PaperMC y configurará todo automáticamente.
La primera vez puede tardar unos minutos ⏳.

---

### 8️⃣ Inicia el servidor

#### Opción A — Con Docker directamente:

```bash
docker run -d \
  --name minecraft-paper \
  -p 25565:25565 \
  -v ./plugins:/server/plugins \
  -v ./world:/server/world \
  minecraft-paper:1.21.8
```

#### Opción B — Con Docker Compose:

```bash
docker compose up -d
```

---

## 🕹️ Conectarte desde Minecraft

1. Abre **Minecraft Java Edition 1.21.8**
2. Ve a **Multiplayer → Direct Connection**
3. Ingresa la dirección IP de tu PC + puerto:

```
192.168.X.X:25565
```

---

## 🌐 Cómo obtener tu IP local

### 🪟 En Windows:

```bash
ipconfig
```

Busca la línea:

```
Dirección IPv4 . . . . . : 192.168.0.10
```

### 🐧 En Linux o macOS:

```bash
hostname -I
```

> Cualquier dirección que empiece por `192.168.` o `10.` es tu IP LAN.
> Tus amigos deben estar en la misma red Wi-Fi o cableada.

---

## 🧰 Comandos útiles

### Ver el estado del servidor:

```bash
docker ps
```

### Ver logs en tiempo real:

```bash
docker logs -f minecraft-paper
```

### Entrar a la consola del servidor:

```bash
docker attach minecraft-paper
```

(Salir sin detenerlo: `Ctrl + P`, luego `Ctrl + Q`)

### Detener el servidor:

```bash
docker stop minecraft-paper
```

### Eliminar el contenedor:

```bash
docker rm -f minecraft-paper
```

---

## 🧠 Consejos y extras

### 🔄 Actualizar Paper a una versión más reciente:

Edita en el `Dockerfile`:

```dockerfile
ENV PAPER_VERSION=1.21.8
ENV PAPER_BUILD=5
```

Y vuelve a ejecutar:

```bash
docker build -t minecraft-paper:1.21.8 .
docker compose up -d --build
```

---

### 📦 Mantener los datos persistentes

* Tus mundos están en `./world`
* Tus logs en `./logs`
* Tus plugins en `./plugins`

Si borras el contenedor, esos datos **no se pierden**.

---

### ⚙️ Hacerlo accesible fuera de LAN

1. Abre el puerto **25565** en tu router (port forwarding)
2. Usa tu **IP pública** (puedes verla en [https://whatismyipaddress.com/](https://whatismyipaddress.com/))
3. Si tu IP es dinámica, usa **No-IP** o **DuckDNS**

---

### 🪄 Descarga automática de plugins (opcional)

Puedes automatizar la descarga de PlayerKits 2 en tu `Dockerfile`:

```dockerfile
RUN mkdir -p plugins && \
    curl -L -o plugins/PlayerKits.jar https://cdn.modrinth.com/data/1Vg4OQ5L/versions/latest/PlayerKits-2.0.jar
```

---

## ✅ Créditos y Licencia

* **PaperMC**: [https://papermc.io/](https://papermc.io/)
* **PlayerKits 2**: [https://modrinth.com/project/playerkits-2](https://modrinth.com/project/playerkits-2)
* Licencia: MIT

---

## 💬 Soporte

Si tienes problemas para conectar por LAN o configurar los plugins:

1. Verifica tu firewall (permite Java y Docker).
2. Revisa que ambos jugadores estén en la misma red.
3. Confirma el puerto `25565` abierto en el contenedor:

   ```bash
   docker port minecraft-paper
   ```
4. Si usas otra red o quieres jugar a distancia, usa **Radmin VPN** o **ZeroTier**.

---

🎉 ¡Listo!
Ahora tienes tu propio **servidor Minecraft 1.21.8 con plugins**, totalmente portable en Docker, listo para LAN o Internet.