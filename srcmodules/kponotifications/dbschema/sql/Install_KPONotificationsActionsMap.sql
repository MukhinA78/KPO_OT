IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsActionsMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsActionsMap](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [int] NOT NULL,
	[ActionID] [int] NOT NULL,
	[ActionType] [nvarchar](50) NOT NULL
)')
END