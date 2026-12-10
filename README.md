# Calls for Service and Use of Force in Berkeley

STAT 159, Final Project, Team 25.
This README covers Ash Htet's part (calls for service and use of force data).

## Aims

We use public data from the Berkeley Police Department to answer two questions:

1. How does call volume differ across incident types and hours of the day, and
   how does priority level differ by incident type?
2. What percentage of Use of Force incidents end in an arrest, and how does
   that percentage differ by the reason force was used?

## Sources

- Data: Berkeley Police Transparency Hub
  (https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/)
  - Calls for Service (362,868 calls)
  - Use of Force, 03/2021 to current (9,959 rows, 1,974 incidents)

## Structure

- data/raw/: downloaded CSV files (not stored in GitHub)
- code/: download script, functions, tests, and one notebook per question
  - download_data.py: downloads the raw data, including the arrest log, which
    these two notebooks do not use
  - ash_utils.py: documented functions used by the analysis
  - test_ash_utils.py: tests for the functions
  - ash_q1.ipynb: Question 1 (source: ash_q1.py)
  - ash_q2b.ipynb: Question 2 (source: ash_q2b.py)
- outputs/: saved figures and summary tables

## Prerequisites

Install Python 3, then the packages:

    python -m pip install pandas requests matplotlib pytest jupytext nbconvert ipykernel

## How to run

Run these from the project folder.

    python code/download_data.py
    cd code
    python -m pytest -q
    python -m jupyter nbconvert --to notebook --execute --inplace ash_q1.ipynb
    python -m jupyter nbconvert --to notebook --execute --inplace ash_q2b.ipynb

## Results

- Priority level mostly follows call type. Parking, noise, advice and security
  check calls are almost all Level 4. Welfare checks and wireless 911 calls are
  almost all Level 2. Theft calls are split across levels.
- 62.4% of Use of Force incidents ended in an arrest.
- Arrest rates ranged from 81.4% when force was used to effect an arrest to
  7.5% for 5150 detentions.

See outputs/ for the figures and tables.

## Assumptions and limits

- The calls and Use of Force data share no incident number, and their address
  formats differ, so we did not link incidents to calls.
- An incident counts as an arrest when any subject in it was arrested.
- Each incident uses the first reason for force listed. Reasons with fewer than
  20 incidents are dropped.
- Priority levels come from the department's own coding. The data does not
  define them.
- Results show association, not cause.

## Reflections

I wanted to compare arrest rates by how each call came in, but none of the Use
of Force incidents matched a call by incident number. I changed the question to
compare arrest rates by the reason force was used. I learned to check that two
datasets can actually be joined before planning an analysis around it.
