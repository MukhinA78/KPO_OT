IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Binders_TO_Workspaces_History') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_Binders_TO_Workspaces_History]
	')
END