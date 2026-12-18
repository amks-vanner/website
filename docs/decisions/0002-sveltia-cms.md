# 0002. Editors use Sveltia CMS

Status: Accepted · 2026-12-18

## Context

People without a developer background must be able to change the text
without editing files in GitHub.

## Decision

Sveltia CMS at `/admin`, configured in `assets/admin/config.yml`. It commits
to `main` in this repository, which triggers a deploy, so the repository
stays the only place content lives.
