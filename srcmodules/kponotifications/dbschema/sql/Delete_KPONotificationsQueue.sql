IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueue') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsQueue]
	')
END