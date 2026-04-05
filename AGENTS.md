# Repository Guidelines

## Project Structure & Module Organization
Core application code lives in `src/`. The entry point is `src/nitter.nim`, route handlers are under `src/routes/`, HTML rendering lives in `src/views/`, and shared types/utilities are in top-level `src/*.nim` modules. Styles are authored in `src/sass/` and generated into static assets. Runtime-facing assets and bundled files live in `public/`. Helper generators such as CSS and Markdown renderers live in `tools/`. Browser-based integration tests live in `tests/`.

## Build, Test, and Development Commands
Use Nimble for app tasks:

- `nimble build -Y` builds the `nitter` binary.
- `nimble scss` regenerates CSS from `src/sass/`.
- `nimble md` renders Markdown content used by the app.
- `cp nitter.example.conf nitter.conf` creates a local config file.
- `./nitter` starts the server locally after config, Redis/Valkey, and `sessions.jsonl` are in place.
- `docker build -t nitter:latest .` builds the AMD64 image.
- `docker-compose up -d` starts Nitter with Redis in containers.

For tests, work from `tests/`:

- `poetry sync` installs Selenium test dependencies.
- `poetry run pytest -n3 --reruns=5 --rs .` runs the integration suite used in CI.

## Coding Style & Naming Conventions
Match the existing file style instead of reformatting broadly. Nim code uses 2-space indentation, grouped imports, small route/view modules, and `camelCase` proc and field names such as `createTimelineRouter` and `maxRetries`. Python tests use 4-space indentation, `snake_case` test names, and selector helpers in `tests/base.py`. Keep module names lowercase and place new routes under `src/routes/` and matching render code under `src/views/`.

## Testing Guidelines
This repository relies on SeleniumBase integration tests rather than fine-grained unit coverage. Add or update tests whenever route behavior, rendering, pagination, or media views change. Prefer `test_*.py` files and `test_*` methods mirroring the affected page or feature, for example `tests/test_timeline.py`. Run the app locally with debug enabled before executing the test suite.

## Commit & Pull Request Guidelines
Recent commits use short, imperative subjects such as `Add support for broadcasts` and `Fix null legacy tweet crash`. Keep commits focused and descriptive. PRs should explain the user-visible change, note config or deployment impact, link related issues, and include screenshots for UI changes. Ensure `nimble build -Y`, asset generation when relevant, and the Selenium test suite pass before opening or merging.
