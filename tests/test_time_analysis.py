import pandas as pd
from scripts.time_analysis import weekend_analysis, nighttime_analysis


def test_weekend_analysis():
    df = pd.DataFrame({
        "Datetime": pd.to_datetime([
            "2026-11-06 10:00",
            "2026-11-07 12:00",
            "2026-11-08 14:00"
        ])
    })

    result = weekend_analysis(df, "2026-11-06", "2026-11-08")

    assert result["Weekday"] == 1
    assert result["Weekend"] == 1


def test_nighttime_analysis():
    df = pd.DataFrame({
        "Datetime": pd.to_datetime([
            "2026-11-06 10:00",
            "2026-11-06 14:00",
            "2026-11-06 22:00"
        ])
    })

    result = nighttime_analysis(df, "2026-11-06", "2026-11-06")

    assert result["Daytime"] == 2
    assert result["Nighttime"] == 1