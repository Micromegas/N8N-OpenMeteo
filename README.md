# Laboratorio n8n + Open-Meteo

Laboratorio local para practicar la consulta, transformación y almacenamiento de datos meteorológicos con **n8n**, **PostgreSQL** y un dashboard web con **Chart.js**.

## Componentes

| Servicio | Dirección desde Windows | Función |
| --- | --- | --- |
| n8n | http://localhost:5680 | Ejecutar los workflows |
| PostgreSQL | localhost:5434 | Guardar datos históricos y pronósticos |
| Dashboard | http://localhost:8081 | Ver gráficos consultados por n8n |

Open-Meteo ofrece estos endpoints sin API key para este uso. El navegador necesita Internet para cargar Chart.js desde jsDelivr.

## Requisitos

- Docker Desktop con Docker Compose
- Un navegador web

## Puesta en marcha

1. Copiar `.env.example` como `.env`.
2. Cambiar `POSTGRES_PASSWORD` y `N8N_ENCRYPTION_KEY` por valores propios. Conservar la misma clave de cifrado mientras se mantenga el volumen de n8n.
3. Desde esta carpeta, iniciar los servicios:

   ```powershell
   docker compose up -d
   ```

4. Abrir http://localhost:5680 y completar la configuración inicial de n8n.
5. Para reconstruir el dashboard después de modificar sus archivos:

   ```powershell
   docker compose up -d --build dashboard
   ```

## Base de datos

Ejecutar los scripts SQL en PostgreSQL, en este orden:

1. `sql/01-create-weather-daily.sql`: tabla de observaciones históricas.
2. `sql/02-create-weather-forecast.sql`: tabla de capturas del pronóstico.

Desde n8n, conectarse a PostgreSQL con host `postgres`, puerto `5432`, base y usuario definidos en `.env`.

Para conectarse desde DBeaver en Windows, usar host `localhost`, puerto `5434` y las credenciales de `.env`.

## Workflows de n8n

Importar los archivos JSON de la carpeta `n8n`:

- `OpenMeteo-Pronostico-Diario.json`: consulta el pronóstico de siete días y lo guarda en PostgreSQL. Después de importarlo, seleccionar la credencial Postgres del laboratorio en **Guardar pronostico en PostgreSQL**. Ejecutarlo una vez manualmente y luego activar el workflow para la ejecución diaria a las 07:00 de Buenos Aires.
- `OpenMeteo-Dashboard-API.json`: endpoint que recibe la ciudad y el año, consulta PostgreSQL y devuelve el resumen para los gráficos. Seleccionar la credencial Postgres en **Consultar y resumir PostgreSQL** y activar el workflow. Si se modifica el SQL, se puede copiar desde `sql/03-dashboard-api-query.sql`.

El dashboard filtra automáticamente por el año actual en la zona horaria de Buenos Aires. Para poblar `weather_daily`, ejecutar desde n8n la consulta histórica de Open-Meteo Archive y guardar los resultados en esa tabla; el dashboard muestra los registros disponibles del año seleccionado. El workflow que realiza esa carga histórica no está incluido en esta versión del repositorio: hay que exportarlo desde n8n si se quiere compartir o reproducir también esa etapa. Para mantener los datos actualizados, configurar la carga histórica para que corra periódicamente.

## Capturas de pantalla

### Dashboard

![Resumen anual: temperaturas y precipitaciones](screenshots/dashboard-resumen-anual.png)

![Ranking mensual](screenshots/dashboard-ranking-mensual.png)

![Pronóstico de siete días](screenshots/dashboard-pronostico-7-dias.png)

### Workflows de n8n

![Workflow de consultas mensuales](screenshots/workflow-consultas-mensuales.png)

![Workflow de la API del dashboard](screenshots/workflow-dashboard-api.png)

![Workflow de pronóstico diario](screenshots/workflow-pronostico-diario.png)

![Workflow de carga histórica](screenshots/workflow-carga-historica.png)
## Comandos útiles

```powershell
docker compose ps
docker compose logs -f n8n
docker compose logs -f postgres
docker compose down
```

`docker compose down` conserva los datos. `docker compose down -v` elimina los volúmenes de PostgreSQL y n8n, incluidos los datos, workflows y credenciales guardados.

## Licencia

Este proyecto se distribuye bajo la licencia MIT. Consultar `LICENSE`.