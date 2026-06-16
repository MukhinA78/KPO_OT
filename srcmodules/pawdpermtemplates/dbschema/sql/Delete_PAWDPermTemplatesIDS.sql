IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDPermTemplatesIDS') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDPermTemplatesIDS]
	')
END