IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSended') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsSended](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [bigint] NOT NULL,
	[RuleID] [bigint] NOT NULL,
	[eMail] [nvarchar](100) NOT NULL,
	[cc] [nvarchar](max) NULL,
	[SingleSend] [int] NULL,
	[eTemplateID] [nvarchar](300) NULL,
	[eTemplateBody] [nvarchar](max) NULL,
	[Subject] [nvarchar](max) NULL,
	[Date] [nvarchar](100) NOT NULL DEFAULT GETDATE()
)')
END