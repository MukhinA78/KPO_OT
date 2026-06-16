IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDOCSNotificationsErrorLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDOCSNotificationsErrorLog](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Message] [nvarchar](max) NULL,
	[ErrorDate] [datetime] NOT NULL 
)')
END 