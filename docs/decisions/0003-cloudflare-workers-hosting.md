# 0003. Hosted on Cloudflare Workers

Status: Accepted · 2026-12-18

## Context

The site needs free static hosting, deployed from `main`, that can also run
the small Worker the CMS needs to sign editors in.

## Decision

Cloudflare Workers static assets (`wrangler.jsonc`), in the Cloudflare
account "amks-vanner", deployed by GitHub Actions on every push to `main`.
The preview address is https://website.amks-vanner.workers.dev/ until the
site gets a domain.
