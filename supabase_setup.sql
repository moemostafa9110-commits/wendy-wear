create table if not exists public.products (
 id uuid primary key, name text not null, description text default '', sizes text default '', colors text default '',
 image_url text not null, image_path text, is_published boolean not null default true,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
alter table public.products enable row level security;
drop policy if exists "Public can view published products" on public.products;
create policy "Public can view published products" on public.products for select to anon, authenticated using (is_published = true);
drop policy if exists "Owner can manage products" on public.products;
create policy "Owner can manage products" on public.products for all to authenticated
using ((auth.jwt()->>'email')='moemostafa9110@gmail.com')
with check ((auth.jwt()->>'email')='moemostafa9110@gmail.com');
insert into storage.buckets(id,name,public) values('product-images','product-images',true)
on conflict(id) do update set public=true;
drop policy if exists "Public can view product images" on storage.objects;
create policy "Public can view product images" on storage.objects for select to anon,authenticated using(bucket_id='product-images');
drop policy if exists "Owner can upload product images" on storage.objects;
create policy "Owner can upload product images" on storage.objects for insert to authenticated
with check(bucket_id='product-images' and (auth.jwt()->>'email')='moemostafa9110@gmail.com');
drop policy if exists "Owner can update product images" on storage.objects;
create policy "Owner can update product images" on storage.objects for update to authenticated
using(bucket_id='product-images' and (auth.jwt()->>'email')='moemostafa9110@gmail.com')
with check(bucket_id='product-images' and (auth.jwt()->>'email')='moemostafa9110@gmail.com');
drop policy if exists "Owner can delete product images" on storage.objects;
create policy "Owner can delete product images" on storage.objects for delete to authenticated
using(bucket_id='product-images' and (auth.jwt()->>'email')='moemostafa9110@gmail.com');
