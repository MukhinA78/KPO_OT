IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsRecipientsMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsRecipientsMap](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [bigint] NOT NULL,	
	[Type] [nvarchar]( 30 ) NOT NULL,
	[CatID] [bigint] NULL,
	[AttrID] [int] NULL,
	[AttrSource] [nvarchar]( 30 ) NOT NULL,
	[UserID] [int] NULL,
	[GroupID] [int] NULL,
	[UGName] [nvarchar]( 300 ) NULL,
	[eMail] [nvarchar]( 100 ) NULL,
	[ServiceID] [int] NULL,
	[MapID] [bigint] NULL,
	[StepID] [bigint] NULL
)')
END