Use WorldCupDB
GO
-- Procedure: Allow a fan to place a booking for tickets to a specific match
CREATE PROCEDURE sp_MatchTicketBooking
(
-- Parameter setup
	@FanID INT,
	@MatchID INT,
	@NumberOfTickets INT,
	@TicketType NVARCHAR(10),
	@PaymentMethod NVARCHAR(20)
)
AS
BEGIN
	DECLARE @TotalPrice DECIMAL (10,2), @BookingID INT;

	BEGIN TRANSACTION

	BEGIN TRY
		
		SELECT TOP (@NumberOfTickets) TicketID, Price -- Fetches ticket prices according to how many the fan wants
		INTO #FanSelectingTickets
		FROM [dbo].[Ticket]
		WHERE MatchID = @MatchID AND TicketType = @TicketType AND AvailabilityStatus = 'Available' -- Fan params set constraints and ensures the tickets are actually available
		ORDER BY Price ASC -- Realistically Fans want the cheapest prices avaialble so we ORDER BY Price ASC
		

	SELECT @TotalPrice = SUM(Price) -- Fans TotalPrice after selecting tickets
	FROM #FanSelectingTickets

		 -- Insert a booking
		 INSERT INTO [dbo].[Booking]
					(
						FanID, BookingDate, NumberOfTickets, PaymentMethod, TotalAmount, BookingStatus
					)
			VALUES
					(
						@FanID, GETDATE(), @NumberOfTickets, @PaymentMethod, @TotalPrice, 'Confirmed'
					);

		SET @BookingID = SCOPE_IDENTITY(); -- Scope_Identity refers to the last auto-generated ID value that the script just executed, in our case that would be the ID created when we inserted into [dbo].[Booking]
					
		-- Junction table rebalencing
		INSERT INTO [dbo].[Booking_Ticket]
					(
						BookingID, TicketID
					)
		SELECT @BookingID, TicketID
		FROM #FanSelectingTickets

		-- Updating tickets table for tickets sold and setting those tickets too 'Unavailable'
		UPDATE t
		SET AvailabilityStatus = 'Unavailable'
		FROM [dbo].[Ticket] t
		INNER JOIN [dbo].[Booking_Ticket] bt ON (t.TicketID = bt.TicketID)
		WHERE bt.BookingID = @BookingID

		COMMIT TRANSACTION

		END TRY

		BEGIN CATCH
			ROLLBACK TRANSACTION
			THROW;
		END CATCH
END
-- Function 1: Calculate the age of a fan function
CREATE FUNCTION fn_AgeCalculation
	(
	@DateOfBirth DATE
	)
	RETURNS INT
	AS
	BEGIN
	DECLARE @IntAge INT;
	SET @IntAge = DATEDIFF(YEAR, @DateOfBirth, GETDATE())
	RETURN @IntAge
	END

-- Function 2: Ticket price category (Budget, standard or VIP) based on price
CREATE FUNCTION fn_TicketCategory
	(
    @Price MONEY
	)
RETURNS NVARCHAR(8)
AS
BEGIN
    DECLARE @TicketCategory NVARCHAR(8);

    SET @TicketCategory =	CASE
								WHEN @Price < 249 THEN 'Budget'
								WHEN @Price BETWEEN 250 AND 350 THEN 'Standard'
								ELSE 'VIP'
							END

    RETURN @TicketCategory
END

-- View 1: Match schedule for 2026 FIFA World Cup
CREATE VIEW vw_MatchSchedule
AS 
SELECT m.MatchID, m.MatchDate, m.KickOffTime, m.Stage, s.StadiumName, t1.TeamName AS Team1Name, t2.TeamName AS Team2Name
FROM [dbo].[Match] m
INNER JOIN [dbo].[Stadium] s ON (m.StadiumID = s.StadiumID)
INNER JOIN [dbo].[Team] t1 ON (m.Team1ID = t1.TeamID)
INNER JOIN [dbo].[Team] t2 ON (m.Team2ID = t2.TeamID)

-- View 2: Ticket pricing and availbility summary using our ticket category function creted earlier
CREATE VIEW vw_TicketPricingAvail
AS
SELECT TicketID, MatchID, SeatNumber, Section, Price, TicketType, AvailabilityStatus, dbo.fn_TicketCategory(Price) AS Category -- Function we created earlier
FROM [dbo].[Ticket]

SELECT * FROM [dbo].[Fan]
-- View 3: Fan bookings summary (Total bookings booked and total amount spent)
CREATE VIEW vw_FanBookingsSummary
AS
SELECT f.FanID, f.FirstName, f.LastName, COUNT(b.BookingID) AS FanTotalBookings, SUM(b.TotalAmount) AS TotalAmountFanSpent
FROM [dbo].[Fan] f
LEFT JOIN [dbo].[Booking] b ON (f.FanID = b.FanID)
GROUP BY f.FanID, f.FirstName, f.LastName