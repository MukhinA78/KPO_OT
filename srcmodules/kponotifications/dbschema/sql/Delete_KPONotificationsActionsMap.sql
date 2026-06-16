IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsActionsMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsActionsMap]
	')
END