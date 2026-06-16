IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsMap](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar]( 100 ) NOT NULL,
	[Description] [nvarchar]( max )NOT NULL,
	[SingleSend] [bit] NULL,
	[MessageTemplateID] [nvarchar]( 100 ) NULL,
	[Aliaces] [nvarchar]( max ) NULL,
	[Actions] [nvarchar]( max ) NULL,
	[From] [nvarchar]( 300 ) NOT NULL,
	[IsActive] [bit] NULL,
	[IsUnsubscribe] [bit] NULL,
	[UsubscribeTemplateID] [nvarchar]( 100 ) NULL,
	[IsRecipientsNull] [nvarchar]( 100 ) NULL,
	[EnableSend] [bit] NULL,
	[RuleType] [int] NOT NULL DEFAULT 1,
	[WFMapID] [bigint] NULL,
	[DayMask] [int] NOT NULL DEFAULT 127,
	[HourMask] [int] DEFAULT 164352,
	[MinuteMask] [int] DEFAULT 1
)')
END