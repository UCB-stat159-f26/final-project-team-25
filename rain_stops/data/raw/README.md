# **Data**

## ❀ Purpose ❀
This directory contains the raw and processed data used to see whether **Berkeley police make fewer stops when it rains**. The analysis depends primarily on BPD's RIPA Stop Data, with NOAA daily rainfall as supporting data.

# ❀ raw ❀

Contains the original csv downloads, renamed. The pipeline reads these files but doesn't modifies them.

**stops_2020_2023.csv**
- BPD Stop Data from the City of Berkeley Open Data portal, downloaded as RIPAData.csv
- covers 2020-10-01 to 2023-12-31

**stops_2024_current.csv**
- BPD Stop Data 2024 to current from the City of Berkeley Open Data portal, downloaded as Berkeley_PD_Stop_Data_2024-Current.csv
- covers 2024-01-01 to 2026-05-26

**noaa_ghcnd_berkeley.csv**
- NOAA Climate Data Online, Daily Summaries (GHCN-Daily), order 4443219
- covers 2020-10-01 to 2026-05-31

> **Note:** *all files downloaded 2026-12-06. Stop files contain one row per person per stop, so a stop with three people has three rows. The older stop file contains 3 stray 2024 records, which are dropped during cleaning.*

## *NOAA Order Settings*

To re-download the weather data, order **Daily Summaries** from NOAA Climate Data Online with the following settings.
- date range 2020-10-01 to 2026-05-31
- Custom GHCN-Daily CSV output, metric units
- station name, geographic location, and data flags included
- data types **PRCP**, **TMAX**, and **TMIN**

**Stations**
- **US1CAAL0034** BERKELEY 1.1 NE, volunteer rain gauge, complete for the study period and used as the main rain source
- **US1CAAL0060** BERKELEY 2.0 NE, volunteer rain gauge from March 2022, used to fill gaps and check agreement
- **USC00040693** BERKELEY, campus station, used for temperature through August 2025

# ❀ processed ❀

Contains cleaned data created by the cleaning scripts. Rebuilt with **make data**.

**stops_clean.csv**
- created by scripts/cleaning/clean_stops.R
- one row per stop, with date, stop type, whether it was dispatched, reason, traffic violation type, and result

**daily_weather.csv**
- created by scripts/cleaning/clean_weather.R
- one row per day, with rainfall, the station it came from, and high and low temperature

**daily_panel.csv**
- created by scripts/build_daily.R
- one row per day, with the number of stops, rainfall, whether the day was rainy, rain intensity, day of week, month, week, and which stop file the day came from

**daily_counts_by_category.csv**
- created by scripts/build_daily.R
- one row per day per kind of stop, used to model which kinds of stops disappear when it rains

## *Column Notes*

**rain_mm**
- rain that fell on that day. Gauges are read around 7 am and NOAA files each reading under that morning, so the next morning's reading is used. prcp_recorded is the unshifted reading.

**rainy**
- equals 1 when rain_mm is at least 1 mm.

**reason**
- rebuilt from which follow-up fields were filled in, since the newer stop file has no primary reason column. Matches the published reason for every stop in the older file.

**result**
- most serious outcome of the stop, in order of arrest or cite and release, citation, warning, then no action or other.

> **Note:** *processed files are committed so results can be checked without rerunning the pipeline, but **make** will regenerate them from the raw data.*