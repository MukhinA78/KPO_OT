IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsLog](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [bigint] NULL,
	[NodeID] [bigint] NULL,
	[NodeName] [nvarchar](max) NULL,
	[DTime] [datetime],
	[Message] [nvarchar](max) NULL,
	[Status] [nvarchar](20) NULL,
	[MapID] [bigint] NULL,
	[StepID] [bigint] NULL
)')
END