IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('CDTS_Node_Relations') AND type = 'U')
BEGIN
	EXEC('DROP TABLE [CDTS_Node_Relations]')
END