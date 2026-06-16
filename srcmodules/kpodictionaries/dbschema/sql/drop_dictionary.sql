IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_Dictionaries_GlobalMethodsDef') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocs_Dictionaries_GlobalMethodsDef]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_Dictionaries_GlobalMethodsParams') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocs_Dictionaries_GlobalMethodsParams]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_DictionariesList') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocs_DictionariesList]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_DictionariesAttrs') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocs_DictionariesAttrs]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_AttrNames') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocs_AttrNames]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_DictNames') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocs_DictNames]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_CreatedCompaundDocs') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocs_CreatedCompaundDocs]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocDictList') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocDictList]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValues') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocMValues]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValuesVersionFlags') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocMValuesVersionFlags]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValuesHistoryData') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocMValuesHistoryData]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DictsRecordsRights') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DictsRecordsRights]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_MDicts_Values') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_MDicts_Values]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_MDicts_HistValues') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_MDicts_HistValues]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_MDicts_DisplayValues') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_MDicts_DisplayValues]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DictsFilters') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DictsFilters]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_MainDictsForFilters') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_MainDictsForFilters]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DictsPerm') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DictsPerm]
	')
END