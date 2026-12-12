# Exploratory Analysis of Berkeley Police Department Transparency Data 
- Final Project — Team 25

## Team Members

- Alexa Munoz
- Ash
- Aarya
- Montserrat Ibarra

## Project Overview

This project explores public safety and police activity in Berkeley
using publicly available datasets from the Berkeley Police Department
Transparency Hub. Our group investigates four different research
questions to better understand patterns in police activity, crime,
traffic collisions, and calls for service.

## Motivation

Understanding patterns in public safety data can help identify trends
and provide useful information to the Berkeley community. Through
our analysis, we aim to explore relationships between different types
of police activity and gain a better understanding of public safety
in Berkeley.

## Data Sources

All datasets were obtained from the
[Berkeley Police Transparency Hub](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/search).

The datasets used include:

- Collision Data (Traffic Safety)
- Arrest Log
- Calls for Service
- Use of Force Data

Daily rainfall from NOAA's Global Historical Climatology Network (Climate Data Online, Daily Summaries) is used as supporting data for the rain and police stops analysis.

## Research Questions

- Do weekends and nighttime hours have higher rates of collisions,
arrests, and police calls?
- When do people call the police in Berkeley, how urgent are the calls, and
how often does use of force end in an arrest? (Ash: calls for service and use
of force)
- Do police stop fewer people when it rains, and what kinds of stops disappear?
- How well do types of calls for service match recorded crimes, and what is the relationship between the two?



## Repository Organization

Each research question is organized into a separate folder containing
its analysis, supporting code, data, and results.

- `weekend_nighttime_analysis/`: Weekend and nighttime analysis
- `calls_vs_recorded_crimes/`: Calls for service and recorded crimes analysis
- `calls_and_use_of_force/` : Calls and Use of force analysis
- `rain_stops/`: Rain and police stops analysis
  
## Installation and Setup

Clone the repository:

```bash
git clone https://github.com/UCB-stat159-f26/final-project-team-25.git
cd final-project-team-25
```

This project uses both Python and R. To create or update
the shared Conda environment with all required dependencies, run:

```bash
make env
```

## Running the Analysis

To reproduce the included analyses and generate the results
and visualizations, run:

```bash
make all
```

Individual analyses can also be executed separately:

```bash
make alexa
make ash
make montse
make aarya
```

Something to note: Ash's analysis automatically downloads its required datasets
from the Berkeley Police Transparency Hub. Since the source
is updated regularly, results may vary slightly over time.

## Testing

Reusable functions are documented and tested to ensure that
the calculations work as expected.

Python tests for the calls and use of force analysis can be run using:

```bash
cd calls_and_use_of_force/code
python -m pytest -q
```

Python tests for the weekend and nighttime analysis can be run using:

```bash
cd weekend_nighttime_analysis
python -m pytest tests/test_time_analysis.py -v
```

R tests for the rain and police stops analysis can be run using:

```bash
cd rain_stops
make test
```
R tests for the calls for service and recorded crimes analysis can be run using:

```bash
cd calls_vs_recorded_crimes
make test
```

## Reproducibility

Raw data, cleaned data, reusable functions, tests, and generated
visualizations are stored in the repository to support reproducibility.

## Project Website

- [Project Website](https://ucb-stat159-f26.github.io/final-project-team-25/)
- [GitHub Repository](https://github.com/UCB-stat159-f26/final-project-team-25)

## Binder
[![Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/UCB-stat159-f26/final-project-team-25/main)


## License

This project follows the Reproducible Research Standard
proposed by Victoria Stodden.

- Code: BSD 3-Clause License
- Text and visualizations: CC BY 4.0
- Original derived data: CC0 1.0, where applicable
- Third-party data: Original source licensing conditions

See the our LICENSE file for more details.