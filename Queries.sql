
-- 1) Bu mesleði yapan kadýn kullanýcýlar 
select userid, username, firstname, lastname, country, gender
from USERS
where occupation = 'Sales Representative' AND gender = 'f';


--User id si 10 olan kullanýcýnýn bilgileri
select * from USERS where userid = 10;


-- 2) 2020 den sonra yayýnlanmýþ aksiyon yapýmlarý
select contentname, director
    From  CONTENT 
    where genrename = 'action' and  releaseyear > 2020

-- 3) 2021 den sonra yayýnlanmýþ komedi filmleri
select contentname director
From  CONTENT 
where genrename = 'comedy' and  releaseyear > 2022 and contenttype = 'movie'


-- 4) Hangi ülkede kaç tane kullanýcý var 
select country, COUNT(*) AS usercount
from USERS
GROUP BY country
having COUNT(*) > 0 --0 dan fazla kayýt varsa grubu say
ORDER BY usercount DESC;


-- Hangi ülkede kaç içerik yayýnlanmýþ (yapýmýn yayýna çýkarýldýðý ülke)
select productioncountry , COUNT(*) AS contentcount
from CONTENT 
GROUP BY productioncountry
having COUNT(*) > 0 
ORDER BY contentcount DESC;


--Hangi ülkede izlenebilir kaç içerik var
select country, COUNT(*) AS contentcount
from CONTENT_AVAILABILITY_COUNTRY
GROUP BY country
having COUNT(*) > 0
ORDER BY contentcount desc;

--userid si 2 olan kullanýcýnýn abonelik bilgileri
select *
from SUBSCRIPTION
where userid = 2;

--Aboneliði olan kullanýcýlar 
SELECT * FROM USERS
WHERE userid IN (SELECT userid FROM SUBSCRIPTION);


--Plan isimlerine göre aktif abonelik sayýsý
select planname, COUNT(*) AS subscriptioncount
from SUBSCRIPTION
where isactive = 1
GROUP BY planname
having COUNT(*) > 0
ORDER BY subscriptioncount desc;

--Plan isimlerine göre aktif olmayan aboneliklerin sayýsý
select planname, COUNT(*) AS subscriptioncount
from SUBSCRIPTION
where isactive = 0
GROUP BY planname
having COUNT(*) > 0
ORDER BY subscriptioncount desc;


--Aboneliði olmayan kullanýcýlar
SELECT * FROM USERS
WHERE userid NOT IN (SELECT userid FROM SUBSCRIPTION);

--Profili olmayan abonelikler
SELECT * FROM SUBSCRIPTION
WHERE userid NOT IN (SELECT userid FROM PROFILES);

--Aktif aboneliði olan kullanýcýlarýn profilleri
select
    u.userid, u.username, u.email,
    s.planname, s.price, s.paymentmethod, s.startdatetime,s.enddatetime
from USERS u
join SUBSCRIPTION s
    on s.userid = u.userid
where s.isactive = 1
order by s.startdatetime desc;

--Aktif aboneliði olmayan profiller 
select 
u.userid , u.username ,
s.planname, s.price , s.paymentmethod , s.startdatetime,s.enddatetime
from USERS u
JOIN SUBSCRIPTION s 
on s.userid = u.userid 
where s.isactive = 0 
order by s.startdatetime desc;

select * from SUBSCRIPTION 
where userid=1

--Çocuk profilleri
select u.userid,u.username,
p.nickname,p.chosenlanguage,p.createdat
from USERS u 
join PROFILES p
on p.userid = u.userid 
where p.isadult = 0

--Kullanýcýlarýn profillerini listeleme
select
    u.userid,
    u.username,
    p.nickname,
    p.isadult,
    p.createdat
from USERS u
join PROFILES p on p.userid = u.userid;

 --Ýçeriklerin oyuncularý
  select 
    c.contentname,
    c.releaseyear,
    a.actorname,
    a.actorsurname,
    ca.rolename
from CONTENT_ACTOR ca
JOIN CONTENT c on c.contentid = ca.contentid
join ACTOR a on a.actorid = ca.actorid;

--oyuncunun oynadýðý içerikler
  select
    a.actorname,
    a.actorsurname,
    c.contentname,
    c.releaseyear,
    c.genrename,
    c.contenttype,
    ca.rolename
from ACTOR a
join CONTENT_ACTOR ca on ca.actorid = a.actorid
join CONTENT c on c.contentid = ca.contentid

