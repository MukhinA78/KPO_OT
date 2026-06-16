IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsAttrsMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsAttrsMap]
	')
END