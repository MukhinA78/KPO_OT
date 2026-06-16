IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDFRightsLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDDFRightsLog]
	')
END