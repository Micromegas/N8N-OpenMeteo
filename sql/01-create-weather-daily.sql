CREATE TABLE IF NOT EXISTS weather_daily (
  city TEXT NOT NULL,
  observation_date DATE NOT NULL,
  temperature_max_c NUMERIC(5,2),
  temperature_min_c NUMERIC(5,2),
  precipitation_mm NUMERIC(8,2),
  wind_speed_max_kmh NUMERIC(7,2),
  weather_code SMALLINT,
  collected_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (city, observation_date)
);