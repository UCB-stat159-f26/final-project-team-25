import pandas as pd


def weekend_analysis(df, start, end):
    """
    Calculate average events per weekday and weekend day.
    Parameters:
        df (pd.DataFrame): Filtered data with a Datetime column.
        start (str): Start date of analysis.
        end (str): End date of analysis.
    Returns:
        dict: Average weekday and weekend events per day.
    """
    dates = pd.date_range(start, end, freq="D")
    weekend_days = sum(dates.day_of_week >= 5)
    weekday_days = sum(dates.day_of_week < 5)
    weekend_events = sum(df["Datetime"].dt.day_of_week >= 5)
    weekday_events = sum(df["Datetime"].dt.day_of_week < 5)
    return {
        "Weekday": weekday_events / weekday_days,
        "Weekend": weekend_events / weekend_days
    }


def nighttime_analysis(df, start, end):
    """
    Calculate average daytime and nighttime events.
    Parameters:
        df (pd.DataFrame): Filtered data with a Datetime column.
        start (str): Start date of analysis.
        end (str): End date of analysis.
    Returns:
        dict: Average events per daytime and nighttime period.
    """
    days = len(pd.date_range(start, end, freq="D"))
    hours = df["Datetime"].dt.hour
    daytime_events = sum((hours >= 6) & (hours < 18))
    nighttime_events = sum((hours >= 18) | (hours < 6))
    return {
        "Daytime": daytime_events / days,
        "Nighttime": nighttime_events / days
    }