import pandas as pd

def add_local_hour(df, time_col):
    """Add the Berkeley local hour.

    Inputs: df (DataFrame), time_col (str, epoch milliseconds in UTC).
    Output: DataFrame copy with an integer-like hour column.
    """
    out = df.copy()
    times = pd.to_datetime(out[time_col], unit="ms", utc=True)
    out["hour"] = times.dt.tz_convert("America/Los_Angeles").dt.hour
    return out

def type_hour_table(df, top=10):
    """Count calls by type and hour.

    Inputs: df (DataFrame with Call_Type and hour), top (int).
    Output: DataFrame, call types as rows and hours 0-23 as columns.
    """
    names = df["Call_Type"].value_counts().head(top).index
    table = pd.crosstab(df["Call_Type"], df["hour"])
    return table.reindex(index=names, columns=range(24), fill_value=0)

def flag_incidents(df, id_col, arrest_col, arrest_value):
    """Mark whether each incident has an arrest.

    Inputs: df (DataFrame), id_col, arrest_col, arrest_value (str).
    Output: DataFrame with one row per incident: id_col and arrested (bool).
    """
    match = df[arrest_col].astype(str).str.strip().str.lower()
    out = df[[id_col]].assign(arrested=match == arrest_value.strip().lower())
    return out.groupby(id_col, as_index=False)["arrested"].max()

def arrests_by_source(incidents, calls, id_col):
    """Compare arrest percentage by call source.

    Inputs: incidents (output of flag_incidents), calls (DataFrame with
    Incident_Number and Source), id_col (str).
    Output: DataFrame with incident count and arrest percentage per Source.
    """
    left = incidents.assign(key=incidents[id_col].astype(str).str.strip())
    right = calls.assign(key=calls["Incident_Number"].astype(str).str.strip())
    right = right[["key", "Source"]].drop_duplicates("key")
    merged = left.merge(right, on="key", how="left")
    merged["Source"] = merged["Source"].fillna("No matching call")
    table = merged.groupby("Source")["arrested"].agg(["count", "mean"])
    table["arrest_pct"] = (100 * table.pop("mean").astype(float)).round(1)
    return table

def arrest_by_group(df, id_col, arrest_col, arrest_value, group_col, min_count=20):
    """Arrest percentage by group, one row per incident.

    Inputs: df (DataFrame), id_col, arrest_col, arrest_value (str),
    group_col (str), min_count (int, smallest group size kept).
    Output: DataFrame with incident count and arrest percentage per group,
    highest percentage first.
    """
    flags = flag_incidents(df, id_col, arrest_col, arrest_value)
    first = df.drop_duplicates(id_col)[[id_col, group_col]]
    merged = flags.merge(first, on=id_col)
    table = merged.groupby(group_col)["arrested"].agg(["count", "mean"])
    table["arrest_pct"] = (100 * table.pop("mean").astype(float)).round(1)
    return table[table["count"] >= min_count].sort_values("arrest_pct", ascending=False)
