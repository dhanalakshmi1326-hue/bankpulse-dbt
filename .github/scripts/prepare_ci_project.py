#!/usr/bin/env python3
"""Edit the COPY of the project in clean_dbt/ (never the repo files):
   - ci target  -> CI database + this pull request's schema
   - project var source_database -> the DEV database (where the real silver data lives)
"""
import os
from pathlib import Path

import yaml

ci_database = os.environ["CI_DATABASE"]
ci_schema = os.environ["CI_SCHEMA"]
source_database = os.environ["SOURCE_DATABASE"]

profiles_path = Path("clean_dbt/profiles.yml")
profiles = yaml.safe_load(profiles_path.read_text(encoding="utf-8"))
profile_name = next(iter(profiles))
ci_target = profiles[profile_name]["outputs"]["ci"]
ci_target["database"] = ci_database
ci_target["schema"] = ci_schema
profiles_path.write_text(yaml.safe_dump(profiles, sort_keys=False), encoding="utf-8")

project_path = Path("clean_dbt/dbt_project.yml")
project = yaml.safe_load(project_path.read_text(encoding="utf-8"))
project.setdefault("vars", {})["source_database"] = source_database
project_path.write_text(yaml.safe_dump(project, sort_keys=False), encoding="utf-8")

print(f"ci target -> {ci_database}.{ci_schema}; source_database -> {source_database}")
