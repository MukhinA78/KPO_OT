IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDPermTemplatesIDS') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDPermTemplatesIDS]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDPermTemplatesData') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDPermTemplatesData]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDFRightsPrevAudit') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDDFRightsPrevAudit]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDFRightsLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDDFRightsLog]
	')
END