import pandas as pd
from ash_utils import add_local_hour, arrests_by_source, flag_incidents, type_hour_table

def test_local_hour():
    df = pd.DataFrame({"t": [0]})
    assert add_local_hour(df, "t")["hour"][0] == 16

def test_type_hour_table():
    df = pd.DataFrame({"Call_Type": ["A", "A"], "hour": [1, 1]})
    assert type_hour_table(df).loc["A", 1] == 2

def test_flag_and_source():
    force = pd.DataFrame({"id": ["1", "1", "2"], "a": ["No", "Yes", "No"]})
    flags = flag_incidents(force, "id", "a", "yes")
    assert flags["arrested"].tolist() == [True, False]
    calls = pd.DataFrame({"Incident_Number": ["1"], "Source": ["Officer"]})
    table = arrests_by_source(flags, calls, "id")
    assert table.loc["Officer", "arrest_pct"] == 100

def test_arrest_by_group():
    from ash_utils import arrest_by_group
    df = pd.DataFrame({"id": [1, 2, 3, 4], "a": ["Yes", "No", "Yes", "Yes"],
                       "r": ["x", "x", "y", "y"]})
    out = arrest_by_group(df, "id", "a", "yes", "r", min_count=1)
    assert out.loc["y", "arrest_pct"] == 100
    assert out.loc["x", "arrest_pct"] == 50
