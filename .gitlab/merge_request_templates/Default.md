## What this changes

<!-- One or two sentences. -->

## Why

<!-- Link the ticket or describe the need. -->

## Checklist

- [ ] New and changed models have a description and a primary-key test
- [ ] Model names follow the layer: `stg_`, `int_`, `fct_`, `dim_`, `sv_`
- [ ] Models that other projects read are `access: public` and have a contract
- [ ] No `source()` on a table that another dbt project builds
- [ ] The dbt platform CI job passed
- [ ] A breaking change to a public model has been raised with its consumers
