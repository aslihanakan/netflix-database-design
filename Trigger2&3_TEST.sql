SELECT TOP 5 
userid, nickname, isadult
FROM PROFILES
WHERE isadult = 0
ORDER BY userid;

SELECT TOP 5 
contentid, minage, contenttype
FROM CONTENT
WHERE minage >= 16
ORDER BY minage DESC;


BEGIN TRAN;
INSERT INTO WATCH_HISTORY
(userid, nickname, contentid, watchtype, seasonnumber, episodenumber, watched_minutes)
VALUES
(29, 'asya', 9, 'movie', NULL, NULL, 10);
ROLLBACK;


BEGIN TRAN;
INSERT INTO WATCH_LIST
(userid, nickname, contentid,addeddate)
VALUES
(29, 'asya', 10,2026-01-04)
ROLLBACK;
