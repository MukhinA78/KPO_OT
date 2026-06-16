IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsUnsubscribe') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsUnsubscribe](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [bigint] NOT NULL,
	[UserID] [bigint] NOT NULL
)')
END