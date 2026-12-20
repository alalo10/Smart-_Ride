# Documentos
- [Informe de Registro de tema](docs/FormularioRegistroTema.md)

Plan de Trabajo:
https://docs.google.com/document/d/1kVjTzTau2wVJ9p86t8CMtI3uWEDKpJ89XUnEWSA47Zo/edit?usp=sharing

Diagrama Entidad-Relación: Base de datos
https://drive.google.com/file/d/1R1mxwZvRgMRU7W5YP5xWh0GM3oosGwJg/view?usp=sharing

Resumen de diseño del proyecto:
https://claude.ai/artifact/N45fppuNdjJ5rGSfuUrxWH

## Cómo levantar el proyecto en local

Solo se necesita **Docker** con el plugin de Compose. No hace falta instalar Java ni PostgreSQL.

1. Clonar el repositorio y entrar a la carpeta:
   ```bash
   git clone git@github.com:alalo10/Smart-_Ride.git
   cd Smart-_Ride
   ```
2. Crear el archivo `.env` a partir del ejemplo y cambiar `POSTGRES_PASSWORD` y `JWT_SECRET`
   (el `JWT_SECRET` se puede generar con `openssl rand -base64 48`). El `.env` nunca se sube:
   ```bash
   cp .env.example .env
   nano .env
   ```
3. Levantar la base de datos y el backend (la primera vez tarda unos minutos):
   ```bash
   docker compose up -d --build
   ```
4. Comprobar que el backend responde: abrir <http://localhost:8080/actuator/health>, que debe mostrar `{"status":"UP"}`.

Al arrancar, el backend crea las tablas con Flyway y carga datos de prueba ficticios.

**Usuarios de prueba** (contraseña de todos: `SmartRide2026*`):

| Rol | Usuario |
| --- | --- |
| Administrador | `admin` |
| Vigilantes | `vig.cra25.m`, `vig.cra25.t`, `vig.cra27.m`, `vig.cra27.t`, `vig.calle30.m`, `vig.calle30.t` |
| Estudiantes | códigos `2210001` a `2210005` (completos) y `2210006` (pre-registrado) |

**Comandos útiles:**

| Para | Comando |
| --- | --- |
| Ver si todo está encendido | `docker compose ps` |
| Ver el registro del backend | `docker compose logs -f backend` |
| Apagar sin perder datos | `docker compose stop` |
| Volver a encender | `docker compose start` |
| Reconstruir tras cambios en el backend | `docker compose up -d --build` |
| Borrar la base y empezar de cero | `docker compose down -v` y luego `docker compose up -d --build` |

Para probar la app desde un celular, la app debe apuntar a `http://<IP-del-portátil>:8080`,
con el celular y el portátil en la misma red Wi-Fi.

El modelo de la base está en [`docs/BD_TG.drawio`](docs/BD_TG.drawio).
