-- Run once in the Supabase SQL editor on a database that already has schema.sql.
-- It replaces the place_order function only. No table, product, order or account is changed.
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
