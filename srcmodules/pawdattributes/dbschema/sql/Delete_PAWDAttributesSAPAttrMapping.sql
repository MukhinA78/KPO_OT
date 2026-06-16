IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDAttributesSAPAttrMapping') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDAttributesSAPAttrMapping]
	')
END