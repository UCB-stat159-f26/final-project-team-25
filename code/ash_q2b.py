import matplotlib.pyplot as plt
import pandas as pd
from ash_utils import arrest_by_group

force = pd.read_csv("../data/raw/use_of_force.csv", low_memory=False)
force["Use of Force Reason"] = force["Use of Force Reason"].str.strip()
table = arrest_by_group(force, "Incident Number", "Subject Arrested", "Yes",
                        "Use of Force Reason", min_count=20)
table.to_csv("../outputs/q2_by_reason.csv")
print(table)
ax = table["arrest_pct"].sort_values().plot.barh(figsize=(10, 6))
ax.set_xlabel("Percent of incidents ending in arrest")
ax.set_title("Use of Force: arrest rate by reason for force")
plt.tight_layout()
plt.savefig("../outputs/q2_by_reason.png", dpi=200)
