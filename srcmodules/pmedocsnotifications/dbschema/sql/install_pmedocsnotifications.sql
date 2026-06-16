IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDOCSNotificationsErrorLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDOCSNotificationsErrorLog](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Message] [nvarchar](max) NULL,
	[ErrorDate] [datetime] NOT NULL 
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDOCSNotificationsSendLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDOCSNotificationsSendLog](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[ObjID] [bigint] NULL,
	[userID] [bigint] NULL,
	[RemaindDate] [date] NULL,
	[ObjName] [nvarchar](max) NULL,
	[SendDate] [datetime] NOT NULL  
)')
END 