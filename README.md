# BHP dbt project template

A starting point for a new dbt project at BHP: the standard folder layout, default settings, and the checks that every project runs before code is merged. Fork it or register it as a GitLab project template, then rename it for your project.

It targets Snowflake, GitLab and the dbt platform.

## What is in it

| Path | What it is |
|---|---|
| `dbt_project.yml` | Default materialisation, access and group for each layer. The shared query comment block is here, commented out until the shared package is installed |
| `models/staging/` | One folder per source system. Models start with `stg_` and are views |
| `models/intermediate/` | Models start with `int_` |
| `models/marts/` | Models start with `fct_`, `dim_` or `sv_`. Every mart is public, has a contract, and is a semantic model with its metrics defined beside it |
| `models/utilities/` | The time spine the Semantic Layer needs |
| `models/_groups.yml` | The owning team. Every model belongs to a group |
| `seeds/` | Two small example files, so the template builds without any raw data |
| `dbt-bouncer.yml` | The standards checks. Each one starts as a warning |
| `.pre-commit-config.yaml` | Checks that run on a developer's machine before each commit |
| `.gitlab-ci.yml` | The same checks on every merge request |
| `.sqlfluff`, `.yamllint` | Lint rules for SQL and YAML |
| `.gitlab/merge_request_templates/Default.md` | The merge request checklist |
| `CODEOWNERS` | Who must approve changes to the shared files |
| `ci/profiles.yml` | A placeholder profile so the pipeline can parse the project. The dbt platform does not read it |

## The standards it checks

| Standard | Checked by |
|---|---|
| Model names follow the layer | dbt-bouncer `check_model_names` |
| Every model has a description | dbt-bouncer `check_model_description_populated` |
| Every listed column has a description | dbt-bouncer `check_model_column_description_populated` |
| Every model sits in a group with an owner | dbt-bouncer `check_model_has_group` |
| Every model has a primary-key test | dbt-bouncer `check_model_has_unique_test` |
| Public models have an enforced contract | dbt-bouncer `check_model_contract_enforced_for_public_model` |
| No `source()` on a table another dbt project builds | dbt-bouncer `check_lineage_permitted_upstream_sources`, by schema name |
| SQL and YAML are formatted one way | SQLFluff and yamllint |

Every dbt-bouncer check is set to `severity: warn`. To make a check block a merge, change it to `severity: error` in `dbt-bouncer.yml`.

The source rule goes by schema name. It warns when a model reads a source in a schema that starts with `CONFORMED_` or `QA_`, because dbt projects build those layers. It does not know who builds each table, so it can flag a legitimate source and it will miss a table in a schema with another prefix. It only looks at sources that a model uses.

One standard is not checked yet:

- **Snowflake tags in `meta`.** There is a commented-out check in `dbt-bouncer.yml`. Fill in the tag keys BHP requires, then uncomment it.

## Access, contracts and metrics

- **Access.** Marts are `public`, set once in `dbt_project.yml`, so other projects can read them with a cross-project `ref()`. Staging, intermediate and utility models keep dbt's default, `protected`: any model in this project can read them, and no other project can.
- **Contracts.** Because every mart is public, every mart needs an enforced contract, with a data type on each column.
- **Semantic models and metrics.** Each mart's YAML turns it into a semantic model: `semantic_model`, an `agg_time_dimension`, entities and dimensions on the columns, and a `metrics` list. This is the latest Semantic Layer YAML spec, which needs dbt v2 or dbt 1.12 and later. The example metrics are `equipment_count`, `equipment_event_count`, `event_minutes`, `operating_minutes`, `delay_minutes` and the ratio `operating_time_share`.

## Start a new project from it

1. Create the repository from this template.
2. In `dbt_project.yml`, change `name` and the two `bhp_project_template:` keys to your project name, and set `project-id` under `dbt-cloud` to your dbt platform project. The `profile` name must match the one in `ci/profiles.yml`; both are `snowflake`.
3. In `models/_groups.yml`, replace `example_team` with your owning team, and update `+group` in `dbt_project.yml`.
4. In `CODEOWNERS`, replace the placeholders.
5. In `packages.yml`, point the shared package at its GitLab location and uncomment it. Then uncomment the `query-comment` block in `dbt_project.yml` and set `owner`.
6. Replace the seeds and example models with your own. Staging models should read raw tables through `source()`; there is an example in `models/staging/example_source/_example_source__sources.yml`.

## Run the checks on your machine

Developers who work in the dbt platform IDE cannot run pre-commit there. For them, the GitLab pipeline runs the same checks on the merge request.

```
python -m venv .venv
source .venv/bin/activate
pip install pre-commit "dbt-core~=1.12.0" "dbt-snowflake~=1.12.0"
pre-commit install
```

dbt-bouncer reads `target/manifest.json`, so parse the project before you commit:

```
export DBT_PROFILES_DIR=ci
dbt parse
pre-commit run --all-files
```

## The four gates

| Gate | Runs | What it checks |
|---|---|---|
| Pre-commit | On the developer's machine | Lint and dbt-bouncer |
| GitLab pipeline | On every merge request | Lint and dbt-bouncer |
| dbt platform CI job | On every merge request | Builds and tests changed models and everything downstream |
| dbt platform production job | On a schedule | `dbt build`, so tests run with every build |

The dbt platform jobs are created with the project by the Terraform module, not by this repository. The CI job starts with:

```
dbt ls --select state:modified
dbt build --select state:modified+
```

## dbt v2 (Fusion)

On dbt v2, `dbt lint` replaces SQLFluff and dbt Checks can replace dbt-bouncer. This template uses SQLFluff and dbt-bouncer so that it works for projects on either engine today.

## What has been tested

On 8 December 2026, with dbt-core 1.12.8, dbt-snowflake 1.12.6, dbt-bouncer 4.8.0, SQLFluff 4.6.0 and yamllint 1.38.0:

- `dbt parse` succeeds, and registers two semantic models and six metrics.
- dbt-bouncer passes all checks, and flags a badly named model with no description or test.
- The source rule flags sources in `QA_` and `conformed_` schemas, in either letter case, and passes a source in a raw schema.
- `pre-commit run --all-files` passes.

An earlier version, before the semantic models, metrics, time spine and the contract on `fct_equipment_event` were added, also built in Snowflake on dbt 2.0.9 (Fusion).

Not tested: building the current version in Snowflake, querying the metrics through the Semantic Layer, and running `.gitlab-ci.yml` in GitLab.
