IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSended') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsSended'', ''KPONotificationsSent''
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueueWrite') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsQueueWrite'', ''KPONotificationsQueue''
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsMap') AND type = 'U')
BEGIN
    ALTER TABLE [KPONotificationsMap]
    ADD [RepeatInterval] [int] NULL
END;