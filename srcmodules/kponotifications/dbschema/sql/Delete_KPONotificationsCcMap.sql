IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsCcMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsCcMap]
	')
END