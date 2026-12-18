-- مدرسه والدین تربیتو: ساختار دیتابیس. یک‌بار در Supabase > SQL Editor اجرا شود.
create table settings(key text primary key, label text, value text);
create table admins(id uuid primary key references auth.users on delete cascade);
create table categories(id bigint generated always as identity primary key, kind text not null check (kind in ('path','group','stage','prevent')), parent_id bigint references categories on delete cascade, title text not null, subtitle text, question text, color text default 'g', sort int default 0, published boolean default true);
create table topics(id bigint generated always as identity primary key, category_id bigint references categories on delete cascade, title text not null, sort int default 0, published boolean default true);
create table contents(id bigint generated always as identity primary key, topic_id bigint references topics on delete cascade, type text default 'article', title text, description text, url text, image text, sort int default 0, published boolean default true);
create table blocks(id bigint generated always as identity primary key, type text not null check (type in ('hero','paths','stages','prevent','text')), title text, subtitle text, body text, image text, btn_text text, btn_url text, sort int default 0, published boolean default true);
create function is_admin() returns boolean language sql security definer stable set search_path=public as $$ select exists(select 1 from admins where id=auth.uid()) $$;
alter table settings enable row level security; alter table admins enable row level security; alter table categories enable row level security; alter table topics enable row level security; alter table contents enable row level security; alter table blocks enable row level security;
create policy "read" on settings for select using (true);
create policy "write" on settings for all using (is_admin()) with check (is_admin());
create policy "self" on admins for select using (id=auth.uid());
do $$ declare t text; begin foreach t in array array['categories','topics','contents','blocks'] loop
 execute format('create policy "read" on %I for select using (published or is_admin())',t);
 execute format('create policy "write" on %I for all using (is_admin()) with check (is_admin())',t);
