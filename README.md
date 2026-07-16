# Real Estate AI Operating System — WhatsApp Lead Bot

An n8n + Claude/Groq-powered WhatsApp lead qualification bot for a real estate agency, backed by a normalized Postgres (Supabase) schema instead of a flat state table.

## Status: Phase 1 complete (Persistent memory + reasoning core)

The bot now:
- Persists every extracted lead field (budget, location, timeline, loan status, etc.) to Postgres, so it's never forgotten — even if the conversation resumes days later, well beyond the 12-message chat memory window.
- Uses an expanded structured-extraction schema (intent, property type, bedrooms/bathrooms, currency, amenities, sentiment, confidence, and more).
- Regenerates a conversation summary every 12 messages to keep long chats coherent.
- Alerts a real agent WhatsApp number when a lead qualifies or asks for a human.
- Still runs on Groq (free tier) by design — the reasoning model is swap-ready for Claude/Anthropic once budget allows.

## Repo contents

- `whatsapp-lead-bot-ai-phase1.json` — the exported n8n workflow (importable via n8n's "Import from File").
- `001_phase1_persistent_memory_core.sql` — the Postgres migration that creates `customers`, `conversations`, `messages`, and `memory`, replacing the old flat `wa_leads` Data Table.

## Architecture (Phase 1)

```
Twilio WhatsApp webhook
  -> Normalize Incoming
  -> Get Or Create Conversation (Postgres, persistent lookup by phone)
  -> Build Agent Context (pivots stored memory into prompt fields)
  -> Property Chat Agent (Groq LLM + structured output parser)
  -> Process Agent Output (merges new + existing fields, decides status)
  -> Save Memory Fields / Update Conversation / Log Messages (Postgres)
  -> Send WhatsApp Reply
  -> Notify Agent? / Send Listings? (conditional branches)
  -> Should Summarize? -> periodic conversation summary (every 12 messages)
```

## Known limitations / next phases

This is Phase 1 of an 8-phase roadmap. Not yet built:
- Explicit conversation planner (Phase 2)
- Sub-workflow decomposition (Phase 3)
- Semantic property search with pgvector (Phase 4)
- Multi-factor lead scoring (Phase 5)
- CRM + appointment booking (Phase 6)
- Follow-up engine + analytics (Phase 7)
- Idempotency, error escalation, security hardening (Phase 8)

Currently on Groq's free tier — under rapid message bursts this can hit rate limits (8000 TPM), which is a real constraint worth planning around before Phase 8 hardening.

## Setup

1. Import `whatsapp-lead-bot-ai-phase1.json` into n8n.
2. Apply `001_phase1_persistent_memory_core.sql` to a Postgres/Supabase project.
3. Add credentials in n8n: Postgres (pointing at the migrated project), Twilio, Groq.
4. Set the Twilio WhatsApp webhook to the workflow's `/webhook/whatsapp-lead-bot` path.
5. Update the agent alert number in the "Send Agent Alert" node if needed.
