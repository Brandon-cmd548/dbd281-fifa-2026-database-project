USE WorldCupDB
GO

---Matches with stadium and team names 

SELECT s.StadiumName, t1.TeamName, t2.TeamName, m.MatchDate 
FROM Match m 
INNER JOIN Stadium s 
ON m.StadiumID = s.StadiumID
INNER JOIN Team t1 ON m.Team1ID = t1.TeamID
INNER JOIN Team t2 ON m.Team2ID = t2.TeamID; 

---Player full name with their team and group 

SELECT p.FirstName +' '+ p.LastName AS Player, t.GroupName, t.TeamName 
FROM Player p 
INNER JOIN Team t 
ON p.TeamID = t.TeamID; 

---FANS WITH BOOKINGS,TICKETS AND MATCHES

SELECT f.FirstName, f.LastName, b.BookingID, b.BookingStatus,t.TicketID, t.SeatNumber, m.MatchDate, m.Stage 
FROM Fan f 
LEFT JOIN Booking b ON f.FanID = b.FanID 
LEFT JOIN Booking_Ticket bt ON b.BookingID = bt.BookingID 
LEFT JOIN Ticket t ON bt.TicketID = t.TicketID 
LEFT JOIN Match m ON t.MatchID = m.MatchID; 

 

 

--SUB QUERIES 
SELECT * FROM Fan;
---FANS WHO SPENT ABOVE AVERAGE 

SELECT FirstName, LastName, Email
FROM Fan 
WHERE FanID  IN ( SELECT FanID
                  FROM Booking b 
                  Where TotalAmount > (SELECT AVG(TotalAmount) FROM Booking) 
); 

--Available tickets above average price
SELECT TicketId, SeatNumber, Section, Price, AvailabilityStatus 
FROM Ticket 
Where Price > ( SELECT AVG (Price) From Ticket) 
AND AvailabilityStatus = 'Available'; 

 
--Matches with above average total goals
SELECT t1.TeamName AS Team1, t2.TeamName AS Team2, s.StadiumName,MatchGoals.TotalGoals 
FROM ( SELECT MatchID, Team1ID, Team2ID,StadiumID,Team1Score + Team2Score As TotalGoals 
       FROM Match) AS MatchGoals  
INNER JOIN Team t1 ON MatchGoals.Team1ID = t1.TeamID 
INNER JOIN Team t2 ON MatchGoals.Team2ID = t2.TeamID 
INNER JOIN Stadium s ON MatchGoals.StadiumID = s.StadiumID
WHERE MatchGoals.TotalGoals> (SELECT AVG(Team1Score + Team2Score)  
                      FROM Match); 

  
 SELECT
    m.MatchID,
    t1.TeamName AS Team1,
    t2.TeamName AS Team2,
    (SELECT COUNT(*) 
     FROM Ticket tk 
     WHERE tk.MatchID = m.MatchID 
     AND tk.Section = 'VIP') AS VIPTickets,
    (SELECT COUNT(*) 
     FROM Ticket tk 
     WHERE tk.MatchID = m.MatchID 
     AND tk.Section = 'Standard') AS StandardTickets
FROM Match m
INNER JOIN Team t1 ON m.Team1ID = t1.TeamID
INNER JOIN Team t2 ON m.Team2ID = t2.TeamID;

--CTEs 

---Match Details 

WITH MatchDetails AS ( SELECT m.MatchID, t1.TeamName AS Team1, t2.TeamName AS Team2, 
MatchDate, 
m.Team1Score + m.Team2Score AS TotalGoals 
FROM Match m 
INNER JOIN Team t1 ON m.Team1ID = t1.TeamID 
INNER JOIN Team t2 ON m.Team2ID = t2.TeamID 
) 
SELECT * FROM MatchDetails; 

--ForwardPlayers
WITH ForwardPlayers AS (SELECT p.FirstName, p.LastName, p.Position, t.TeamName 
FROM Player p 
INNER JOIN Team t ON p.TeamID = t.TeamID 
) 
SELECT *  
FROM ForwardPlayers 
WHERE Position = 'Forward'; 

--Match revenue above 400
WITH MatchRevenue AS (
    SELECT MatchID, SUM(Price) AS TotalRevenue
    FROM Ticket
    GROUP BY MatchID
)
SELECT m.MatchID, t1.TeamName AS Team1, t2.TeamName AS Team2, mr.TotalRevenue
FROM MatchRevenue mr
INNER JOIN Match m ON mr.MatchID = m.MatchID
INNER JOIN Team t1 ON m.Team1ID = t1.TeamID
INNER JOIN Team t2 ON m.Team2ID = t2.TeamID
WHERE mr.TotalRevenue > 400;

