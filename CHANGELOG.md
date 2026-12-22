# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

### Changes

### Deprecated

### Removed

### Fixed

### Security

## [2.5.0] - 2026-12-22

### Changes

- remove unneeded fetch-depth settings from github workflows
- update license year to 2027
- cache uv packages per python version and set up the python version under test
- cache packages of the rendered project in the template smoke test
- stop and probe compose test services faster
- run linting, testing, cve-scan and cookiecutter workflows only once per release
- avoid needless checkouts and full clones in reviewing workflow
- limit trivy results to the configured severities
- sign python artifacts before publishing and allow re-running a failed distribute job
- update uv and codeql-action in the template to match this repository

### Removed

- remove pre-commit cache from linting workflow, restoring it took longer than it saved
- remove dependency installation from cve-scan workflow, trivy reads the lock file
- remove manual trigger from reviewing workflow, it needs a pull request

### Fixed

- mex.bat no longer aborts after installing uv and reports pre-commit install failures
- check out the release tag in distribute job, so artifacts get the new version
- fail linting when uv.lock is outdated, instead of silently updating it before the check
- stop signing and attaching pypi attestation files to github releases
- tag container images with the released commit instead of its parent
- fail changelog check when git cannot compare with the base branch
- use python instead of missing curl for the compose healthcheck
- compile bytecode with the optimization level used at runtime
- run mypy pre-commit hook on pyproject.toml changes

## [2.4.0] - 2026-12-22

### Changes

- renovate groups mex-common and mex-model updates into a single PR

## [2.3.1] - 2026-12-21

### Fixed

- run get-announcement through uv

## [2.3.0] - 2026-12-21

### Added

- release workflow prepends a copy-pastable chat announcement to the github release notes
- additional angular specific ignore paths
- auto-check and auto-install of uv version

### Changes

- moved dependencies from requirements.txt to dev dependencies in pyproject.toml
  - except for uv
- updated docs to reflect new tool usage
- explicitly specify supported python environments

### Removed

- requirements.txt
- pip dependency

## [2.2.0] - 2026-12-08

### Added

- release workflow prepends a copy-pastable chat announcement to the github release notes
- additional angular specific ignore paths

### Changes

- update mex-release to 1.7.0 for the `get-announcement` command
- also show container logs when testing step is cancelled

## [2.1.0] - 2026-11-09

### Added

- support for python version 3.15

### Changes

- defer latest and version tagging after signing of image
- pin version of github runner images
- throttle renovate: weekly by default; tooling, renovate's own deps and docker
  digests every other week (1st and 3rd wednesday)

### Removed

- renovate-config-validator pre-commit-hook to avoid node dependency

### Fixed

- add missing blank line after the cookiecutter workflow's changelog entry when
  `### Changes` is empty
- mex package cooldown exception now also covers mex container updates

## [2.0.1] - 2026-09-09

### Security

- sign python release artifacts with the pinned `sigstore` CLI from requirements.txt
  instead of `sigstore/gh-action-sigstore-python`, which pulls in the third-party
  action `softprops/action-gh-release` transitively

## [2.0.0] - 2026-09-08

### Added

- sign python packages using sigstore (keyless)
- make the supported python version range configurable via the new cookiecutter
  variables `python_version_min` and `python_version_max`
- BREAKING: make container workflow optional via cookiecutter variable `containerize`
  to keep container workflow in your repo: set containerize=true manually in .cruft.json
- BREAKING: make publishing to PyPI optional via cookiecutter variable `publish_to_pypi`
  to keep publishing to pypi in your repo: set publish_to_pypi=true in .cruft.json
- run test dependency services from docker compose in the generated testing workflow,
  seeded with a placeholder service to replace

### Changes

- group meta-requirements and pre-commit hook updates into a single renovate PR
- restrict renovate to a monday and wednesday schedule, so grouped updates batch up
- set renovate timezone to Europe/Berlin
- keep python base image updates to digests only, minor upgrades are done by hand
- queue instead of cancel concurrent renovate and cookiecutter runs, so a push to main
  cannot interrupt a run that is midway through writing branches and PRs
- pin all cron schedules to the Europe/Berlin timezone, so they no longer drift by an
  hour across daylight saving transitions

### Fixed

- align the generated project's `requires-python` with its CI test matrix
- fix docker/build-push-action version comment
- exit on failed sphinx-apidoc build
- set eager exit shellflag in makefile
- stop claiming release cooldown on lock file maintenance, which renovate cannot enforce

