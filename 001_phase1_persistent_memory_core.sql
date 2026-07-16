-- Phase 1: persistent memory core schema
-- Replaces the flat wa_leads n8n Data Table with normalized tables:
-- customers, conversations, messages, memory.

create extension if not exists pgcrypto;

create table customers (
  id uuid primary key default gen_random_uuid(),
  phone text unique not null,
  name text,
  language text,
  personality_notes text,
  communication_style text,
  created_at timestamptz not null default now()
);

create table conversations (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references customers(id) on delete cascade,
  status text not null default 'in_progress',
  current_intent text,
  last_intent text,
  summary text,
  summary_updated_at timestamptz,
  lead_score integer,
  lead_temperature text,
  priority text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index idx_conversations_customer_id on conversations(customer_id);

create table messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references conversations(id) on delete cascade,
  direction text not null check (direction in ('inbound','outbound')),
  body text not null,
  twilio_sid text unique,
  created_at timestamptz not null default now()
);
create index idx_messages_conversation_id on messages(conversation_id, created_at);

create table memory (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references conversations(id) on delete cascade,
  key text not null,
  value jsonb,
  updated_at timestamptz not null default now(),
  unique (conversation_id, key)
);
create index idx_memory_conversation_id on memory(conversation_id);

alter table customers enable row level security;
alter table conversations enable row level security;
alter table messages enable row level security;
alter table memory enable row level security;

create policy "service role full access customers" on customers for all to service_role using (true) with check (true);
create policy "service role full access conversations" on conversations for all to service_role using (true) with check (true);
create policy "service role full access messages" on messages for all to service_role using (true) with check (true);
create policy "service role full access memory" on memory for all to service_role using (true) with check (true);