---Top 2 scoring teams
WITH TeamGoals AS (SELECT Team1ID AS TeamID, SUM(Team1Score) AS Goals 
                   FROM Match 
                   GROUP BY Team1ID
 UNION ALL 

SELECT Team2ID AS TeamID, SUM(Team2Score) AS Goals 
FROM Match 
GROUP BY Team2ID),

TotalGoalsPerTeam AS (SELECT TeamID, SUM(Goals) AS TotalGoals 
                      FROM TeamGoals 
                      GROUP BY TeamID),

RankedTeams AS (SELECT t.TeamName, tg.TotalGoals, RANK() OVER (ORDER BY 
                       tg.TotalGoals DESC) AS GoalRank 
                FROM TotalGoalsPerTeam tg 
                INNER JOIN Team t ON tg.TeamID = t.TeamID) 

SELECT *  
FROM RankedTeams 
WHERE GoalRank <= 2; 

 

 

--CASE 

---MATCH RESULTS 

SELECT MatchID, MatchDate, Team1Score, Team2Score, 
CASE  
   WHEN Team1Score > Team2Score THEN  'Team1 Win'
   WHEN Team2Score > Team1Score THEN  'Team2 Win' 
   ELSE 'Draw' 
END AS MatchResult 
FROM Match; 

--Team WIN/LOSS/DRAW
SELECT t.TeamName, 

SUM (CASE WHEN m.Team1ID = t.TeamID AND m.Team1Score > Team2Score  THEN 1 
          WHEN m.Team2ID = t.TeamID AND m.Team2Score > Team1Score THEN 1 
          ELSE 0 END ) AS WINS, 
SUM (CASE WHEN m.Team1ID = t.TeamID AND m.Team1Score < m.Team2Score THEN 1
          WHEN m.Team2ID = t.TeamID AND m.Team2Score < m.Team1Score THEN 1
          ELSE 0 END) AS Losses, 
SUM (CASE WHEN m.Team1Score = m.Team2Score THEN 1
             ELSE 0 END) AS Draws
FROM Team t
INNER JOIN Match m ON t.TeamID = m.Team1ID OR t.TeamID = m.Team2ID
WHERE t.GroupName IN ('A', 'B')
GROUP BY t.TeamName;

---CASE INSIDE SUM(), VIP VS STANDARD 
SELECT m.MatchID, t1.TeamName AS Team1, t2.TeamName AS Team2, 
       SUM(CASE WHEN tk.Section = 'VIP' THEN 1 ELSE 0 END) AS VIPTicketS, 
       SUM(CASE WHEN tk.Section = 'Standard' THEN 1 ELSE 0 END) AS StandardTickets 
FROM Match m 
INNER JOIN Team t1 ON m.Team1ID = t1.TeamID 
INNER JOIN Team t2 ON m.Team1ID = t2.TeamID 
INNER JOIN Ticket tk ON m.MatchID = tk.MatchID 
GROUP BY m.MatchID, t1.TeamName, t2.TeamName; 

 
 --TEAM PERFORMANCE
SELECT t.TeamName, SUM(CASE  
                       WHEN m.Team1ID = t.TeamID AND m.Team1Score >Team2Score THEN 1 
                       WHEN m.Team2ID = t.TeamID AND m.Team2Score > m.Team1Score Then 1 
                       ELSE 0 END) AS TotalWins, 

CASE 
   WHEN SUM ( CASE WHEN m.Team1ID = t.TeamID AND m.Team1Score > m.Team2Score THEN 1 
                   WHEN m.Team2ID = t.TeamID AND m.Team2Score > m.Team1Score THEN 1 
				   ELSE 0 END) >= 2 THEN 'Dominant' 
   WHEN SUM(CASE WHEN m.Team1ID = t.TeamID AND m.Team1Score > m.Team2Score THEN 1 
                 WHEN m.Team2ID = t.TeamID AND m.Team2Score > m.Team1Score THEN 1 
				 ELSE 0 END) = 1 THEN 'Competitive' 
ELSE 'Struggle'  
END AS PerfomanceLabel 
FROM Team t 
INNER JOIN Match m ON t.TeamID = m.Team1ID OR t.TeamID = m.Team2ID 
GROUP BY t.TeamName; 