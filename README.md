# ASKCOS AIO Min Retro

This directory contains a first-pass "all-in-one" packaging skeleton for a
minimal retrosynthesis-focused ASKCOS deployment.

Current status:

- Configuration scaffold is in place.
- The Dockerfile is intentionally a packaging skeleton, not a completed,
  runnable release image yet.
- External service repositories should be vendored into
  `askcos-aio-min-retro/services/` before attempting a real build.
- A helper sync script is available at
  `askcos-aio-min-retro/scripts/sync-services.sh`.

Scope for this first pass:

- Single container orchestration with `supervisord`
- Frontend served by `nginx`
- Core API gateway from `askcos2_core`
- In-container `mongo`, `redis`, `rabbitmq`, and `celery`
- Minimal retrosynthesis service set:
  - `retro_template_relevance`
  - `tree_search_expand_one`
  - `fast_filter`
  - `atom_map_rxnmapper`
  - `scscore`

This is intentionally not a production deployment. It is a packaging scaffold
for further iteration on:

- model asset placement
- Mongo seed data
- process wiring
- smoke testing
# askcos-min-retro
