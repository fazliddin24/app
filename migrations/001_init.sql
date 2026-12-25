create table users (
  id uuid primary key,
  full_name text not null,
  username text not null unique,
  email text not null unique,
  password_hash text not null,
  avatar_media_id uuid,
  theme text not null default 'dark',
  created_at timestamptz not null default now()
);

create table sessions (
  id uuid primary key,
  user_id uuid not null references users(id) on delete cascade,
  token_hash text not null unique,
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);

create table couples (
  id uuid primary key,
  invite_code text not null unique,
  name_a text not null,
  name_b text not null,
  start_date date not null,
  photo_media_id uuid,
  created_by uuid not null references users(id),
  created_at timestamptz not null default now()
);

create table couple_members (
  couple_id uuid not null references couples(id) on delete cascade,
  user_id uuid not null unique references users(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (couple_id, user_id)
);

create table media (
  id uuid primary key,
  owner_id uuid not null references users(id),
  couple_id uuid references couples(id) on delete cascade,
  mime text not null,
  kind text not null,
  bytes bytea not null,
  created_at timestamptz not null default now()
);

create table memories (
  id uuid primary key,
  couple_id uuid not null references couples(id) on delete cascade,
  author_id uuid not null references users(id),
  title text not null,
  media_id uuid not null references media(id),
  created_at timestamptz not null default now()
);

create table comments (
  id uuid primary key,
  memory_id uuid not null references memories(id) on delete cascade,
  author_id uuid not null references users(id),
  body text not null,
  created_at timestamptz not null default now()
);

create table rooms (
  id uuid primary key,
  couple_id uuid not null references couples(id) on delete cascade,
  code text not null unique,
  created_by uuid not null references users(id),
  video_url text,
  video_media_id uuid,
  playing boolean not null default false,
  playback_seconds double precision not null default 0,
  playback_updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table room_members (
  room_id uuid not null references rooms(id) on delete cascade,
  user_id uuid not null references users(id) on delete cascade,
  last_seen timestamptz not null default now(),
  primary key (room_id, user_id)
);

create table room_messages (
  id uuid primary key,
  room_id uuid not null references rooms(id) on delete cascade,
  author_id uuid not null references users(id),
  body text not null,
  created_at timestamptz not null default now()
);

create index sessions_user_id_idx on sessions (user_id);
create index memories_couple_id_idx on memories (couple_id, created_at desc);
create index comments_memory_id_idx on comments (memory_id, created_at);
create index room_messages_room_id_idx on room_messages (room_id, created_at);
