IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_CV_Exported_History') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_HR_CV_Exported_History]
	')
END