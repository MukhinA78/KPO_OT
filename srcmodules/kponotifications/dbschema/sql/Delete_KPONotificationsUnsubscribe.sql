IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsUnsubscribe') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsUnsubscribe]
	')
END