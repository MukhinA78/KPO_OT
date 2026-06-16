IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_CreatedCompaundDocs') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocs_CreatedCompaundDocs]
	')
END