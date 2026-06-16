IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SysNameAssignedNodes') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_SysNameAssignedNodes]
	')
END