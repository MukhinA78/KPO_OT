IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_MainDictsForFilters') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_MainDictsForFilters]
	')
END