where a.actorname = 'Tom' and a.actorsurname = 'Hanks'
order by c.releaseyear DESC, c.contentname;
 

 --Ýçerikte oynayan oyuncular
 select 
 c.contentname,
 c.releaseyear,
 c.genrename,
 a.actorname,
 a.actorsurname,
 ca.rolename
 from CONTENT c 
 join CONTENT_ACTOR ca on ca.contentid= c.contentid
 join ACTOR a on a.actorid=ca.actorid
 where c.contentname = 'Burning City' 
 order by c.releaseyear DESC;


--komedi türünde en çok oynayan oyuncular
select top 10
    a.actorid,
    a.actorname,
    a.actorsurname,
    count(distinct c.contentid) as content_count
from CONTENT c
join CONTENT_ACTOR ca on ca.contentid = c.contentid
JOIN ACTOR a on a.actorid = ca.actorid
where c.genrename = 'comedy'
group by a.actorid, a.actorname, a.actorsurname
order by content_count DESC, a.actorsurname, a.actorname;



--Kredi kartýyla ödeme yapan kullanýcýlar
  SELECT
    u.userid,
    u.username,
    s.planname,
    s.price,
    s.startdatetime
FROM SUBSCRIPTION s
JOIN USERS u
    ON s.userid = u.userid
WHERE s.paymentmethod = 'credit card'
ORDER BY s.startdatetime DESC;


--Ödediði ücret 229.99 olan kullanýcýlar
select 
u.userid,
u.username,
s.planname,
s.startdatetime
FROM SUBSCRIPTION s
JOIN USERS u
    on s.userid = u.userid
    where s.price ='229.99'
    order by s.startdatetime DESC;

--Ýçeriklerin dizi veya film olma durumuna göre süreleri
select c.contentid , c.contentname ,contenttype ,
m.duration, --filmse süresi gerektiði için 
COUNT (distinct s.seasonnumber) AS totalseason,--diziyse seson ve sayýsý
count (distinct e.episodenumber) as totalepisode
from CONTENT c 
LEFT JOIN MOVIES m on m.contentid = c.contentid
LEFT JOIN SEASONS s on s.contentid = c. contentid
left join EPISODES e on e.contentid = c.contentid
GROUP BY 
    c.contentid,
    c.contentname,
    c.contenttype,
    m.duration;

--Yetiþkin içerikler
select contentname ,minage
From  CONTENT 
where  minage >= 16

--Her aktörün kaç farklý içerikte yer aldýðý çoktan aza
select a.actorname,a.actorsurname,
    COUNT(DISTINCT ca.contentid) AS content_count
from CONTENT_ACTOR ca
join ACTOR a ON a.actorid = ca.actorid
group by
    a.actorname,
    a.actorsurname
ORDER BY content_count DESC,
    a.actorsurname,
    a.actorname;

--4 numaralý userýn en çok izlediði 5 içerik
  select top 5
  u.username,c.contentid,c.contentname  
  from WATCH_HISTORY wh 
  join USERS u on u.userid = wh.userid
  join CONTENT c on c.contentid= wh.contentid
  where wh.userid=4
  ORDER BY wh.lastwatched DESC;

  --8 numaralý userýn profillerinin en çok oy verdiði 3 tür
  select top 3 
  p.nickname,c.genrename,r.ratingvalue
  from RATING r
  join PROFILES p  on r.userid = p.userid and r.nickname = p.nickname
  join CONTENT c on r.contentid = c.contentid
  where r.userid = 8 
  ORDER BY r.ratingvalue DESC;


--Profillerin en çok izlediði türü listeler
with genre_counts as (
select p.userid,p.nickname,c.genrename,
count(*) as watchedcount
from PROFILES p
join WATCH_HISTORY wh
on wh.userid = p.userid and wh.nickname = p.nickname
join CONTENT c on c.contentid = wh.contentid
 where c.genrename is not null
 group by
 p.userid,
 p.nickname,
 c.genrename),
ranked as (
 select *,
row_number() over (
  partition by userid, nickname
  order by watchedcount desc) as rn
  from genre_counts)
select
    userid,
    nickname,
    genrename as most_watched_genre,
watchedcount
from ranked
where rn = 1
order by userid, nickname;


--Profillerin en çok izledikleri içerikleri listeler
with content_counts as (
select 
p.userid,
p.nickname,
c.contentname,
count(*) as watchedcount
from PROFILES p
join WATCH_HISTORY wh
on wh.userid = p.userid and wh.nickname = p.nickname
join CONTENT c on c.contentid = wh.contentid
 where p.isadult = 1 
 group by
 p.userid,
 p.nickname,
 c.contentname),
ranked as (select *,
row_number() over ( partition by userid, nickname
  order by watchedcount desc) as rn
  from content_counts)
