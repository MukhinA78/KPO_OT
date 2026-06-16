BEGIN TRANSACTION;  
	IF COL_LENGTH(OBJECT_ID('KPONotificationsMap','U'),'DayMask') IS NULL
	BEGIN
		ALTER TABLE [KPONotificationsMap] ADD [DayMask] [int] NOT NULL DEFAULT 127
	END
	IF COL_LENGTH(OBJECT_ID('KPONotificationsMap','U'),'HourMask') IS NULL
	BEGIN
		ALTER TABLE [KPONotificationsMap] ADD [HourMask] [int] DEFAULT 164352
	END
	IF COL_LENGTH(OBJECT_ID('KPONotificationsMap','U'),'MinuteMask') IS NULL
	BEGIN
		ALTER TABLE [KPONotificationsMap] ADD [MinuteMask] [int] DEFAULT 1
	END
COMMIT;

Update KPONotificationsMap
set DayMask = 127,
	HourMask = 164352,
	[MinuteMask] = 1
	
Update KPONotificationsMap
	set RuleType = 4
where ID in ( 31, 32, 33, 34 )