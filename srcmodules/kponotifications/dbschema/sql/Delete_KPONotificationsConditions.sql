IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsConditions') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsConditions]
	')
END