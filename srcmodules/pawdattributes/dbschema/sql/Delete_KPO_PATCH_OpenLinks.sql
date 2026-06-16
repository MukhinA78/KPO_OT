IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PATCH_OpenLinks') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_PATCH_OpenLinks]
	')
END