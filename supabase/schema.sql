create extension if not exists pgcrypto;
create table if not exists public.profiles(user_id uuid primary key references auth.users(id) on delete cascade,display_name text,role text not null default 'shopper' check(role in('shopper','admin')),created_at timestamptz not null default now());
create or replace function public.make_profile() returns trigger language plpgsql security definer set search_path=public as $$ begin insert into public.profiles(user_id,display_name) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''));return new;end $$;
drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile after insert on auth.users for each row execute procedure public.make_profile();
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public as $$ select exists(select 1 from public.profiles where user_id=auth.uid() and role='admin') $$;
create table if not exists public.products(id text primary key,name text not null,brand text not null,family text not null check(family in('Floral','Woody','Fresh','Spicy')),gender text not null check(gender in('Women','Men','Unisex')),top_note text not null,heart_note text not null,base_note text not null,notes text[] not null default '{}',sizes jsonb not null default '[]',sample_price integer not null default 99,sample_stock integer not null default 25,image text not null default '',featured boolean not null default false,created_at timestamptz not null default now());
alter table public.products add column if not exists sample_price integer not null default 99;
alter table public.products add column if not exists sample_stock integer not null default 25;
create table if not exists public.orders(id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,total integer not null check(total>=0),status text not null default 'Confirmed',gift_wrap boolean not null default false,gift_message varchar(150),samples text[] not null default '{}',address text not null default '',city text not null default '',pincode varchar(6) not null default '',payment_method text not null default 'demo-card' check(payment_method in('demo-card','cash-on-delivery')),created_at timestamptz not null default now());
alter table public.orders add column if not exists address text not null default '';
alter table public.orders add column if not exists city text not null default '';
alter table public.orders add column if not exists pincode varchar(6) not null default '';
alter table public.orders add column if not exists payment_method text not null default 'demo-card';
alter table public.orders drop constraint if exists orders_payment_method_check;
alter table public.orders add constraint orders_payment_method_check check(payment_method in('demo-card','cash-on-delivery'));
create table if not exists public.order_items(id uuid primary key default gen_random_uuid(),order_id uuid not null references public.orders(id) on delete cascade,product_id text references public.products(id) on delete set null,name_snapshot text not null,size_ml integer not null,quantity integer not null check(quantity>0),unit_price integer not null check(unit_price>=0));
create table if not exists public.cart_items(user_id uuid not null references auth.users(id) on delete cascade,product_id text not null references public.products(id) on delete cascade,size_ml integer not null check(size_ml in(2,30,50,100)),quantity integer not null check(quantity between 1 and 20),updated_at timestamptz not null default now(),primary key(user_id,product_id,size_ml));
create table if not exists public.reviews(id uuid primary key default gen_random_uuid(),product_id text not null references public.products(id) on delete cascade,user_id uuid not null references auth.users(id) on delete cascade,rating integer not null check(rating between 1 and 5),body varchar(500) not null,created_at timestamptz not null default now(),unique(product_id,user_id));
alter table public.profiles enable row level security; alter table public.products enable row level security; alter table public.orders enable row level security; alter table public.order_items enable row level security; alter table public.cart_items enable row level security; alter table public.reviews enable row level security;
drop policy if exists "Read own profile" on public.profiles; create policy "Read own profile" on public.profiles for select to authenticated using(user_id=auth.uid());
drop policy if exists "Public reads products" on public.products; create policy "Public reads products" on public.products for select to anon,authenticated using(true);
drop policy if exists "Admins manage products" on public.products; create policy "Admins manage products" on public.products for all to authenticated using(public.is_admin()) with check(public.is_admin());
drop policy if exists "Users read own orders" on public.orders; create policy "Users read own orders" on public.orders for select to authenticated using(user_id=auth.uid() or public.is_admin());
drop policy if exists "Users read own order items" on public.order_items; create policy "Users read own order items" on public.order_items for select to authenticated using(exists(select 1 from public.orders o where o.id=order_id and (o.user_id=auth.uid() or public.is_admin())));
drop policy if exists "Users manage own cart" on public.cart_items; create policy "Users manage own cart" on public.cart_items for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists "Public reads reviews" on public.reviews; create policy "Public reads reviews" on public.reviews for select to anon,authenticated using(true);
drop policy if exists "Users add own review" on public.reviews; create policy "Users add own review" on public.reviews for insert to authenticated with check(user_id=auth.uid());
drop function if exists public.place_order(jsonb,text[],boolean,text,text,text,text);
drop function if exists public.place_order(jsonb,text[],boolean,text);
create or replace function public.place_order(p_items jsonb,p_samples text[] default '{}',p_gift_wrap boolean default false,p_gift_message text default null,p_address text default '',p_city text default '',p_pincode text default '',p_payment_method text default 'demo-card')
returns uuid language plpgsql security definer set search_path=public as $$
declare v_order uuid;v_item jsonb;v_product public.products%rowtype;v_size jsonb;v_ml integer;v_qty integer;v_index integer;v_sample text;v_total integer:=case when coalesce(array_length(p_samples,1),0)>0 then 299 else 0 end;
begin
 if auth.uid() is null then raise exception 'Sign in is required to place an order.';end if;
 if jsonb_typeof(p_items)<>'array' then raise exception 'Invalid cart.';end if;
 if coalesce(length(p_gift_message),0)>150 then raise exception 'Gift message must be at most 150 characters.';end if;
 if length(trim(p_address))=0 or length(trim(p_city))=0 or p_pincode !~ '^[0-9]{6}$' then raise exception 'Enter a street address, city and six digit PIN code.';end if;
 if p_payment_method not in('demo-card','cash-on-delivery') then raise exception 'Select one of the demo payment methods.';end if;
 if coalesce(cardinality(p_samples),0)>0 and (cardinality(p_samples)<>3 or (select count(distinct s) from unnest(p_samples) s)<>3) then raise exception 'Choose three different samples for the discovery set.';end if;
 for v_item in select value from jsonb_array_elements(p_items) loop
  v_ml:=(v_item->>'ml')::integer;
  if (v_item->>'quantity')::integer<1 or (v_item->>'quantity')::integer>20 then raise exception 'Invalid quantity.';end if;
  select sum((x.value->>'quantity')::integer) into v_qty from jsonb_array_elements(p_items) x where x.value->>'product_id'=v_item->>'product_id' and (x.value->>'ml')::integer=v_ml;
  if v_qty>20 then raise exception 'Maximum quantity is 20 per size.';end if;
  select * into v_product from public.products where id=v_item->>'product_id' for update;
  if not found then raise exception 'A perfume is no longer available.';end if;
  if v_ml=2 then
   if v_product.sample_stock<v_qty then raise exception 'Insufficient 2 ml sample stock for %.',v_product.name;end if;
   v_total:=v_total+v_product.sample_price*v_qty;
   continue;
  end if;
  v_index:=0;v_size:=null;
  for v_size in select value from jsonb_array_elements(v_product.sizes) loop if (v_size->>'ml')::integer=v_ml then exit;end if;v_index:=v_index+1;end loop;
  if v_size is null or (v_size->>'ml')::integer<>v_ml then raise exception 'That size is no longer available.';end if;
  if (v_size->>'stock')::integer<v_qty then raise exception 'Insufficient stock for % (% ml).',v_product.name,v_ml;end if;
  v_total:=v_total+(v_size->>'price')::integer*v_qty;
 end loop;
 for v_sample in select s from unnest(p_samples) s order by s loop
  select * into v_product from public.products where id=v_sample for update;
  if not found then raise exception 'A perfume in your discovery set is no longer available.';end if;
  select coalesce(sum((x.value->>'quantity')::integer),0)+1 into v_qty from jsonb_array_elements(p_items) x where x.value->>'product_id'=v_sample and (x.value->>'ml')::integer=2;
  if v_product.sample_stock<v_qty then raise exception 'Insufficient 2 ml sample stock for %.',v_product.name;end if;
 end loop;
 if p_gift_wrap then v_total:=v_total+49;end if;
 insert into public.orders(user_id,total,gift_wrap,gift_message,samples,address,city,pincode,payment_method) values(auth.uid(),v_total,p_gift_wrap,left(p_gift_message,150),coalesce(p_samples,'{}'),trim(p_address),trim(p_city),p_pincode,p_payment_method) returning id into v_order;
 for v_item in select value from jsonb_array_elements(p_items) loop
  v_ml:=(v_item->>'ml')::integer;v_qty:=(v_item->>'quantity')::integer;
  select * into v_product from public.products where id=v_item->>'product_id' for update;
  if v_ml=2 then
   insert into public.order_items(order_id,product_id,name_snapshot,size_ml,quantity,unit_price) values(v_order,v_product.id,v_product.name,2,v_qty,v_product.sample_price);
   update public.products set sample_stock=sample_stock-v_qty where id=v_product.id;
   continue;
  end if;
  v_index:=0;for v_size in select value from jsonb_array_elements(v_product.sizes) loop if (v_size->>'ml')::integer=v_ml then exit;end if;v_index:=v_index+1;end loop;
  insert into public.order_items(order_id,product_id,name_snapshot,size_ml,quantity,unit_price) values(v_order,v_product.id,v_product.name,v_ml,v_qty,(v_size->>'price')::integer);
  update public.products set sizes=jsonb_set(sizes,array[v_index::text,'stock'],to_jsonb((v_size->>'stock')::integer-v_qty)) where id=v_product.id;
 end loop;
 update public.products set sample_stock=sample_stock-1 where id=any(p_samples);
 delete from public.cart_items where user_id=auth.uid();
 return v_order;