select
    userid,
    nickname,
    contentname as most_watched_content,
watchedcount
from ranked
where rn = 1
order by watchedcount;


--Verilen oylarýn ortalamasý
select
    avg(ratingvalue) as average_rating
from RATING;

--Profillerin ortalama izleme süreleri
select
    p.userid,
    p.nickname,
    avg(watched_minutes) as average_minute
from PROFILES p
join WATCH_HISTORY wh
    on wh.userid = p.userid
   and wh.nickname = p.nickname
where p.isadult=0
group by
    p.userid,
    p.nickname
order by
    p.userid,
    p.nickname;

--Profillerin verdiði oylarýn ortalamasý
select p.userid,p.nickname,
avg(ratingvalue) as average_rating
from PROFILES p 
join RATING r on r.userid = p.userid and r.nickname = p.nickname 
where p.isadult = 0 
group by
     p.userid,
     p.nickname
order by 
     p.userid,
     p.nickname;

--Ýçeriklerin türlerine göre ortalama süre
select  c.genrename,
avg (watched_minutes) as average_minute
from CONTENT c 
join WATCH_HISTORY wh on wh.contentid = c.contentid
where c.genrename is not null
group by 
c.genrename
order by 
c.genrename;

--60 dk dan uzun süren içerikler
select c.contentid,c.contentname,wh.watched_minutes
from CONTENT c 
join WATCH_HISTORY wh on wh.contentid = c.contentid
where watched_minutes >= 60

--Hiçbir izleme geçmiþinde olmayan içerikler
select
    c.contentid,
    c.contentname,
    c.releaseyear,
    c.genrename,
    c.contenttype
from CONTENT c
where not exists (
    select 1
    from WATCH_HISTORY wh
    where wh.contentid = c.contentid
)
order by c.contentname, c.releaseyear;

--Hiçbir izleme listesine eklenmeyen içerikler
select c.contentid,
c.contentname,
c.releaseyear,
c.genrename,
c.contenttype 
from CONTENT c
where not exists (
 select 1 from WATCH_LIST wl
 where wl.contentid=c.contentid)
 order by c.contentname,c.releaseyear;

 --Ýçeriklerin kaç tane izleme listesine eklendiði
 select
    c.contentid,
    c.contentname,
    count(*) as added_count
from WATCH_LIST wl
join CONTENT c on c.contentid = wl.contentid
group by
    c.contentid,
    c.contentname
order by
    added_count desc;


--En çok izleme listesine eklenen 5 içerik
select top 5 
c.contentid,
c.contentname,
count(*) as added_count 
from WATCH_LIST wl 
join CONTENT c on c.contentid=wl.contentid
group by c.contentid,
     c.contentname
order by added_count desc;


--Yetiþkin profilleri tarafýndan en çok izleme listesine eklenen 5 içerik
select top 5 
c.contentid ,
c.contentname,
count(*) as added_count
from WATCH_LIST wl
join CONTENT c on wl.contentid = c.contentid
join PROFILES p on wl.userid = p.userid and wl.nickname = p.nickname
where p.isadult = 1 
group by 
c.contentid,
c.contentname
order by added_count desc;


--çocuklarýn eklediði top 5
select top 5 
c.contentid ,
c.contentname,
c.minage,
count(*) as added_count
from WATCH_LIST wl
join CONTENT c on wl.contentid = c.contentid
join PROFILES p on wl.userid = p.userid and wl.nickname = p.nickname
where p.isadult = 0
group by
c.contentid,
c.contentname,
c.minage
order by added_count desc;


--Ayla70 nicknameli kullanýcýnýn izleme geçmiþi
select
    wh.watchhistoryid,
    wh.lastwatched,
    wh.watchtype,
    c.contentname,
    c.releaseyear,
    c.genrename,
    wh.seasonnumber,
    wh.episodenumber,
    wh.watched_minutes
from WATCH_HISTORY wh
join CONTENT c on c.contentid = wh.contentid
where wh.userid = 5 and wh.nickname = 'ayla70'
order by wh.lastwatched desc;

--Ayný kullanýcýnýn izleme listesi
select 
wl.addeddate,
c.contentid,
c.contentname
from WATCH_LIST wl
join CONTENT c on wl.contentid = c.contentid
where wl.userid = 5 and wl.nickname = 'ayla70'
order by wl.addeddate desc;



--Dizilerin toplam bölüm sayýlarý
select
    c.contentname,
    s.totalseason,
    COUNT (episodenumber) as total_episode
from CONTENT c
join SERIES s on s.contentid = c.contentid
join EPISODES e on e.contentid= c.contentid
group by
   c.contentname,
   s.totalseason
