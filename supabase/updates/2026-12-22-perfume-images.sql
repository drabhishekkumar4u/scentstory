-- Gives each of the 25 seed perfumes its own photo (free Unsplash images).
-- Run once in the Supabase SQL editor on a database that already has schema.sql.
-- It changes only the image column of public.products, for rows p1 to p25.
-- Perfumes an admin added later (other ids) are not touched.
begin;
update public.products set image='https://images.unsplash.com/photo-1743309043742-9b4976a16478?auto=format&fit=crop&w=900&q=85' where id='p1';
update public.products set image='https://images.unsplash.com/photo-1615108395437-df128ad79e80?auto=format&fit=crop&w=900&q=85' where id='p2';
update public.products set image='https://images.unsplash.com/photo-1638295916768-459f6cf440bc?auto=format&fit=crop&w=900&q=85' where id='p3';
update public.products set image='https://images.unsplash.com/photo-1733660227168-444e3c751a1e?auto=format&fit=crop&w=900&q=85' where id='p4';
update public.products set image='https://images.unsplash.com/photo-1613521076081-2820f9746a2d?auto=format&fit=crop&w=900&q=85' where id='p5';
update public.products set image='https://images.unsplash.com/photo-1608721279136-cd41b752fa41?auto=format&fit=crop&w=900&q=85' where id='p6';
update public.products set image='https://images.unsplash.com/photo-1622618991746-fe6004db3a47?auto=format&fit=crop&w=900&q=85' where id='p7';
update public.products set image='https://images.unsplash.com/photo-1716857591457-7d7fa45199c6?auto=format&fit=crop&w=900&q=85' where id='p8';
update public.products set image='https://images.unsplash.com/photo-1784924247174-e8e52265a013?auto=format&fit=crop&w=900&q=85' where id='p9';
update public.products set image='https://images.unsplash.com/photo-1590736704728-f4730bb30770?auto=format&fit=crop&w=900&q=85' where id='p10';
update public.products set image='https://images.unsplash.com/photo-1594125311687-3b1b3eafa9f4?auto=format&fit=crop&w=900&q=85' where id='p11';
update public.products set image='https://images.unsplash.com/photo-1733660227163-01bc46e0d7d7?auto=format&fit=crop&w=900&q=85' where id='p12';
update public.products set image='https://images.unsplash.com/photo-1647507653704-bde7f2d6dbf0?auto=format&fit=crop&w=900&q=85' where id='p13';
update public.products set image='https://images.unsplash.com/photo-1571206508927-2ef3026ada5d?auto=format&fit=crop&w=900&q=85' where id='p14';
update public.products set image='https://images.unsplash.com/photo-1572566202186-611ceb4042f0?auto=format&fit=crop&w=900&q=85' where id='p15';
update public.products set image='https://images.unsplash.com/photo-1705899844877-81bb0a0665c1?auto=format&fit=crop&w=900&q=85' where id='p16';
update public.products set image='https://images.unsplash.com/photo-1784183972601-17a1b00ea05e?auto=format&fit=crop&w=900&q=85' where id='p17';
update public.products set image='https://images.unsplash.com/photo-1588405748880-12d1d2a59f75?auto=format&fit=crop&w=900&q=85' where id='p18';
update public.products set image='https://images.unsplash.com/photo-1718466044521-d38654f3ba0a?auto=format&fit=crop&w=900&q=85' where id='p19';
update public.products set image='https://images.unsplash.com/photo-1760920250029-36af9369a0bb?auto=format&fit=crop&w=900&q=85' where id='p20';
update public.products set image='https://images.unsplash.com/photo-1720423514789-15a33e59fc81?auto=format&fit=crop&w=900&q=85' where id='p21';
update public.products set image='https://images.unsplash.com/photo-1515377905703-c4788e51af15?auto=format&fit=crop&w=900&q=85' where id='p22';
update public.products set image='https://images.unsplash.com/photo-1720423738890-37689a6f6b95?auto=format&fit=crop&w=900&q=85' where id='p23';
update public.products set image='https://images.unsplash.com/photo-1602928298849-325cec8771c0?auto=format&fit=crop&w=900&q=85' where id='p24';
update public.products set image='https://images.unsplash.com/photo-1709662217788-6a8a1b31562a?auto=format&fit=crop&w=900&q=85' where id='p25';
commit;
-- Check: this should return 25 rows, each with a different image.
select id,name,image from public.products where id in('p1','p2','p3','p4','p5','p6','p7','p8','p9','p10','p11','p12','p13','p14','p15','p16','p17','p18','p19','p20','p21','p22','p23','p24','p25') order by length(id),id;
