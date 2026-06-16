IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_Classification_Cache') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_HR_Classification_Cache]
	')
END