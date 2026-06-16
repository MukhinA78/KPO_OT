IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOHR_XML_EmployeeAttributes_Map') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPOHR_XML_EmployeeAttributes_Map]
	')
END