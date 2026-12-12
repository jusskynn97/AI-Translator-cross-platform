begin;

create table if not exists translator_private.history_owners (
  recovery_hash text primary key
);

create table if not exists translator_private.translation_history (
  recovery_hash text not null references translator_private.history_owners(recovery_hash),
  item_id text not null,
  item jsonb,
  created_at timestamptz not null default now(),
  primary key (recovery_hash, item_id)
);

create index if not exists translation_history_recent
  on translator_private.translation_history (recovery_hash, created_at desc)
  where item is not null;

create table if not exists translator_private.history_operations (
  recovery_hash text not null references translator_private.history_owners(recovery_hash),
  operation_id uuid not null,
  primary key (recovery_hash, operation_id)
);

alter table translator_private.history_owners enable row level security;
alter table translator_private.translation_history enable row level security;
alter table translator_private.history_operations enable row level security;
revoke all on translator_private.history_owners, translator_private.translation_history,
  translator_private.history_operations from public, anon, authenticated, service_role;

commit;
