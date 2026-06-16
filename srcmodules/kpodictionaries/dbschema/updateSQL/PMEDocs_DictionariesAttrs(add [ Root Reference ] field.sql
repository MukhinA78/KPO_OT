
IF NOT EXISTS ( SELECT * FROM INFORMATION_SCHEMA.COLUMNS
		WHERE TABLE_NAME='PMEDocs_DictionariesAttrs' AND COLUMN_NAME='RootRef' )
BEGIN 
	ALTER TABLE [PMEDocs_DictionariesAttrs] 
		ADD [RootRef] [bigint] 
		CONSTRAINT PMEDocs_DictionariesAttrs_RootRef_Default DEFAULT null WITH VALUES;
END;