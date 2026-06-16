IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSentLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsSentLog]
	')
END