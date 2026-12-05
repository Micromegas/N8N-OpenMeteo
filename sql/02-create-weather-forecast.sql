CREATE TABLE IF NOT EXISTS weather_forecast (
  city TEXT NOT NULL,
  forecast_run_date DATE NOT NULL,
  forecast_date DATE NOT NULL,
  temperature_max_c NUMERIC(5,2),
  temperature_min_c NUMERIC(5,2),
  precipitation_mm NUMERIC(8,2),
  wind_speed_max_kmh NUMERIC(7,2),
  weather_code SMALLINT,
  collected_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (city, forecast_run_date, forecast_date)
);

CREATE INDEX IF NOT EXISTS idx_weather_forecast_target_date
  ON weather_forecast (city, forecast_date);