order by
   c.contentname,
   s.totalseason;



--Çocuklarýn en çok eklediði 3 tür    
select top 3
c.contentid , c.genrename,
count(*) as added_count
from WATCH_LIST wl
join CONTENT c on wl.contentid = c.contentid
join PROFILES p on wl.userid = p.userid and wl.nickname = p.nickname
where p.isadult = 0 
group by c.contentid,c.genrename
order by added_count desc;


--Kullanýcýlarýn yaþlarý
select firstname,lastname,dateofbirth,
 DATEDIFF(YEAR, dateofbirth, GETDATE()) 
 -CASE 
 WHEN (MONTH(dateofbirth) >= MONTH(GETDATE())) 
 THEN 1 ELSE 0 
 END AS CurrentAge
 FROM USERS;

 --Profillerin yaþlarý
 select nickname,dateofbirth,
 DATEDIFF(YEAR, dateofbirth, GETDATE()) 
 -CASE 
 WHEN (MONTH(dateofbirth) >= MONTH(GETDATE())) 
 THEN 1 ELSE 0 
 END AS CurrentAge
 FROM PROFILES;


 --Yaþý tutmamasýna raðmen yetiþkin içerik izleyen çocuk profili kontrolü
 select
    p.nickname,
    c.contentname,
    c.minage as age_limit,
    (datediff(year, p.dateofbirth, getdate())
 - case
  when (month(p.dateofbirth) >= month(getdate()))
  then 1 else 0 end) as profile_age
from WATCH_HISTORY wh
join PROFILES p on p.userid = wh.userid and p.nickname = wh.nickname
join CONTENT c on c.contentid = wh.contentid
where ( datediff(year, p.dateofbirth, getdate())
 - case
when (month(p.dateofbirth) >= month(getdate()))
then 1 else 0 end ) < c.minage
order by p.nickname, c.contentname;



--Ýzleme listesi için yaþ sýnýrýný kontrol eder
select u.firstname,
u.username,
c.contentname,
c.minage as agelimit,
datediff(year, u.dateofbirth, getdate()) as userage
from WATCH_LIST wl
join USERS u on wl.userid=u.userid
join CONTENT c on wl.contentid= c.contentid
where datediff (year,u.dateofbirth,getdate()) < c.minage;



--7 yaþýndan küçüklerin izleme listelerine ekledikleri içeriklerin sayýsý
select 
    c.contentname,
    count(*) AS watchedcount
from WATCH_HISTORY wh
join PROFILES P ON wh.userid = p.userid and wh.nickname= p.nickname
join CONTENT c ON wh.contentid = c.contentid
where (DATEDIFF(YEAR, p.dateofbirth, GETDATE()) -
case 
when (MONTH(p.dateofbirth) >= MONTH(GETDATE())) 
THEN 1 ELSE 0 END) < 7
GROUP BY 
  c.contentname
ORDER BY
  watchedcount DESC;




--12 yaþýndan küçüklerin izleme listelerine ekledikleri içeriklerin sayýsý
select 
c.contentname,c.minage,
count(*) as addedcount 
from WATCH_LIST wl 
join PROFILES p on wl.userid = p.userid and wl.nickname = p.nickname 
join CONTENT c on wl.contentid = c.contentid
where ( DATEDIFF(YEAR, p.dateofbirth, GETDATE()) -
CASE 
WHEN (MONTH(p.dateofbirth) >= MONTH(GETDATE()))
THEN 1 ELSE 0  END ) < 12
group by c.contentname,c.minage
order by addedcount DESC;


--Meslek gruplarýnýn en çok izlediði türleri listeler
with genre_counts as (
select
u.occupation,
c.genrename,
count(*) as watchedcount
from WATCH_HISTORY wh
join USERS u on u.userid = wh.userid
join PROFILES p on p.userid = wh.userid and p.nickname = wh.nickname
join CONTENT c on c.contentid = wh.contentid
where c.genrename is not null
group by
    u.occupation,
    c.genrename),
    ranked as (select *,
dense_rank() over (
partition by occupation
order by watchedcount desc) as rnk
from genre_counts)
select
    occupation,
    genrename as most_watched_genre,
    watchedcount
from ranked
where rnk = 1
order by occupation, most_watched_genre;



--Dizilerin türlerine göre ortalama bölüm süreleri
select
    c.genrename,
    avg(e.duration) as avg_episode_duration
from CONTENT C
JOIN SERIES S
    ON s.contentid = c.contentid
join EPISODES e on e.contentid = c.contentid
where c.genrename IS NOT NULL
group by 
c.genrename
order by avg_episode_duration DESC;













