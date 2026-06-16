IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_RoleChange_History') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_HR_RoleChange_History]
	')
END