### Security

- pin docker base images to sha digests

## [1.5.0] - 2026-08-06

### Added

- cache pre-commit hook environments in the linting workflow

### Removed

- drop the unused environment cache from the cve-scan workflow

### Fixed

- point the environment cache at `~/.cache/uv` instead of `~/.cache/pip`

## [1.4.0] - 2026-08-06

### Changes

- let renovatebot pin SHA digests in docker compose files

## [1.3.0] - 2026-07-01

### Added

- added angular specific config to ignore files
- sign docker images using cosign (keyless)

### Changes

- cookiecutter.yml workflow now tracks tagged releases instead of every main commit
- moved docker image from locked-requirements.txt to two stage builds
- run services as numeric users and skip user creation entirely
- enable support for immutable github releases
- use specific MEX_COOKIECUTTER_TOKEN for cookiecutter workflows
- update uv and ruff dependencies
- use docker-build-push instead of manual docker commands
- renovate: update pre-commit hooks
- renovate: create grouped PRs for non-major python and github action updates
- renovate: widen lock file maintenance window so delayed workflow runs are more likely
  within the window

### Removed

- remove uv-export from cve pipeline because trivy already supports uv.lock files

### Fixed

- fix cookiecutter pr exists check permissions
- ensure docker build and push uses checked out context
- stop opening new cruft PRs when there already is one
- restore commit signing for renovate workflow (platformCommit only works for apps)
- stop using deprecated toml license link
- fix open-code badge url
- use plain text signing key instead of base64 for renovate
- fix token used for cookie cutter push branch step
- fix faulty command for verification in readme
- fix github action env var reference in release.yml

## [1.2.0] - 2026-03-31

### Added

- added support for python version 3.14
- add runtime-evaluated-base-classes ruff config
- smoketest to ensure cookiecut repo runs tests
- added MEX_CONTENT_WRITE_TOKEN secret with contents:r/w permissions
- added MEX_COLLAB_WRITE_TOKEN secret with pull_requests:r/w and issues:r/w permissions
- added MEX_RENOVATE_TOKEN secret with contents+pull_requests:r/w permissions
- renovate creates immediate PRs for vulnerabilities

### Changes

- replace `@v<versionno>` with `@<sha> #<versionno>` in github actions
- update mex-release version
- ensure least privilege for access tokens across workflows
- only run opencode workflow when running in official rki organization
- rename open-code workflow to opencode, for consistency
- avoid hardcoding org or repo name in workflows to make forking easier
- rename SIGNING_KEY to MEX_SIGNING_KEY
- rename SIGNING_PUB to MEX_SIGNING_PUB and move from secrets to vars
- rename OPENCODE_TOKEN to MEX_OPENCODE_TOKEN
- combine add-assignee and check-changelog jobs into one workflow

### Removed

- remove .python-version from gitignore
- remove version from compose.yaml
- removed OPENCODE_USER secret, hardcoded instead
- removed MEX_BOT_EMAIL and MEX_BOT_USER vars, hardcoded instead
- removed GPG_SIGNING_KEY from renovate workflow in favor of platformCommit

### Fixed

- fix renovate PR body formatting
- fix makefile phony targets
- fix renovate creating immediate PRs for mex-* updates
- correctly trigger documentation workflow on pushed tag, not github release
- align changelog-checking workflow trigger with reviewing-assignee
- add persist-credentials: false to relevant checkouts

## [1.1.0] - 2026-01-22

### Added

- add python_version files to git
- added support for python version 3.11-3.13
- added docker-compose, dockerfile and pre-commit renovate managers
- set license year to 2026

### Changes

- use standalone mex-release scripts instead of pdm scripts for release and commit signing
- change python build system backend to hatchling
- switch package manager from pdm to uv
- update docker and git ignore files
- update uv pre-commit hook to just check

### Fixed

- pin pdm to version prior 2.26.2 because that broke our (old) mex-release
- make renovate minimumReleaseAge optional
- migrated pdm plugin scripts to mex cli

## [1.0.0] - 2025-11-19

### Added

- add colors to pytest output in github actions
- add more ruff linting rules
- start type-checking tests folder by default
- update security policy ahead of major releases
- changes in tests directory trigger mypy pre-commit hook
- add workflow to remind devs to update the changelog when making a PR

### Changes

- update gitignore and dockerignore files

### Removed

- start removing pdm-specifics
- remove renovatebot PR footer

