IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_EDPM_DDMDocumentsList' ) AND type = 'U')
BEGIN
	EXEC('
		ALTER TABLE KPO_EDPM_DDMDocumentsList
			DROP CONSTRAINT KPO_EDPM__UniqueKeyDDMDocumentsList;
		DROP TABLE [KPO_EDPM_DDMDocumentsList];
	')
END