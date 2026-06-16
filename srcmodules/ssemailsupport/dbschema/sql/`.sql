IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('SSEmailTemplates') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [SSEmailTemplates]
	')
END