### Fixed

- fixed release pipeline permissions
- fix showing first line of each cookiecutter reject file
- pin hishel to below version 1
- fix cookie link in sphinx docs footer

## [0.5.0] - 2025-04-29

### Added

- add pre-commit hooks and linting CI workflow

### Changes

- update gitignores with `locked-requirements.txt` and invenio-specifics
- update versions in requirements.txt, pyproject.toml and pre-commit

### Fixed

- fix project page link on documentation pages
- use proper git tag for building containers in CI

## [0.4.0] - 2025-02-18

### Added

- configure ruff formatting and pre-commit hook
- added RKI postal address to README files
- added reflex specific files to gitignores

### Changes

- use new --frozen-lockfile instead of deprecated --no-lock
- update project requirements, github actions and dependencies
- prevent duplicate github pipelines for test, cve and lint
- build and push containers without glueops
- loosen dependencies in pyproject.toml
- use all ruff linter rules (with some opt-outs)
- install mex-release from pypi rather than github
- constrain dev-dependencies only to major/minor versions, to limit renovate noise
- title-case readme headings for a more professional look
- use commit-signing flow from mex-release
- optimize pip and pdm environment variables
- bump year in license files to 2025
- use h3 in PR template, so we can more easily copy&paste from CHANGELOGs

### Removed

- remove black dependency and pre-commit hook
- remove wheel dependency from requirements.txt

### Fixed

- remove --no-editable flag to avoid installing local package into venv
- build correct package versions in release pipeline
- fix PIP_NO_INPUT=on in dockerfile
- fix project page URL

## [0.3.0] - 2024-06-14

### Added

- configure renovatebot for mex-template itself
- pdm release plugin as additional requirement for template packages
- github action for releasing a new version in template packages
- add `.web` folder to ignore files for reflex development
- add commit signing to release pipeline
- add more metadata labels to docker file
- add hint to PR template to explain testing for template changes
- configure sensible concurrency rules for all workflows
- add distribution upload step to release pipeline
- add release and cve pipelines to mex-template itself

### Changes

- harmonize git and docker ignore files
- update requirements, actions and sample dependencies
- set fixed versions in toml for renovatebot
- trigger documentation on release pipeline instead of pushed tag
- harmonize cron schedules

### Removed

- drop npm support from renovate pipeline
- remove non-functional branch restriction from release pipeline
- remove docker workflow and move into release pipeline
- remove stale dependabot cve-scan config

### Fixed

- fix `export-all` and `install-all` pdm scripts
- fix wording of release pipeline title
- fix tagging and pushing docker containers to ghcr.io

## [0.2.0] - 2024-04-30

### Added

- add review assignment to mex-template itself
- add code of conduct file to mex-template itself
- add badges for open-code and cookiecutter
- add renovate config and github action

### Changes

- improve prompt for project name
- switch from poetry to pdm
- switch order of black and ruff linter, as ruff often complains about issues,
  that are automatically fixed by black
- add tests and ruff cache to dockerignore
- use `WORKFLOW_TOKEN` in cookiecutter job for consistency
- switch json linting to 4-spaces and utf-8
- clean up and expand pdm scripts
- improve and simplify mex.bat and makefile
- update pdm, ruff and pre-commit
- switch version specifiers to exact matches for renovatebot

### Removed

- delete dependabot config

### Fixed

- fix finding of rejected cruft files
- fix dependabot pr review assignment
- add missing pytest-xdist dependency
- fix linting issue in `docs/conf.py`

### Security

- fix trivy cve scan to work with pdm

## [0.1.0] - 2024-03-11

### Added

- create CHANGELOG.md
- configure dependabot updates for github-actions
- add EOF, WS and BOM githooks
- add A, B, PERF and UP ruff linter rule sets
- add pytest-random as dev dependency
- activate random pytest order by default
- add bot user as assignee to dependabot prs
- add workflow to set pr author as assignee for user prs
- let cookiecutter workflow create PRs to run cruft update
- add code of conduct file

### Changes

- update workflow triggers and schedules
- rename cookiecutter workflow main job to `cruft`
- update poetry and pre-commit dependencies
- always tag dependabot prs as `dependabot`
- narrow pull-request workflow trigger to reduce duplicate runs
- update github actions dependencies
- update pre-commit/requirements.txt/poetry dependencies
- set github actions dependabot to weekly

### Fixed

- do not run cve on Dependabot push events
