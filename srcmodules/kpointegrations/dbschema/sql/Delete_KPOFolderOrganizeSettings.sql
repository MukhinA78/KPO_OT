IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOFolderOrganizeSettings') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPOFolderOrganizeSettings]
	')
END