# Consistent set of make tasks.
.DEFAULT_GOAL:=help  # because it's is a safe task.

clean: # Remove the environment.
	rm -rf .venv
	rm -rf *.egg-info
	find . -name "*.pyc" -exec rm -f {} \;
	find . -type f -name "*.py[co]" -delete -or -type d -name "__pycache__" -delete
	rm -rf .collections

.PHONY: docs
docs: # Serve the documentation.
	.venv/bin/zensical serve --dev-addr localhost:8001

.PHONY: help
help: # Show help for each of the makefile recipes.
	@grep -E '^[a-zA-Z0-9 -]+:.*#'  Makefile | sort | while read -r l; do printf "\033[1;32m$$(echo $$l | cut -f 1 -d':')\033[00m:$$(echo $$l | cut -f 2- -d'#')\n"; done

lint:  # Lint the code with ruff.
	.venv/bin/ruff check ./src ./tests
	.venv/bin/yamllint --config-file .yamllint.yml ./ansible
	ANSIBLE_CONFIG="./ansible/ansible.cfg" .venv/bin/ansible-lint ./ansible

lock:  # Update the lock file from pyproject.toml.
	uv lock

pics: # Build the collection architecture diagram.
	dot -Tsvg docs/assets/images/data_architecture.dot -o docs/assets/images/data_architecture.svg

publish: # Build the documentation for publishing.
	.venv/bin/zensical build

report:  # Report the python version and pip list.
	.venv/bin/python --version
	uv pip list -v

test:  # Run tests.
	.venv/bin/pytest ./tests --verbose --color=yes --capture=no
	.venv/bin/pytest --cov=src

venv:  # Create the virtual environment.
	uv venv .venv --clear
	uv sync --frozen
	.venv/bin/ansible-galaxy collection install --collections-path ./.collections --requirements-file ./requirements.yml
	.venv/bin/ansible-galaxy role install --roles-path ./.roles --role-file ./requirements.yml

pdf: # Generate the pdfs from the latex.
	cd reports/FoodFile; pdflatex FoodFile.tex; makeindex FoodFile.tex; pdflatex FoodFile.tex; pdflatex FoodFile2up.tex
