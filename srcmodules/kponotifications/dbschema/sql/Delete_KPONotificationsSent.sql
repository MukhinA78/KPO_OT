IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSent') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsSent]
	')
END