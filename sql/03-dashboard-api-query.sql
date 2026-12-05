-- Query for the n8n Postgres Execute Query node.
-- Query parameters: $1 = city, $2 = start date, $3 = end date (exclusive).
WITH monthly AS (
  SELECT
    date_trunc('month', observation_date)::date AS month,
    COUNT(*) AS days,
    AVG(temperature_max_c)::numeric AS avg_max_temp_c,
    AVG(temperature_min_c)::numeric AS avg_min_temp_c,
    SUM(precipitation_mm)::numeric AS total_precipitation_mm,
    COUNT(*) FILTER (WHERE precipitation_mm > 0) AS rainy_days,
    MAX(wind_speed_max_kmh)::numeric AS max_wind_kmh
  FROM weather_daily
  WHERE city = $1
    AND observation_date >= $2::date
    AND observation_date < $3::date
  GROUP BY 1
), ranked AS (
  SELECT
    month,
    RANK() OVER (ORDER BY avg_max_temp_c DESC) AS hottest_rank,
    RANK() OVER (ORDER BY total_precipitation_mm DESC) AS wettest_rank
  FROM monthly
), forecast_rows AS (
  SELECT
    city,
    forecast_run_date,
    forecast_date,
    temperature_max_c,
    temperature_min_c,
    precipitation_mm,
    wind_speed_max_kmh,
    weather_code
  FROM weather_forecast
  WHERE city = $1
    AND forecast_run_date = (
      SELECT MAX(forecast_run_date)
      FROM weather_forecast
      WHERE city = $1
    )
)
SELECT json_build_object(
  'city', $1::text,
  'year', EXTRACT(YEAR FROM $2::date)::integer,
  'monthly_summary', COALESCE((
    SELECT json_agg(json_build_object(
      'month', month,
      'days', days,
      'avg_max_temp_c', avg_max_temp_c,
      'avg_min_temp_c', avg_min_temp_c,
      'total_precipitation_mm', total_precipitation_mm,
      'max_wind_kmh', max_wind_kmh
    ) ORDER BY month)
    FROM monthly
  ), '[]'::json),
  'rainfall', COALESCE((
    SELECT json_agg(json_build_object(
      'month', month,
      'total_precipitation_mm', total_precipitation_mm,
      'rainy_days', rainy_days
    ) ORDER BY total_precipitation_mm DESC)
    FROM monthly
  ), '[]'::json),
  'rankings', COALESCE((
    SELECT json_agg(json_build_object(
      'month', ranked.month,
      'hottest_rank', hottest_rank,
      'wettest_rank', wettest_rank
    ) ORDER BY ranked.month)
    FROM ranked
  ), '[]'::json),
  'forecast', COALESCE((
    SELECT json_agg(json_build_object(
      'forecast_run_date', forecast_run_date,
      'forecast_date', forecast_date,
      'temperature_max_c', temperature_max_c,
      'temperature_min_c', temperature_min_c,
      'precipitation_mm', precipitation_mm,
      'wind_speed_max_kmh', wind_speed_max_kmh,
      'weather_code', weather_code
    ) ORDER BY forecast_date)
    FROM forecast_rows
  ), '[]'::json)
) AS dashboard;
