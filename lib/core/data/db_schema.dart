/// SQL schema constants for easy reuse (Postgres / Supabase)
/// Use these strings if you need to create tables programmatically or
/// keep them as a canonical reference for migrations.

const String createCollectionsTable = '''
create table if not exists public.collections (
  id uuid not null default gen_random_uuid (),
  name text not null,
  constraint collections_pkey primary key (id),
  constraint collections_name_key unique (name)
) TABLESPACE pg_default;
''';

const String createProductsTable = '''
create table if not exists public.products (
  id uuid not null default gen_random_uuid (),
  name text not null,
  price numeric(10, 2) not null,
  date_added timestamp with time zone null default (now() AT TIME ZONE 'utc'::text),
  collection_id uuid null,
  image_url text null,
  constraint products_pkey primary key (id),
  constraint products_collection_id_fkey foreign key (collection_id) references collections (id) on delete set null
) TABLESPACE pg_default;
''';

/// Orders schema: connects users to their orders and products with quantities
/// - orders: id, user_id, order_time, total_price, delivery_address, payment_method
/// - order_items: order_id, product_id, quantity, unit_price
/// Assumes auth.users table exists (Supabase). Uses uuid for IDs.
const String createOrdersTables = '''
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid (),
  user_id uuid not null,
  order_time timestamp with time zone not null default now(),
  total_price numeric(12,2) not null,
  delivery_name text,
  delivery_phone text,
  delivery_address text,
  delivery_city text,
  delivery_zip_code text,
  payment_method text default 'COD',
  order_status text default 'pending',
  constraint orders_user_id_fkey foreign key (user_id) references auth.users (id) on delete cascade
) TABLESPACE pg_default;

create table if not exists public.order_items (
  order_id uuid not null,
  product_id uuid not null,
  quantity integer not null check (quantity > 0),
  unit_price numeric(10,2) not null,
  constraint order_items_order_id_fkey foreign key (order_id) references public.orders (id) on delete cascade,
  constraint order_items_product_id_fkey foreign key (product_id) references public.products (id) on delete restrict,
  constraint order_items_pkey primary key (order_id, product_id)
) TABLESPACE pg_default;
''';
