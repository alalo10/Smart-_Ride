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

## Valores fijos (enums) para la app y la web

Varios campos solo aceptan ciertos valores. En el JSON viajan como texto, **en mayúsculas y con guion bajo, exactamente como aparecen aquí**. Si la app envía otro texto (por ejemplo `"Tarde"` o `"MAÑANA"`), el backend responde con error **400** y no guarda nada.

En pantalla cada frontend puede mostrar un texto más amigable (por ejemplo `BICICLETA_ELECTRICA` → "Bicicleta eléctrica"), pero hacia el backend siempre se envía el valor original.

| Campo | Valores permitidos |
| --- | --- |
| `rol` | `ESTUDIANTE`, `VIGILANTE`, `ADMINISTRADOR` |
| `estadoPerfil` | `PRE_REGISTRADO`, `COMPLETO` |
| `tipoDocumento` | `CC`, `TI`, `CE`, `PPT`, `PASAPORTE` |
| `genero` | `MASCULINO`, `FEMENINO`, `OTRO`, `NO_INFORMA` |
| `estado` (etiqueta NFC) | `DISPONIBLE`, `ASIGNADA`, `EN_ALERTA`, `INACTIVA`, `PERDIDA` |
| `tipo` (vehículo) | `BICICLETA`, `BICICLETA_ELECTRICA`, `MONOPATIN`, `MONOPATIN_ELECTRICO`, `OTRO` |
| `estadoRegistro` (vehículo) | `PENDIENTE`, `COMPLETO` |
| `estadoActual` (vehículo) | `DENTRO`, `FUERA` |
| `motivoFin` (asignación) | `CAMBIO_VEHICULO`, `ETIQUETA_PERDIDA`, `FRAUDE`, `BAJA` |
| `jornada` | `MANANA`, `TARDE`, `NOCHE` (sin Ñ) |
| `tipoCierre` (turno) | `CIERRE_SESION`, `AUTOMATICO` |
| `tipoMovimiento` | `ENTRADA`, `SALIDA` |
| `motivo` (lectura inválida) | `NO_REGISTRADA`, `SIN_ASIGNAR`, `INACTIVA`, `PERDIDA` |
| `estadoPrestamo` | `ACTIVO`, `FINALIZADO`, `VENCIDO` |
| `tipoDiscrepancia` (alerta) | `PERSONA`, `VEHICULO`, `PRESTAMO`, `OTRO` |
| `gravedad` (alerta) | `LEVE`, `GRAVE` |
| `estadoAlerta` | `ABIERTA`, `NOTIFICADA`, `RESUELTA`, `DESCARTADA` |
| `tipo` (token) | `VERIFICAR_CORREO`, `RECUPERAR_PASSWORD` (uso interno del backend) |

Las fechas viajan en formato ISO 8601 con zona horaria, por ejemplo `2026-12-22T14:30:00-05:00`.

## Documentación de la API (Swagger)

Con el proyecto levantado, la documentación de todos los endpoints está en
<http://localhost:8080/swagger-ui.html>. Ahí se ve qué recibe y qué devuelve cada uno,
los valores permitidos de cada enum, y se pueden probar con **Try it out**.

Solo está disponible en desarrollo (perfil `dev`, el que usa `docker compose`).

Endpoints disponibles por ahora:

| Endpoint | Para qué |
| --- | --- |
| `GET /api/porterias` | Porterías activas, en orden alfabético |
| `GET /api/lecturas/{uid}` | Lo que ve el vigilante al leer una etiqueta: vehículo, propietario, préstamo activo y alerta abierta. Si `valida` es `false`, `motivo` dice por qué |
| `GET /api/fotos?ruta=...` | Una foto a partir de la ruta que traen las respuestas (por ejemplo `fotoPersona`) |

UID de prueba: `04A10000000001` (normal), `04A10000000002` (prestada), `04A10000000003` (con alerta),
`04A10000000004` (perdida), `04A10000000009` (sin asignar).
