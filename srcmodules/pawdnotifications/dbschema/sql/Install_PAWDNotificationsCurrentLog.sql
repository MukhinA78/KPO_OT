IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDNotificationsCurrentLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDNotificationsCurrentLog](
	[ID] [bigint] NOT NULL,
	[NotifID] [bigint] NOT NULL,
	[NotifDate] [datetime] NOT NULL ,
	[SapTime] [real] NOT NULL,
	[Parameter] [int] NULL
)')
END