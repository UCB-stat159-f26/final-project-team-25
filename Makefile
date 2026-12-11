.PHONY: env all alexa ash monste aarya

.DEFAULT_GOAL := all

ENV_NAME = stat159-team25

env:
	conda env update -n $(ENV_NAME) -f environment.yml --prune

# Run all analyses
all: alexa ash monste aarya

# Weekend and nighttime analysis
alexa:
	cd weekend_nighttime_analysis/notebooks && conda run -n $(ENV_NAME) python -m nbconvert --to notebook --execute --inplace weekend_nighttime_analysis.ipynb

# Calls and use of force analysis
ash:
	cd calls_and_use_of_force && conda run -n $(ENV_NAME) python code/download_data.py
	cd calls_and_use_of_force/code && conda run -n $(ENV_NAME) python -m nbconvert --to notebook --execute --inplace ash_q1.ipynb
	cd calls_and_use_of_force/code && conda run -n $(ENV_NAME) python -m nbconvert --to notebook --execute --inplace ash_q2b.ipynb

# Calls versus recorded crimes analysis
monste:
	conda run -n $(ENV_NAME) make -C calls_vs_recorded_crimes all

# Rain and police stops analysis
aarya:
	conda run -n $(ENV_NAME) make -C rain_stops all
