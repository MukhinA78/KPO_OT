IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDNotificationsLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDNotificationsLog]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDNotificationsCurrentLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDNotificationsCurrentLog]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDNotificationsErrorLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDNotificationsErrorLog]
	')
END