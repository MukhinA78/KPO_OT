IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOHR_XML_Dictionaries_Map') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPOHR_XML_Dictionaries_Map]
	')
END