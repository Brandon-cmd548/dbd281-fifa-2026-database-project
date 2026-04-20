USE WorldCupDB
GO
--- Transactions ---
--Transaction 1: New match entered into records
BEGIN TRY -- Attemts to enter a match record
	BEGIN TRANSACTION 
		DECLARE @TeamScore1 INT, @TeamScore2 INT, @KickOffTime TIME, @Stage NVARCHAR (10) 
		SET @TeamScore1 = 2
		SET @TeamScore2 = 2
		SET @KickOffTime = '19:00'
		SET @Stage = 'Group Stage'
		INSERT INTO dbo.Match 
		(StadiumID, Team1ID, Team2ID, TournamentID, MatchDate, KickOffTime, Stage, Team1Score, Team2Score)
		VALUES 
		(1, 4, 2, 1, GetDate(), @KickOffTime, @Stage, @TeamScore1, @TeamScore2)
	COMMIT TRANSACTION --Saves the record to the table
	PRINT 'Saved Match' --Shows corresponding msg
END TRY

BEGIN CATCH -- If transaction fails it will rollback/undo transaction
	ROLLBACK
	PRINT 'Failed to add match' --Shows corresponding msg
END CATCH

SELECT * FROM dbo.Match --Displayes the table to see new record

--Transaction 2: New team added to table
BEGIN TRY -- Attemts to enter a match record
	BEGIN TRANSACTION
		DECLARE @TeamName NVARCHAR(10), @TeamRanking INT, @GroupName CHAR, @FoundedYear INT
		SET @TeamName = 'South Africa'
		SET @TeamRanking = 0 --Intentionally violates range to show CATCH statement works
		SET @GroupName = 'A'
		SET @FoundedYear = 1950
		INSERT INTO dbo.Team
		(TeamName, TeamRanking, GroupName, FoundedYear)
		Values
		(@TeamName, @TeamRanking, @GroupName, @FoundedYear)
	COMMIT TRANSACTION --Saves the record to the table
	PRINT 'Team Added' --Shows corresponding msg
END TRY

BEGIN CATCH
	ROLLBACK
	PRINT 'Failed to add team' --Shows corresponding msg
END CATCH

SELECT * FROM dbo.Team --Displayes the table to see new record

GO
--- Cursors ---
--Cursor 1: Generateing Report
DECLARE cs_Report CURSOR FOR --Create a cursor to read the table row by row
SELECT 
t1.TeamName, t2.TeamName, Team1Score, Team2Score 
FROM dbo.Match m
INNER JOIN dbo.Team t1 ON m.Team1ID = t1.TeamID --seperating the tow TeamIDs in each row to be able to refer to them independently
INNER JOIN dbo.Team t2 ON m.Team2ID = t2.TeamID

DECLARE @Team1 NVARCHAR(10), @Team2 NVARCHAR(10), @Score1 INT, @Score2 INT, @Winner NVARCHAR(10)

OPEN cs_Report --Open the cursor for use

FETCH NEXT FROM cs_Report --Get data from first row
INTO @Team1, @Team2, @Score1, @Score2

PRINT 'Tournament Game Summary'
PRINT '_______________________________________________'

WHILE @@FETCH_STATUS =  0 --Loop untill all rows have been processed
BEGIN
	IF @Score1 > @Score2 --Decide winning team based on compairing score
	BEGIN
		SET @Winner = @Team1
	END
	ELSE
	BEGIN
		SET @Winner = @Team2
	END
	--Print match details
	PRINT 'Match: ' + @Team1 + ' vs ' + @Team2
	PRINT 'Game Score: ' + CAST(@Score1 AS NVARCHAR) + ' - ' + CAST(@Score2 AS NVARCHAR)
	PRINT 'Winner: ' + @Winner
	PRINT '________________________________________________'

	FETCH NEXT FROM cs_Report -- Get data from next row
	INTO @Team1, @Team2, @Score1, @Score2
END

Close cs_Report --Close the cursor
DEALLOCATE cs_Report --Delete cursor after use

--Cursor 2: List Team Composition
DECLARE cs_Teams Cursor FOR ---Create a cursor to read the table row by row
SELECT TeamName, FirstName, LastName, Position, JerseyNumber FROM Team T
INNER JOIN Player P ON T.TeamID = P.TeamID

DECLARE @Team NVARCHAR(10), @FName NVARCHAR(10), @LNAME NVARCHAR(10), @Pos NVARCHAR(10), @Jersey INT

OPEN cs_Teams --Open the cursor for use

FETCH NEXT FROM cs_Teams --Get data from first row
INTO @Team, @FName, @LName, @Pos, @Jersey

PRINT 'Team Composition'
PRINT '_____________________________'

WHILE @@FETCH_STATUS = 0 --Loop untill all rows have been processed
BEGIN
	--Print players details
	PRINT 'Team: ' + @Team
	PRINT 'Player: ' + @FName
	PRINT 'Position: ' + @Pos
	PRINT 'Jersey: ' + CAST(@Jersey AS NVARCHAR)
	PRINT '________________________'

	FETCH NEXT FROM cs_Teams -- Get data from next row
	INTO @Team, @FName, @LName, @Pos, @Jersey
END

CLOSE cs_Teams --Close the cursor
DEALLOCATE cs_Teams --Delete cursor after use
GO
--- Triggers ---
--Trigger 1: Check that a team is not playing itself
CREATE TRIGGER tr_MatchCheck --Creating Trigger
ON dbo.Match
FOR INSERT --will activate when inserting into Match table
AS
BEGIN
	IF EXISTS ( --will only Rollback if the matching data exists
	SELECT * FROM inserted 
	WHERE Team1ID = Team2ID) --Makes a table that can only contain matches where a team playes itself
	BEGIN
		RAISERROR('Team cannot play against itself',16,1) --Shows corresponding error
		ROLLBACK TRANSACTION --Undos Changes
	END
END

GO

--Trigger 2: Checks that there are not more than 21 players in each team when adding a new player
CREATE TRIGGER tr_PlayerCheck --Creating Trigger
ON dbo.Player
FOR INSERT --will activate when inserting into Player table
AS
BEGIN
	IF Exists ( --will only Rollback if the matching data exists
	SELECT p.TeamID
        FROM Player p
        JOIN inserted i ON p.TeamID = i.TeamID
        GROUP BY p.TeamID
        HAVING COUNT(p.PlayerID) > 21 -- Creates a table that shows how many players are in each teams but only if there is more than 21 players in a team
	)
	BEGIN
		RAISERROR('No more than 21 players can be on a team',16,1) --Shows corresponding error
		ROLLBACK TRANSACTION --Undos Changes
	END
END

--Transaction to add players to activate Trigger 2
BEGIN TRANSACTION 
INSERT INTO Player
(TeamID, FirstName, LastName, DateOfBirth, Position, JerseyNumber, Height, Weight, JoinedDate)
VALUES
(1, 'John', 'Doe', '1995-02-02', 2, 1, 1.8, 100, '2010-01-01')
COMMIT TRANSACTION