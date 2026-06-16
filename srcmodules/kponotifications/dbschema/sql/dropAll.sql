IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsMap]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsAttrsMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsAttrsMap]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsConditions') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsConditions]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsWFConditions') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsWFConditions]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsRecipientsMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsRecipientsMap]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueueWrite') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsQueueWrite]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSent') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsSent]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSentLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsSentLog]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsLog]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsActionsMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsActionsMap]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsCcMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsCcMap]
	')
END
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsUnsubscribe') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsUnsubscribe]
	')
END
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueue') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsQueue]
	')
END
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSQL') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsSQL]
	')
END