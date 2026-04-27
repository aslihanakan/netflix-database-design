--Testlere film bulup contentid almak için 
select top 5 
contentid, contentname, contenttype
from CONTENT
WHERE contenttype = 'movie'
order by contentid;


--Testlere dizi bulup contentid almak için 
select top 5 
contentid, contentname, contenttype
FROM CONTENT
WHERE contenttype = 'series'
order by contentid;

--Seçtiðimiz dizinin gerçek bir bölümünü bulmak için
SELECT TOP 5 
contentid, seasonnumber, episodenumber
FROM EPISODES
WHERE contentid = 3
ORDER BY seasonnumber, episodenumber;

--Profil bulmak için
SELECT TOP 5 userid, nickname
FROM PROFILES
ORDER BY userid;


BEGIN TRAN;
INSERT INTO WATCH_HISTORY
(userid, nickname, contentid, watchtype, seasonnumber, episodenumber, watched_minutes)
VALUES
(1, 'mira', 1, 'movie', NULL, NULL, 10);
ROLLBACK;



BEGIN TRAN;
INSERT INTO WATCH_HISTORY
(userid, nickname, contentid, watchtype, seasonnumber, episodenumber, watched_minutes)
VALUES
(1, 'mira',1 , 'episode', 1, 1, 10);
ROLLBACK;



BEGIN TRAN;
INSERT INTO WATCH_HISTORY
(userid, nickname, contentid, watchtype, seasonnumber, episodenumber, watched_minutes)
VALUES
(1, 'mira', 3, 'episode', 1,9999, 10);
ROLLBACK;


