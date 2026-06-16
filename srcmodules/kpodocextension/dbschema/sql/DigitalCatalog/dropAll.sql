IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_Settings' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DDCatalog_Settings]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_PrCreationQueue' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DDCatalog_PrCreationQueue]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_LLAttrDataExtension' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DDCatalog_LLAttrDataExtension]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_LLAttrDefExtension' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DDCatalog_LLAttrDefExtension]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_CompletionHistory' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DDCatalog_CompletionHistory]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_EDPM_DDMDocumentsList' ) AND type = 'U')
BEGIN
	EXEC('
		ALTER TABLE KPO_EDPM_DDMDocumentsList
			DROP CONSTRAINT KPO_EDPM__UniqueKeyDDMDocumentsList;
		DROP TABLE [KPO_EDPM_DDMDocumentsList];
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_EDPM_DDMDocumentsRoles' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_EDPM_DDMDocumentsRoles]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_EDPM_DDMList' ) AND type = 'U')
BEGIN
	EXEC('
		ALTER TABLE KPO_EDPM_DDMList
			DROP CONSTRAINT KPO_EDPM__UniqueKeyDDMList;
		DROP TABLE [KPO_EDPM_DDMList];
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDM_WWork_Extension' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DDM_WWork_Extension]
	')
END