from pathlib import Path
import matplotlib.pyplot as plt
import pandas as pd
from ash_utils import add_local_hour, type_hour_table

calls = pd.read_csv("../data/raw/calls.csv", low_memory=False)
table = type_hour_table(add_local_hour(calls, "CreateDatetime"))
Path("../outputs").mkdir(exist_ok=True)
table.to_csv("../outputs/q1_type_hour.csv")
fig, ax = plt.subplots(figsize=(12, 6))
image = ax.imshow(table, aspect="auto", cmap="Blues")
ax.set_xticks(range(24))
ax.set_yticks(range(len(table)), table.index)
ax.set_xlabel("Hour of day (Berkeley time)")
ax.set_title("Calls for service: top 10 call types by hour")
fig.colorbar(image, label="Calls")
fig.tight_layout()
fig.savefig("../outputs/q1_type_hour.png", dpi=200)
print(table)

top = calls[calls["Call_Type"].isin(table.index)]
priority = pd.crosstab(top["Call_Type"], top["Priority"].fillna("Missing"),
                       normalize="index").mul(100).round(1)
priority.to_csv("../outputs/q1_type_priority.csv")
ax = priority.plot.barh(stacked=True, figsize=(12, 6))
ax.set_xlabel("Percent of calls")
ax.set_title("Priority level by call type")
ax.legend(title="Priority", bbox_to_anchor=(1, 1))
plt.tight_layout()
plt.savefig("../outputs/q1_type_priority.png", dpi=200)
print(priority)
