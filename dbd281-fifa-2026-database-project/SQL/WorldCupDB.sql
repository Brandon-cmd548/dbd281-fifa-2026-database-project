----DATABASE CREATION----
CREATE DATABASE WorldCupDB
ON PRIMARY
(
    NAME = WorldCupData1,
    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\WorldCupData1.mdf',
    SIZE = 20MB,
    MAXSIZE = 50GB,
    FILEGROWTH = 5MB
),
FILEGROUP Secondary
(
    NAME = WorldCupData2,
    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\WorldCupData2.ndf',
    SIZE = 20MB,
    MAXSIZE = 50GB,
    FILEGROWTH = 5MB
)
LOG ON
(
    NAME = WorldCupLog1,
    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\WorldCupLog1.ldf',
    SIZE = 25MB,
    MAXSIZE = 25GB,
    FILEGROWTH = 5MB
);
GO

USE WorldCupDB;
GO



----TABLE CREATION----

--HOST TABLE--
CREATE TABLE Host (
    HostID INT IDENTITY(1, 1) PRIMARY KEY,
    CountryName VARCHAR(100) NOT NULL,
    CityName VARCHAR(100) NOT NULL
);

--TEAM TABLE--
CREATE TABLE Team (
    TeamID INT IDENTITY(1, 1) PRIMARY KEY,
    TeamName VARCHAR(100) UNIQUE NOT NULL,
    TeamRanking INT CHECK(TeamRanking > 0),
    GroupName CHAR(1) NOT NULL,
    FoundedYear INT CHECK(FoundedYear > 1850)
);

--TOURNAMENT TABLE--
CREATE TABLE Tournament (
    TournamentID INT IDENTITY(1, 1) PRIMARY KEY,
    TournamentName VARCHAR(150) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    SponsorName VARCHAR(150) NULL,

    CONSTRAINT CHK_TournamentDates CHECK (EndDate > StartDate)
);

--FAN TABLE--
CREATE TABLE Fan (
    FanID INT IDENTITY(1, 1) PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(150) UNIQUE NOT NULL,
    PhoneNumber VARCHAR(20) NULL,
    DateOfBirth DATE NOT NULL,
    Nationality VARCHAR(50) NOT NULL
);

--STADIUM TABLE--
CREATE TABLE Stadium (
    StadiumID INT IDENTITY(1, 1) PRIMARY KEY,
    HostID INT NOT NULL,
    StadiumName VARCHAR(150) NOT NULL,
    Founder VARCHAR(100) NULL,
    SeatingCapacity INT CHECK(SeatingCapacity > 0),
    SurfaceType VARCHAR(50) NOT NULL,

    FOREIGN KEY (HostID) REFERENCES Host(HostID)
);

--COACH TABLE--
CREATE TABLE Coach (
    CoachID INT IDENTITY(1, 1) PRIMARY KEY,
    TeamID INT NOT NULL,
    CoachName VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,

    FOREIGN KEY (TeamID) REFERENCES Team(TeamID)
);

--PLAYER TABLE--
CREATE TABLE Player (
    PlayerID INT IDENTITY(1, 1) PRIMARY KEY,
    TeamID INT NOT NULL,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Position VARCHAR(50) NOT NULL,
    JerseyNumber INT CHECK (JerseyNumber > 0),
    Height DECIMAL(5, 2) NULL,
    Weight DECIMAL(5, 2) NOT NULL,
    JoinedDate DATE NULL,

    FOREIGN KEY (TeamID) REFERENCES Team(TeamID)
);

--MATCH TABLE--
CREATE TABLE Match (
    MatchID INT IDENTITY(1, 1) PRIMARY KEY,
    StadiumID INT NOT NULL,
    Team1ID INT NOT NULL,
    Team2ID INT NOT NULL,
    TournamentID INT NOT NULL,
    MatchDate DATE NOT NULL,
    KickOffTime TIME NOT NULL,
    Stage VARCHAR(50) NOT NULL,
    Team1Score INT DEFAULT 0 CHECK (Team1Score >= 0),
    Team2Score INT DEFAULT 0 CHECK (Team2Score >= 0),

    CHECK (Team1ID <> Team2ID),

    FOREIGN KEY (StadiumID) REFERENCES Stadium(StadiumID),
    FOREIGN KEY (Team1ID) REFERENCES Team(TeamID),
    FOREIGN KEY (Team2ID) REFERENCES Team(TeamID),
    FOREIGN KEY (TournamentID) REFERENCES Tournament(TournamentID)
);

--TICKET TABLE--
CREATE TABLE Ticket (
    TicketID INT IDENTITY(1, 1) PRIMARY KEY,
    MatchID INT NOT NULL,
    SeatNumber VARCHAR(10) NOT NULL,
    Section VARCHAR(20) NOT NULL,
    Price DECIMAL(10, 2) CHECK(Price > 0),
    TicketType VARCHAR(50) NOT NULL,
    AvailabilityStatus VARCHAR(20) CHECK (AvailabilityStatus IN ('Available', 'Sold', 'Reserved')) DEFAULT 'Available',

    FOREIGN KEY (MatchID) REFERENCES Match(MatchID)
);

--BOOKING TABLE--
CREATE TABLE Booking (
    BookingID INT IDENTITY(1, 1) PRIMARY KEY,
    FanID INT NOT NULL,
    BookingDate DATETIME DEFAULT GETDATE(),
    NumberOfTickets INT CHECK(NumberOfTickets > 0),
    PaymentMethod VARCHAR(50) NOT NULL,
    TotalAmount DECIMAL(10, 2) CHECK(TotalAmount >= 0) NOT NULL,
    BookingStatus VARCHAR(20) DEFAULT 'Pending',

    FOREIGN KEY (FanID) REFERENCES Fan(FanID)
);

