# ♥ LoveCode

Aplicación web para que desarrolladores encuentren su match tecnológico. Los usuarios se registran, exploran perfiles de otros desarrolladores y dan likes. Cuando dos usuarios se dan like mutuamente, se genera un match automáticamente.

---

## Tecnologías utilizadas

- **Java** — backend y servidor HTTP
- **MySQL** — base de datos (contenedor Docker)
- **HTML / CSS / JavaScript** — frontend
- **Maven** — gestión del proyecto y dependencias

---

## Requisitos previos

- Java 17
- Maven
- Docker Desktop

---

## Puesta en marcha

**1. Iniciar la base de datos**
```bash
docker start mysqlLoveCode
```

**2. Iniciar el backend** (puerto 8081)
```bash
mvn exec:java
```

**3. Iniciar el servidor web** (puerto 8080)
```bash
mvn jetty:run
```

**4. Abrir en el navegador**
```
http://localhost:8080/login.html
```

> También puedes usar el script `start.bat` para lanzar todo automáticamente.

---

## Estructura del proyecto

```
backend/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   ├── ApiServer.java        # Servidor HTTP y endpoints REST
│   │   │   ├── DatabaseManager.java  # Conexión y consultas a MySQL
│   │   │   └── Main.java             # Consola de administración de la BD
│   │   └── webapp/
│   │       ├── login.html
│   │       ├── registro.html
│   │       ├── perfiles.html
│   │       ├── matches.html
│   │       └── miperfil.html
│   └── test/
│       └── java/
│           └── AppTest.java          # Tests unitarios
├── backup.bat                        # Script de backup de la base de datos
├── start.bat                         # Script de inicio de la aplicación
└── pom.xml
```

---

## Endpoints disponibles

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| POST | `/api/registro` | Registra un nuevo usuario |
| POST | `/api/login` | Inicia sesión |
| GET | `/api/perfiles` | Devuelve todos los perfiles |
| POST | `/api/like` | Registra un like entre usuarios |
| GET | `/api/matches` | Devuelve los matches de un usuario |
| GET | `/api/usuario` | Devuelve los datos de un usuario |

---

## Funcionalidades principales

- **Registro** con selección de tecnologías dominadas
- **Login** con contraseña hasheada (SHA-256)
- **Explorador de perfiles** con filtros por rol y tecnología
- **Sistema de likes** con detección automática de match
- **Sección de matches** y perfil propio del usuario
- **Backup** de la base de datos con `backup.bat`
