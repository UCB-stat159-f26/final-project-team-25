from pathlib import Path
import matplotlib.pyplot as plt
import pandas as pd
from ash_utils import add_local_hour, type_hour_table

calls = pd.read_csv("data/raw/calls.csv", low_memory=False)
table = type_hour_table(add_local_hour(calls, "CreateDatetime"))
Path("figures").mkdir(exist_ok=True)
table.to_csv("figures/q1_type_hour.csv")
fig, ax = plt.subplots(figsize=(12, 6))
image = ax.imshow(table, aspect="auto", cmap="Blues")
ax.set_xticks(range(24))
ax.set_yticks(range(len(table)), table.index)
ax.set_xlabel("Hour of day (Berkeley time)")
ax.set_title("Calls for service: top 10 call types by hour")
fig.colorbar(image, label="Calls")
fig.tight_layout()
fig.savefig("figures/q1_type_hour.png", dpi=200)
print(table)
