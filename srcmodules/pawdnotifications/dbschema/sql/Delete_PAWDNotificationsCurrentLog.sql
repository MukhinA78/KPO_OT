IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDNotificationsCurrentLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDNotificationsCurrentLog]
	')
END