--BOOKING_TICKET TABLE--
CREATE TABLE Booking_Ticket (
    BookingID INT,
    TicketID INT,

    PRIMARY KEY (BookingID, TicketID),

    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID),
    FOREIGN KEY (TicketID) REFERENCES Ticket(TicketID)
);



----TABLE POPULATION----

--HOST TABLE--
INSERT INTO Host (CountryName, CityName) VALUES
('Qatar', 'Doha'),
('USA', 'New York'),
('England', 'London');

--TEAM TABLE--
INSERT INTO Team (TeamName, TeamRanking, GroupName, FoundedYear) VALUES
('Brazil', 1, 'A', 1914),
('France', 2, 'A', 1904),
('Argentina', 3, 'B', 1893),
('Germany', 4, 'B', 1900),
('Spain', 5, 'C', 1913);

--TOURNAMENT TABLE--
INSERT INTO Tournament (TournamentName, StartDate, EndDate, SponsorName) VALUES
('FIFA World Cup 2026', '2026-06-10', '2026-07-10', 'Adidas');

--FAN TABLE--
INSERT INTO Fan (FirstName, LastName, Email, PhoneNumber, DateOfBirth, Nationality) VALUES
('John', 'Smith', 'john.smith@email.com', '1234567890', '1990-05-12', 'USA'),
('Maria', 'Garcia', 'maria@email.com', '5551234567', '1995-02-20', 'Spain'),
('Liam', 'Brown', 'liam@email.com', NULL, '1988-11-01', 'England');

--STADIUM TABLE--
INSERT INTO Stadium (HostID, StadiumName, Founder, SeatingCapacity, SurfaceType) VALUES
(1, 'Lusail Stadium', 'Qatar Sports Authority', 88000, 'Grass'),
(2, 'MetLife Stadium', 'MetLife Corp', 82500, 'Grass'),
(3, 'Wembley Stadium', 'FA England', 90000, 'Grass');

--COACH TABLE--
INSERT INTO Coach (TeamID, CoachName, Role) VALUES
(1, 'Tite', 'Head Coach'),
(2, 'Didier Deschamps', 'Head Coach'),
(3, 'Lionel Scaloni', 'Head Coach');

--PLAYER TABLE--
INSERT INTO Player
(TeamID, FirstName, LastName, DateOfBirth, Position, JerseyNumber, Height, Weight, JoinedDate)
VALUES
(1, 'Neymar', 'Junior', '1992-02-05', 'Forward', 10, 1.75, 68.00, '2010-01-01'),
(2, 'Kylian', 'Mbappe', '1998-12-20', 'Forward', 7, 1.78, 73.00, '2017-03-01'),
(3, 'Lionel', 'Messi', '1987-06-24', 'Forward', 10, 1.70, 72.00, '2005-08-01'),
(4, 'Thomas', 'Muller', '1989-09-13', 'Midfielder', 13, 1.85, 76.00, '2009-01-01');

--MATCH TABLE--
INSERT INTO Match
(StadiumID, Team1ID, Team2ID, TournamentID, MatchDate, KickOffTime, Stage, Team1Score, Team2Score)
VALUES
(1, 1, 2, 1, '2026-06-12', '18:00', 'Group Stage', 2, 1),
(2, 3, 4, 1, '2026-06-13', '20:00', 'Group Stage', 3, 2);

--TICKET TABLE--
INSERT INTO Ticket
(MatchID, SeatNumber, Section, Price, TicketType, AvailabilityStatus)
VALUES
(1, 'A1', 'VIP', 250.00, 'Adult', 'Available'),
(1, 'A2', 'VIP', 250.00, 'Adult', 'Available'),
(2, 'B10', 'Standard', 120.00, 'Adult', 'Available'),
(2, 'B11', 'Standard', 120.00, 'Child', 'Available');

--BOOKING TABLE--
INSERT INTO Booking
(FanID, NumberOfTickets, PaymentMethod, TotalAmount, BookingStatus)
VALUES
(1, 2, 'Credit Card', 500.00, 'Confirmed'),
(2, 1, 'PayPal', 120.00, 'Pending');

--BOOKING_TICKET TABLE--
INSERT INTO Booking_Ticket (BookingID, TicketID) VALUES
(1, 1),
(1, 2),
(2, 3);

----ADMINISTRATION AND SECURITY----
--CREATING LOGIN--
USE master;
GO
CREATE LOGIN WorldCupReader
WITH PASSWORD = 'belgiumcampus';
GO

--CREATING DATABASE USER--
USE WorldCupDB;
GO
CREATE USER WorldCupReaderUser
FOR LOGIN WorldCupReader;
GO

--GRANT PERMISSION--
GRANT SELECT TO WorldCupReaderUser;
GO

----DATABASE BACKUP----
BACKUP DATABASE WorldCupDB
TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\WorldCup.bak'
WITH FORMAT,
NAME = 'WorldCupDB Full Backup';
GO

----Encryption----
CREATE MASTER KEY
ENCRYPTION BY PASSWORD = 'WorldCup123'

CREATE CERTIFICATE FanDataEncrypt
WITH SUBJECT = 'Fan Data Encryption'

CREATE SYMMETRIC KEY FanEmailKey
WITH ALGORITHM = AES_256
ENCRYPTION BY CERTIFICATE FanDataEncrypt;

OPEN SYMMETRIC KEY FanEmailKey
DECRYPTION BY CERTIFICATE FanDataEncrypt;

UPDATE Fan
SET Email = EncryptByKey(Key_GUID('FanEmailKey'), Email);

CLOSE SYMMETRIC KEY FanEmailKey;