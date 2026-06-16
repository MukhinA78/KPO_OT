IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_BravaExt_UseHistory' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_BravaExt_UseHistory]
	')
END