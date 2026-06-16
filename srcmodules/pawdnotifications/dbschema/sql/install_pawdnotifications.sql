IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDNotificationsLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDNotificationsLog](
	[ID] [bigint] NOT NULL,
	[NotifID] [bigint] NOT NULL,
	[NotifDate] [datetime] NOT NULL ,
	[SapTime] [real] NOT NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDNotificationsCurrentLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDNotificationsCurrentLog](
	[ID] [bigint] NOT NULL,
	[NotifID] [bigint] NOT NULL,
	[NotifDate] [datetime] NOT NULL ,
	[SapTime] [real] NOT NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDNotificationsErrorLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDNotificationsErrorLog](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Message] [nvarchar](max) NULL,
	[ErrorDate] [datetime] NOT NULL 
)')
END