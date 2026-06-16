IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDNotificationsLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDNotificationsLog](
	[ID] [bigint] NOT NULL,
	[NotifID] [bigint] NOT NULL,
	[NotifDate] [datetime] NOT NULL,
	[SapTime] [real] NOT NULL
)')
END