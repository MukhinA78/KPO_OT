IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueueWrite') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsQueueWrite](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [bigint] NOT NULL,
	[RuleID] [int] NOT NULL,
	[WriteTime] [datetime] NOT NULL,
	[eMail] [nvarchar](100) NOT NULL,
	[Recipient] [nvarchar](200) NULL,
	[SingleSend] [int] NULL
)')
END