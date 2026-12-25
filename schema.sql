create table households(id uuid primary key default gen_random_uuid(), name text not null,
  invite_code text unique not null default substr(replace(gen_random_uuid()::text,'-',''),1,10));
create table members(user_id uuid primary key references auth.users on delete cascade,
  household_id uuid not null references households on delete cascade);
create function my_household() returns uuid language sql stable security definer set search_path=public as
  $$ select household_id from members where user_id = auth.uid() $$;
create table categories(id uuid primary key default gen_random_uuid(),
  household_id uuid not null default my_household() references households on delete cascade,
  name text not null, type text not null check(type in('masuk','keluar')),
  budget bigint not null default 0 check(budget>=0), unique(id,household_id,type));
create table transactions(id uuid primary key default gen_random_uuid(),
  household_id uuid not null default my_household() references households on delete cascade,
  date date not null, type text not null, category_id uuid not null,
  amount bigint not null check(amount>0), note text not null default '',
  foreign key(category_id,household_id,type) references categories(id,household_id,type));

alter table households enable row level security;
alter table members enable row level security;
alter table categories enable row level security;
alter table transactions enable row level security;
create policy h on households for select using(id=my_household());
create policy m on members for select using(household_id=my_household());
create policy c on categories for all using(household_id=my_household()) with check(household_id=my_household());
create policy t on transactions for all using(household_id=my_household()) with check(household_id=my_household());
grant select on households, members to authenticated;
grant select,insert,update,delete on categories, transactions to authenticated;

create function create_household(p_name text) returns void language plpgsql security definer set search_path=public as $$
declare h uuid;
begin
  if auth.uid() is null then raise exception 'Harus login'; end if;
  insert into households(name) values(p_name) returning id into h;
  insert into members values(auth.uid(),h);
  insert into categories(household_id,name,type)
    select h,n,'keluar' from unnest(array['Makan','Listrik dan air','Internet','Transportasi','Sekolah','Cicilan','Kesehatan','Lainnya']) n;
  insert into categories(household_id,name,type)
    select h,n,'masuk' from unnest(array['Gaji','Usaha','Lainnya']) n;
end $$;
create function join_household(p_code text) returns void language plpgsql security definer set search_path=public as $$
declare h uuid;
begin
  if auth.uid() is null then raise exception 'Harus login'; end if;
  select id into h from households where invite_code=lower(trim(p_code));
  if h is null then raise exception 'Kode tidak ditemukan'; end if;
  insert into members values(auth.uid(),h);
end $$;
revoke execute on function create_household(text), join_household(text) from public, anon;
grant execute on function create_household(text), join_household(text) to authenticated;