end loop; end $$;
insert into storage.buckets(id,name,public) values('media','media',true) on conflict do nothing;
create policy "media read" on storage.objects for select using (bucket_id='media');
create policy "media write" on storage.objects for insert with check (bucket_id='media' and is_admin());
create policy "media edit" on storage.objects for update using (bucket_id='media' and is_admin());
create policy "media delete" on storage.objects for delete using (bucket_id='media' and is_admin());
insert into settings(key,label,value) values
('site_name','نام سایت','تربیتو'),
('login_text','متن دکمهٔ ورود','ورود / ثبت‌نام'),
('login_url','لینک دکمهٔ ورود','https://eitaa.com/Tarbito1'),
('channel_url','لینک کانال','https://eitaa.com/joinchat/868679850Cad48dbfd1f'),
('footer_text','متن پایین سایت','مدرسه والدین تربیتو'),
('empty_text','متن موضوع بدون محتوا','به‌زودی محتوای این موضوع اضافه می‌شود.'),
('search_empty','متن جست‌وجوی بی‌نتیجه','موضوعی پیدا نشد'),
('nav1_text','منو 1: متن','دوره‌ها'),
('nav1_url','منو 1: لینک','#'),
('nav2_text','منو 2: متن','وبینارها'),
('nav2_url','منو 2: لینک','#'),
('nav3_text','منو 3: متن','فروشگاه'),
('nav3_url','منو 3: لینک','#'),
('nav4_text','منو 4: متن','مشاوره'),
('nav4_url','منو 4: لینک','#'),
('nav5_text','منو 5: متن','مدرس تربیت فرزند'),
('nav5_url','منو 5: لینک','#');
insert into blocks(type,title,subtitle,btn_text,sort) values
('hero','چه کمکی از دست ما برمی‌آید؟','بدون اصطلاح‌های پیچیده؛ فقط بگویید چه می‌خواهید.','چه دغدغه‌ای درباره فرزندت داری؟ اینجا جست‌وجو کن…',1),
('paths',null,null,null,2),
('stages','یا بر اساس سن و مرحلهٔ رشد فرزندتان',null,null,3),
('prevent','می‌خواهم قبل از بروز مشکل آماده باشم','پیشگیری و آمادگی برای چالش‌های آینده',null,4);
do $$ declare p bigint; g bigint; begin
insert into categories(kind,title,subtitle,question,color,sort) values('path','یک مشکل تربیتی دارم','لجبازی، پرخاشگری، دروغ‌گویی، گوشی و…','با یک مشکل تربیتی مواجه شدم؛ چه کار کنم؟','r',1) returning id into p;
insert into categories(kind,parent_id,title,sort) values('group',p,'مشکلات رفتاری',1) returning id into g;
insert into topics(category_id,title,sort) values (g,'لجبازی و نافرمانی',1),(g,'پرخاشگری و خشونت',2),(g,'بددهنی',3),(g,'دروغ‌گویی',4),(g,'دزدی',5),(g,'بهانه‌گیری و غر زدن',6);
insert into categories(kind,parent_id,title,sort) values('group',p,'مشکلات هیجانی',2) returning id into g;
insert into topics(category_id,title,sort) values (g,'اضطراب و ترس',1),(g,'کم‌رویی',2),(g,'وابستگی بیش از حد',3),(g,'ناتوانی در کنترل خشم',4),(g,'حسادت',5),(g,'ترس از شکست',6);
insert into categories(kind,parent_id,title,sort) values('group',p,'مشکلات تحصیلی',3) returning id into g;
insert into topics(category_id,title,sort) values (g,'افت تحصیلی',1),(g,'بی‌علاقگی به درس',2),(g,'اهمال‌کاری',3),(g,'نداشتن تمرکز',4),(g,'اضطراب امتحان',5);
insert into categories(kind,parent_id,title,sort) values('group',p,'مشکلات ارتباطی و اجتماعی',4) returning id into g;
insert into topics(category_id,title,sort) values (g,'ناتوانی در دوست‌یابی',1),(g,'دعوا با همسالان',2),(g,'زورگویی',3),(g,'تعارض با خواهر و برادر',4);
insert into categories(kind,parent_id,title,sort) values('group',p,'فضای مجازی و فناوری',5) returning id into g;
insert into topics(category_id,title,sort) values (g,'وابستگی به موبایل',1),(g,'اعتیاد به بازی دیجیتال',2),(g,'محتوای نامناسب',3),(g,'مدیریت زمان صفحه‌نمایش',4);
insert into categories(kind,parent_id,title,sort) values('group',p,'چالش‌های خاص',6) returning id into g;
insert into topics(category_id,title,sort) values (g,'نپذیرفتن محدودیت‌ها',1),(g,'بدخوابی',2),(g,'بدغذایی',3),(g,'رفتارهای پرخطر نوجوانی',4),(g,'بلوغ و تغییرات رفتاری',5);
insert into categories(kind,title,subtitle,question,color,sort) values('path','می‌خواهم والد توانمندتری باشم','گفت‌وگو، صمیمیت، کنترل خشم و…','می‌خواهم والد آگاه‌تر و توانمندتری باشم.','g',2) returning id into p;
insert into categories(kind,parent_id,title,sort) values('group',p,'مهارت‌های ارتباطی با فرزند',1) returning id into g;
insert into topics(category_id,title,sort) values (g,'گفت‌وگوی مؤثر',1),(g,'گوش دادن فعال',2),(g,'همدلی با فرزند',3),(g,'نه گفتن به فرزند',4),(g,'گفت‌وگو درباره موضوعات حساس',5);
insert into categories(kind,parent_id,title,sort) values('group',p,'مدیریت هیجانات والد',2) returning id into g;
insert into topics(category_id,title,sort) values (g,'کنترل خشم',1),(g,'افزایش صبر',2),(g,'مدیریت استرس والدگری',3),(g,'مدیریت احساس گناه',4),(g,'فرسودگی والدگری',5);
insert into categories(kind,parent_id,title,sort) values('group',p,'مهارت‌های تربیتی',3) returning id into g;
insert into topics(category_id,title,sort) values (g,'تشویق مؤثر',1),(g,'پیامدهای منطقی',2),(g,'تعیین حد و مرز',3),(g,'قانون‌گذاری در خانواده',4),(g,'سبک‌های فرزندپروری',5);
insert into categories(kind,parent_id,title,sort) values('group',p,'رشد فردی والدین',4) returning id into g;
insert into topics(category_id,title,sort) values (g,'خودشناسی در والدگری',1),(g,'الگوهای تربیتی دوران کودکی',2),(g,'اصلاح باورهای اشتباه',3),(g,'مدیریت کمال‌گرایی',4);
insert into categories(kind,parent_id,title,sort) values('group',p,'روابط خانوادگی',5) returning id into g;
insert into topics(category_id,title,sort) values (g,'هماهنگی والدین در تربیت',1),(g,'حل اختلاف تربیتی',2),(g,'نقش پدر',3),(g,'نقش مادر',4),(g,'فضای عاطفی سالم',5);
insert into categories(kind,title,subtitle,question,color,sort) values('path','می‌خواهم فرزندم رشد کند','اعتمادبه‌نفس، استقلال، مسئولیت و…','می‌خواهم به رشد و پیشرفت فرزندم کمک کنم.','i',3) returning id into p;
insert into categories(kind,parent_id,title,sort) values('group',p,'رشد شخصیتی',1) returning id into g;
insert into topics(category_id,title,sort) values (g,'اعتمادبه‌نفس',1),(g,'عزت‌نفس',2),(g,'استقلال',3),(g,'مسئولیت‌پذیری',4),(g,'پشتکار',5),(g,'هدف‌گذاری',6);
insert into categories(kind,parent_id,title,sort) values('group',p,'رشد هیجانی',2) returning id into g;
insert into topics(category_id,title,sort) values (g,'هوش هیجانی',1),(g,'شناخت احساسات',2),(g,'تاب‌آوری',3),(g,'تحمل ناکامی',4),(g,'همدلی',5);
insert into categories(kind,parent_id,title,sort) values('group',p,'رشد اجتماعی',3) returning id into g;
insert into topics(category_id,title,sort) values (g,'مهارت دوست‌یابی',1),(g,'جرئت‌مندی',2),(g,'حل تعارض',3),(g,'کار گروهی',4),(g,'نه گفتن',5);
insert into categories(kind,parent_id,title,sort) values('group',p,'رشد شناختی',4) returning id into g;
insert into topics(category_id,title,sort) values (g,'تفکر انتقادی',1),(g,'خلاقیت',2),(g,'حل مسئله',3),(g,'تمرکز و توجه',4),(g,'مهارت یادگیری',5);
insert into categories(kind,parent_id,title,sort) values('group',p,'رشد اخلاقی و ارزشی',5) returning id into g;
insert into topics(category_id,title,sort) values (g,'صداقت',1),(g,'احترام',2),(g,'انصاف',3),(g,'نوع‌دوستی',4),(g,'مسئولیت اجتماعی',5);
insert into categories(kind,parent_id,title,sort) values('group',p,'آمادگی برای زندگی',6) returning id into g;
insert into topics(category_id,title,sort) values (g,'سواد مالی',1),(g,'مدیریت زمان',2),(g,'خودمراقبتی',3),(g,'سواد رسانه‌ای',4),(g,'سواد دیجیتال',5);
insert into categories(kind,title,subtitle,question,color,sort) values('stage','نوزادی','تولد تا ۱ سال','راهنمای نوزادی','g',1) returning id into p;
insert into topics(category_id,title,sort) values (p,'دلبستگی ایمن',1),(p,'خواب و تغذیه',2),(p,'رشد حسی و حرکتی',3),(p,'تعامل عاطفی',4);
insert into categories(kind,title,subtitle,question,color,sort) values('stage','نوپایی','۱ تا ۳ سال','راهنمای نوپایی','r',2) returning id into p;
insert into topics(category_id,title,sort) values (p,'استقلال اولیه',1),(p,'مدیریت لجبازی',2),(p,'کنترل هیجانات',3),(p,'رشد زبان',4),(p,'آشنایی با محدودیت‌ها',5);
insert into categories(kind,title,subtitle,question,color,sort) values('stage','پیش‌دبستانی','۳ تا ۶ سال','راهنمای پیش‌دبستانی','o',3) returning id into p;
insert into topics(category_id,title,sort) values (p,'آمادگی ورود به مدرسه',1),(p,'رشد اجتماعی',2),(p,'مدیریت ترس‌ها',3),(p,'بازی و یادگیری',4);
insert into categories(kind,title,subtitle,question,color,sort) values('stage','دبستان','۶ تا ۱۲ سال','راهنمای دبستان','i',4) returning id into p;
insert into topics(category_id,title,sort) values (p,'انگیزه تحصیلی',1),(p,'مدیریت تکالیف',2),(p,'دوست‌یابی',3),(p,'تقویت عزت‌نفس',4),(p,'سواد رسانه‌ای',5);
insert into categories(kind,title,subtitle,question,color,sort) values('stage','نوجوانی','۱۲ تا ۱۸ سال','راهنمای نوجوانی','pu',5) returning id into p;
insert into topics(category_id,title,sort) values (p,'بلوغ جسمی و روانی',1),(p,'هویت‌یابی',2),(p,'ارتباط مؤثر با نوجوان',3),(p,'رفتارهای پرخطر',4),(p,'انتخاب رشته',5),(p,'تربیت جنسی',6);
insert into categories(kind,title,subtitle,question,color,sort) values('stage','جوانی','۱۸ سال به بالا','راهنمای جوانی','bl',6) returning id into p;
insert into topics(category_id,title,sort) values (p,'استقلال مالی',1),(p,'انتخاب مسیر شغلی',2),(p,'روابط عاطفی سالم',3),(p,'ارتباط با فرزند بزرگسال',4);
insert into categories(kind,title,subtitle,question,color,sort) values('prevent','پیشگیری و آمادگی','پیشگیری و آمادگی برای چالش‌های آینده','می‌خواهم قبل از بروز مشکلات، آمادگی داشته باشم','bl',1) returning id into p;
insert into topics(category_id,title,sort) values (p,'پیشگیری از اعتیاد',1),(p,'پیشگیری از رفتارهای پرخطر',2),(p,'تربیت جنسی متناسب با سن',3),(p,'محافظت از کودک در فضای مجازی',4),(p,'پیشگیری از آزار و سوءاستفاده',5),(p,'مرزهای شخصی و حریم خصوصی',6),(p,'آمادگی برای دوران بلوغ',7),(p,'آمادگی برای ورود به مدرسه',8),(p,'آمادگی برای استقلال فرزند',9),(p,'تاب‌آوری در بحران‌های خانوادگی',10);
end $$;
