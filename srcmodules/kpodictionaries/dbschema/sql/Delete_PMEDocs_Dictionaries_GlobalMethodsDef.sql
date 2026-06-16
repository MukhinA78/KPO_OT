IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_Dictionaries_GlobalMethodsDef') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocs_Dictionaries_GlobalMethodsDef]
	')
END