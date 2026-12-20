#!/usr/bin/env python3
"""Resolve database / schema / project names from dbt_project.yml + profiles.yml
and export them to $GITHUB_ENV, so the workflows stay generic across repositories.

  resolve_dbt_env.py ci   -> SOURCE_DATABASE, SOURCE_SCHEMA, APP_NAME, CI_DATABASE, CI_SCHEMA, CI_PROJECT
                             (needs PR_NUMBER in the environment)
  resolve_dbt_env.py cd   -> DBT_DATABASE, DBT_SCHEMA, APP_NAME, CD_PROJECT
                             (needs DBT_TARGET in the environment)
"""
import os
import re
import sys
from pathlib import Path

import yaml

IDENT = re.compile(r"^[A-Za-z][A-Za-z0-9_]*$")


def ident(value, what):
    # these values end up inside SQL text, so only plain identifiers are allowed
    if not value or not IDENT.match(str(value)):
        sys.exit(f"Refusing unsafe or empty {what}: {value!r}")
    return str(value)


mode = sys.argv[1] if len(sys.argv) > 1 else ""
project = yaml.safe_load(Path("dbt_project.yml").read_text(encoding="utf-8"))
profiles = yaml.safe_load(Path("profiles.yml").read_text(encoding="utf-8"))
outputs = profiles[project["profile"]]["outputs"]

app_name = ident(project.get("vars", {}).get("app_name") or project["name"], "app name").upper()
values = {"APP_NAME": app_name}


def target(name):
    if name not in outputs:
        sys.exit(f"target '{name}' not found in profiles.yml")
    return outputs[name]


if mode == "ci":
    pr = os.environ.get("PR_NUMBER", "")
    if not pr.isdigit():
        sys.exit("PR_NUMBER must be numeric")
    src, ci = target("dev"), target("ci")
    values.update(
        SOURCE_DATABASE=ident(src["database"], "source database"),
        SOURCE_SCHEMA=ident(src["schema"], "source schema"),
        CI_DATABASE=ident(ci["database"], "ci database"),
        CI_SCHEMA=f"CI_PR{pr}",                      # one schema family per pull request
        CI_PROJECT=f"DBT_CI_{app_name}",
    )
elif mode == "cd":
    tgt = target(os.environ.get("DBT_TARGET", ""))
    values.update(
        DBT_DATABASE=ident(tgt["database"], "database"),
        DBT_SCHEMA=ident(tgt["schema"], "schema"),
        CD_PROJECT=ident(project["name"], "project name").upper(),
    )
else:
    sys.exit("usage: resolve_dbt_env.py ci|cd")

with open(os.environ["GITHUB_ENV"], "a", encoding="utf-8") as env_file:
    for key, val in values.items():
        env_file.write(f"{key}={val}\n")
        print(f"{key}={val}")
