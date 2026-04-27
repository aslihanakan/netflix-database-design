--1)
create trigger WatchHistory_ContentCheck
on WATCH_HISTORY
after insert, update --kayýt eklendiðinde ve güncellendiðinde çalýþýyo
as
begin set nocount on;
if exists ( --girdiðimiz içerikle girmeye çalýþtýðýmýz tür uyuyo mu bakar 
select 1
from inserted i
join CONTENT c on c.contentid = i.contentid
where (c.contenttype = 'movie'  and i.watchtype <> 'movie')
        or (c.contenttype = 'series' and i.watchtype <> 'episode'))
begin
raiserror('The content type WATCH_HISTORY does not match.', 16, 1);
rollback transaction;
return;
end;

    --insert girilirken eklenmeye çalýþýlan bölüm gerçekten var mý kontrol eder--
 if exists (
 select 1
 from inserted i
 join CONTENT c on c.contentid = i.contentid
 left join EPISODES e on e.contentid = i.contentid
           and e.seasonnumber = i.seasonnumber
           and e.episodenumber = i.episodenumber
where c.contenttype = 'series'and i.watchtype = 'episode'and e.contentid is null)
begin
raiserror('WATCH_HISTORY episode not found.', 16, 1);
rollback transaction;
return;
end;
end;
go



--2)Çocuk profillerinin yetiþkin içerik izleyememesini kontrol eder
create trigger AgeControl_Watchlist
on WATCH_LIST
after insert, update
as begin
set nocount on;
if exists (select 1 
from inserted i
join PROFILES p on p.userid = i.userid and p.nickname = i.nickname
join CONTENT c on c.contentid = i.contentid
where p.isadult = 0 and c.minage >= 16)
begin
raiserror('Your age is not suitable for this content', 16, 1);
rollback transaction;
return;
end;
end;
go

--3)Çocuk profillerinin izleme listesine yetiþkin içerik eklememelerini kontrol eder
create trigger trg_agecontrol_watch_history
on WATCH_HISTORY
after insert, update
as begin
set nocount on;
if exists (select 1 
from inserted i
join PROFILES p on p.userid = i.userid and p.nickname = i.nickname
join CONTENT c on c.contentid = i.contentid
where p.isadult = 0 and c.minage >= 16)
begin
raiserror('your age is not suitable for this content', 16, 1);
rollback transaction;
return;
end;
end;
go


/* PROFILES: aktif abonelik yoksa profil acamasin */
create trigger trg_subscription_control
on PROFILES
instead of insert
as
begin
    set nocount on;

    if exists (
        select 1
        from inserted i
        left join SUBSCRIPTION s
            on s.userid = i.userid
           and s.isactive = 1
        where s.userid is null
    )
    begin
        raiserror('you must have an active subscription to create a profile', 16, 1);
        rollback transaction;
        return;
    end;

    insert into PROFILES (userid, nickname, isadult, chosenlanguage)
    select userid, nickname, isadult, chosenlanguage
    from inserted;
end;
go


/*SUBSCRIPTION: yeni abonelik eklenince onceki aktif kapansin ve tarih cakismasi olmasin */
create trigger trg_Subscription_AutoClose
on SUBSCRIPTION
instead of insert
as
begin
    set nocount on;

    update s
    set s.isactive = 0,
        s.enddatetime = isnull(i.startdatetime, getdate())
    from SUBSCRIPTION s
    join inserted i on i.userid = s.userid
    where i.isactive = 1
      and s.isactive = 1
      and s.startdatetime < isnull(i.startdatetime, getdate());

    insert into SUBSCRIPTION (userid, startdatetime, enddatetime, isactive, planname, price, paymentmethod)
    select
        userid,
        isnull(startdatetime, getdate()),
        enddatetime,
        isactive,
        planname,
        price,
        paymentmethod
    from inserted;
end;
go

