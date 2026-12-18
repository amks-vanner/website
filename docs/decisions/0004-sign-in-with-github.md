# 0004. Editors sign in with GitHub

Status: Accepted · 2026-12-18

## Context

Sveltia needs a GitHub token that may write to the repository. Editors can
paste a personal access token, which takes minutes per editor and expires, or
use OAuth, which needs a secret that can't live in a static page.

## Decision

"Sign in with GitHub" through `sveltia-cms-auth`, a small Cloudflare Worker
(`workers/cms-auth/`), with a GitHub App in the amks-vanner organisation.
Editors are members of an "editors" team with Write access. Personal tokens
remain the fallback for developers.