end $$;
revoke all on function public.place_order(jsonb,text[],boolean,text,text,text,text,text) from public;
grant execute on function public.place_order(jsonb,text[],boolean,text,text,text,text,text) to authenticated;
grant select on public.products,public.reviews to anon,authenticated;
grant select on public.profiles,public.orders,public.order_items to authenticated;
grant select,insert,update,delete on public.cart_items to authenticated;
grant insert on public.reviews to authenticated;
grant insert,update,delete on public.products to authenticated;
grant usage,select on all sequences in schema public to anon,authenticated;
insert into public.products(id,name,brand,family,gender,top_note,heart_note,base_note,notes,sizes,image,featured)
select id,name,brand,family,gender,top_note,heart_note,base_note,array[top_note,heart_note,base_note],jsonb_build_array(jsonb_build_object('ml',30,'price',p30,'stock',18),jsonb_build_object('ml',50,'price',p50,'stock',22),jsonb_build_object('ml',100,'price',p100,'stock',15)),'https://images.unsplash.com/'||image_id||'?auto=format&fit=crop&w=900&q=85',id in('p1','p2','p3','p4')
from(values
('p1','Velvet Dusk','Maison Étoile','Woody','Unisex','sandalwood','amber','cedar',499,899,1399,'photo-1743309043742-9b4976a16478'),('p2','Petal Theory','Aurelia','Floral','Women','rose','jasmine','white musk',449,849,1299,'photo-1615108395437-df128ad79e80'),('p3','Citrus No. 8','Atelier Sol','Fresh','Unisex','bergamot','neroli','vetiver',399,749,1199,'photo-1638295916768-459f6cf440bc'),('p4','Ember & Oud','Saffron House','Woody','Men','oud','smoked wood','saffron',599,1099,1699,'photo-1733660227168-444e3c751a1e'),('p5','Sunday Bloom','Aurelia','Floral','Women','peony','pear','soft musk',429,799,1249,'photo-1613521076081-2820f9746a2d'),
('p6','Coastal Air','Blue Hour','Fresh','Men','sea salt','lemon','driftwood',379,729,1099,'photo-1608721279136-cd41b752fa41'),('p7','Spice Letters','Saffron House','Spicy','Unisex','cardamom','pink pepper','vanilla',499,949,1499,'photo-1622618991746-fe6004db3a47'),('p8','Fig Season','Maison Étoile','Fresh','Women','fig','green tea','cedar',459,879,1349,'photo-1716857591457-7d7fa45199c6'),('p9','Midnight Cedar','North & Pine','Woody','Men','cedar','patchouli','amber',549,999,1549,'photo-1784924247174-e8e52265a013'),('p10','Rosewater Muse','Aurelia','Floral','Women','damask rose','lychee','musk',479,899,1399,'photo-1590736704728-f4730bb30770'),
('p11','Green Reverie','Moss & Stone','Fresh','Unisex','basil','crushed leaves','citrus',399,769,1199,'photo-1594125311687-3b1b3eafa9f4'),('p12','Golden Hour','Solstice','Floral','Women','orange blossom','honey','vanilla',499,949,1449,'photo-1733660227163-01bc46e0d7d7'),('p13','Black Pepper No. 4','North & Pine','Spicy','Men','black pepper','leather','tonka',529,999,1549,'photo-1647507653704-bde7f2d6dbf0'),('p14','Cloud Nine','Blue Hour','Fresh','Unisex','white tea','lily','clean musk',429,819,1299,'photo-1571206508927-2ef3026ada5d'),('p15','Velvet Orchid','Maison Étoile','Floral','Women','orchid','cocoa','sandalwood',579,1099,1699,'photo-1572566202186-611ceb4042f0'),
('p16','Desert Rain','Saffron House','Woody','Unisex','dry amber','oud','rain accord',599,1149,1749,'photo-1705899844877-81bb0a0665c1'),('p17','Lemon Library','Atelier Sol','Fresh','Women','lemon zest','basil','cedar',379,749,1149,'photo-1784183972601-17a1b00ea05e'),('p18','After Hours','Noir Atelier','Spicy','Men','rum','tobacco','vanilla',549,1049,1599,'photo-1588405748880-12d1d2a59f75'),('p19','Wild Petals','Moss & Stone','Floral','Unisex','jasmine','green mandarin','moss',449,869,1349,'photo-1718466044521-d38654f3ba0a'),('p20','Soft Focus','Noir Atelier','Woody','Women','iris','cashmere wood','musk',529,999,1549,'photo-1760920250029-36af9369a0bb'),
('p21','Monsoon Skin','Blue Hour','Fresh','Unisex','rainwater','vetiver','lime',399,769,1199,'photo-1720423514789-15a33e59fc81'),('p22','Amber Archive','Solstice','Woody','Men','amber','incense','cedar',579,1099,1699,'photo-1515377905703-c4788e51af15'),('p23','Pink Pepper Club','Atelier Sol','Spicy','Women','pink pepper','raspberry','rose',469,899,1399,'photo-1720423738890-37689a6f6b95'),('p24','Quiet Garden','Moss & Stone','Floral','Unisex','fig leaf','jasmine','moss',429,829,1299,'photo-1602928298849-325cec8771c0'),('p25','Saffron Smoke','Saffron House','Spicy','Men','saffron','smoke','leather',599,1149,1749,'photo-1709662217788-6a8a1b31562a')
) as s(id,name,brand,family,gender,top_note,heart_note,base_note,p30,p50,p100,image_id) on conflict(id) do nothing;
-- After sign-up, promote only a trusted account: update public.profiles set role='admin' where user_id=(select id from auth.users where email='admin@example.com');

