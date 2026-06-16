IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsWFConditions') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsWFConditions]
	')
END