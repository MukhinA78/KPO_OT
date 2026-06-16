IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDOCSNotificationsSendLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDOCSNotificationsSendLog]
	')
END