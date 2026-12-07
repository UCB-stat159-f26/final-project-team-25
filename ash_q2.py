import sys
import pandas as pd
from ash_utils import arrests_by_source, flag_incidents

force = pd.read_csv("data/raw/use_of_force.csv", low_memory=False)
if len(sys.argv) != 4:
    print(list(force.columns))
    print(force.head(5).T)
    for col in force.columns:
        if "arrest" in col.lower():
            print(force[col].value_counts(dropna=False))
    sys.exit('Usage: python ash_q2.py ID_COLUMN ARREST_COLUMN "ARREST_VALUE"')

id_col, arrest_col, value = sys.argv[1:]
incidents = flag_incidents(force, id_col, arrest_col, value)
print("Incidents:", len(incidents))
print("Ending in arrest (%):", round(100 * incidents["arrested"].mean(), 1))
calls = pd.read_csv("data/raw/calls.csv", low_memory=False)
table = arrests_by_source(incidents, calls, id_col)
print(table)
table.to_csv("figures/q2_by_source.csv")
