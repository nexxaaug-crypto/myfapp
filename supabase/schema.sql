-- MyShop Supabase schema
create extension if not exists "pgcrypto";

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text not null,
  price numeric(12,2) not null,
  image_url text not null,
  category text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  email text,
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  total_amount numeric(12,2) not null,
  status text not null default 'pending',
  delivery_address text not null,
  phone text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id),
  name text,
  image_url text,
  quantity int not null check (quantity > 0),
  unit_price numeric(12,2) not null
);

alter table public.products enable row level security;
alter table public.profiles enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

-- Products: public read
create policy "Products are viewable by everyone" on public.products
  for select using (true);

-- Profiles: users manage their own profile
create policy "Users can view own profile" on public.profiles
  for select using (auth.uid() = id);
create policy "Users can insert own profile" on public.profiles
  for insert with check (auth.uid() = id);
create policy "Users can update own profile" on public.profiles
  for update using (auth.uid() = id);

-- Orders: users manage their own orders
create policy "Users can view own orders" on public.orders
  for select using (auth.uid() = user_id);
create policy "Users can create own orders" on public.orders
  for insert with check (auth.uid() = user_id);

-- Order items: users can view/insert items for their own orders
create policy "Users can view own order items" on public.order_items
  for select using (exists (
    select 1 from public.orders o where o.id = order_id and o.user_id = auth.uid()
  ));
create policy "Users can insert own order items" on public.order_items
  for insert with check (exists (
    select 1 from public.orders o where o.id = order_id and o.user_id = auth.uid()
  ));

-- Auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, full_name, email)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name',''), new.email);
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Seed products (matches app demo catalog image URLs)
insert into public.products (name, description, price, image_url, category) values
('AirStride Sneakers','Lightweight everyday sneakers with breathable mesh and cushioned sole.',45000,'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600','Fashion'),
('Classic Timepiece','Minimal analog watch with leather strap and water resistance.',65000,'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600','Accessories'),
('Studio Headphones','Over-ear headphones with rich sound and all-day comfort.',78000,'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600','Electronics'),
('Retro Film Camera','Compact camera for capturing timeless moments in style.',120000,'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=600','Electronics'),
('Smartphone Pro','Sleek smartphone with a vibrant display and fast performance.',280000,'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=600','Electronics'),
('Sunset Shades','UV-protective sunglasses with a modern classic frame.',25000,'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=600','Accessories'),
('Urban Outfit Set','Effortless casual outfit curated for city life.',55000,'https://images.unsplash.com/photo-1529139574466-a303027c1d8b?w=600','Fashion'),
('Travel Backpack','Durable backpack with laptop sleeve and smart pockets.',52000,'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=600','Accessories'),
('Signature Handbag','Elegant handbag crafted for everyday sophistication.',72000,'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=600','Fashion'),
('Hydro Water Bottle','Insulated stainless bottle that keeps drinks cold or hot.',18000,'https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=600','Home & Living'),
('Glow Serum','Nourishing face serum for a natural radiant glow.',32000,'https://images.unsplash.com/photo-1571781926291-c477ebfd024b?w=600','Beauty'),
('Lounge Sofa','Cozy modern sofa that elevates any living room.',350000,'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=600','Home & Living'),
('Wooden Stool','Handcrafted wooden stool with a minimalist design.',40000,'https://images.unsplash.com/photo-1503602642458-232111445657?w=600','Home & Living'),
('Accent Armchair','Comfortable accent chair with soft fabric finish.',180000,'https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?w=600','Home & Living'),
('Ultrabook Laptop','Powerful slim laptop for work and creativity on the go.',950000,'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=600','Electronics'),
('Tablet Plus','Versatile tablet perfect for entertainment and productivity.',420000,'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=600','Electronics'),
('Portable Speaker','Compact Bluetooth speaker with punchy sound.',38000,'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=600','Electronics'),
('Essence Perfume','A refined fragrance with warm, lasting notes.',60000,'https://images.unsplash.com/photo-1541643600914-78b084683601?w=600','Beauty'),
('Sport Trainers','Comfortable trainers built for daily movement.',48000,'https://images.unsplash.com/photo-1552346154-21d32810aba3?w=600','Fashion'),
('Amber Desk Lamp','Warm ambient desk lamp for a cozy workspace.',35000,'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=600','Home & Living');

