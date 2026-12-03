# Bimbo Adekanmbi public information data layer

Supabase-first backend foundation for the companion GitHub Pages interface. This repository contains database migrations and data-governance rules. It does not deploy a Render service or expose private credentials.

## Setup
1. Create a Supabase project.
2. Apply `supabase/migrations/001_public_information.sql` in the Supabase SQL Editor.
3. Copy the project URL and anon/publishable key into `config.js` in the companion `bimboadekanmbi.github.io` repository.
4. Keep the service-role key server-side only. Never commit it to GitHub or put it in frontend configuration.

## Data model
- `public_updates`: short, source-linked public information records, published only after review.
- `monitoring_terms`: public discovery vocabulary.
- `public_topic_counts`: aggregate counts by topic, with no person-level records.

Ingestion and editorial writes must use a trusted server-side process with the Supabase service role. The browser is read-only.

## Privacy and civic-monitoring limits
- Collect only material available from public sources and permitted APIs.
- Retain source URL, source name and publication date.
- Do not store private messages, sensitive personal data, voter files, inferred political preferences or individual-level scores.
- Do not build voter profiles, personal targeting, persuasion segments or lists of individuals.
- Aggregate counts describe only the collected sample; they are not representative polling and must not be described as support or voting intention.
- Respect platform terms, rate limits, robots rules and applicable law.

## Validation
The GitHub Actions workflow checks SQL guardrails and repository hygiene. Apply migrations to a disposable Supabase project for full database validation before production use.
