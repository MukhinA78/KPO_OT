IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSQL') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsSQL](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [int] NOT NULL,
	[SQL] nvarchar(max) null
)')
END