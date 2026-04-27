select 
u.userid , u.username ,
s.planname, s.price , s.paymentmethod , s.startdatetime 
from USERS u
JOIN SUBSCRIPTION s 
on s.userid = u.userid 
where s.isactive = 0 
order by s.startdatetime desc;

BEGIN TRAN;
INSERT INTO PROFILES (userid, nickname, isadult, chosenlanguage)
VALUES (2, 'ASLIHAN', 1, 'Turkish');
ROLLBACK;

SELECT TOP 5 userid, startdatetime, enddatetime, isactive, planname
FROM SUBSCRIPTION
WHERE isactive = 1
ORDER BY userid;

-- 2) Yeni aktif abonelik ekleyip eskiyi kapatýp kapatmadýðýna bakýyoruz  (startdatetime: 1 gun ileri)
INSERT INTO SUBSCRIPTION (userid, startdatetime, enddatetime, isactive, planname, price, paymentmethod)
VALUES (1, DATEADD(day, 1, GETDATE()), NULL, 1, 'Premium', 229.99, 'credit card');

SELECT *
FROM SUBSCRIPTION
WHERE userid = 1
ORDER BY startdatetime DESC;

