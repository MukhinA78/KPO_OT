IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_AttrNames') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocs_AttrNames]
	')
END