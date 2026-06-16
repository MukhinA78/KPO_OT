IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsRecipientsMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsRecipientsMap]
	')
END