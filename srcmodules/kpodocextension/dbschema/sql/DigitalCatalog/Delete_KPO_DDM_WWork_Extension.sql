IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDM_WWork_Extension' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DDM_WWork_Extension]
	')
END