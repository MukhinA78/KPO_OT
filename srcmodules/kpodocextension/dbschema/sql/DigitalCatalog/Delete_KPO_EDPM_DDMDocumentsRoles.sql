IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_EDPM_DDMDocumentsRoles' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_EDPM_DDMDocumentsRoles]
	')
END