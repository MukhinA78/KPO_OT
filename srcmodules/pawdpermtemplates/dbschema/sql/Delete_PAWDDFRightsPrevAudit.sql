IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDFRightsPrevAudit') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDDFRightsPrevAudit]
	')
END