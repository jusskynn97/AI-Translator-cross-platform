begin;
create table if not exists translator_private.notification_installations (
  installation_id uuid primary key,
  fcm_token text not null,
  refreshed_at timestamptz not null default now()
);
alter table translator_private.notification_installations enable row level security;
revoke all on translator_private.notification_installations from public, anon, authenticated, service_role;
commit;
