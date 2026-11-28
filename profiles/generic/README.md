# Profile: generic

The only profile in v1. It works for any kind of software using the common contract:

- `CLAUDE.md` § Commands: install, test, lint, run, build (or `n/a`)
- CI runs test and lint on every PR
- The Definition of Done from the constitution
- `docs/` and ADRs in the template structure

A profile can add: a typical repo layout, `CLAUDE.md` additions, a CI starter, docs site sections
and extra skills. New profiles (web-app, api-service, cli-tool, library, mobile-app,
data-pipeline, ml-project) are written only after one real project of that type.
