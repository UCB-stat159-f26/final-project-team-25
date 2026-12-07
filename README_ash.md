# Ash's Part: Calls for Service and Use of Force

## Questions
1. How does call volume differ across incident types and hours of the day, and how does priority level differ by incident type?
2. What percentage of Use of Force incidents end in an arrest, and how does that percentage differ by the reason force was used?

## Data
Both datasets come from the Berkeley Police Transparency Hub.
- Calls for Service (callsforservice_csv): 362,868 calls.
- Use of Force (03/2021 to current): 9,959 rows, 1,974 incidents.

The raw files are not stored in GitHub. code/download_data.py downloads them into data/raw/.

## How to run
Run these steps from the project folder.

    python -m pip install pandas requests matplotlib pytest jupytext nbconvert ipykernel
    python code/download_data.py
    cd code
    python -m pytest -q
    python -m jupyter nbconvert --to notebook --execute --inplace ash_q1.ipynb
    python -m jupyter nbconvert --to notebook --execute --inplace ash_q2b.ipynb

## Files
- code/ash_utils.py: five documented functions used by the notebooks.
- code/test_ash_utils.py: tests for the functions.
- code/ash_q1.ipynb: Question 1 analysis. The matching .py file is its source.
- code/ash_q2b.ipynb: Question 2 analysis. The matching .py file is its source.
- code/download_data.py: downloads the raw data.
- outputs/: saved figures and summary tables.

## Main results
- 62.4% of Use of Force incidents ended in an arrest.
- Arrest rates ran from 81.4% when force was used to effect an arrest to 7.5% for 5150 detentions.
- Priority level follows call type. Parking, noise, advice and security check calls are almost all Level 4. Welfare checks and wireless 911 calls are almost all Level 2.

## Assumptions and limits
- The two datasets share no incident number, and their address formats differ, so we did not link incidents to calls.
- An incident counts as an arrest when any subject in it was arrested.
- Each incident uses the first reason for force listed. Reasons with fewer than 20 incidents are dropped.
- Priority levels come from the department's own coding. The data does not define them.
- Results show association, not cause.
