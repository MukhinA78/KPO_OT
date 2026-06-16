BEGIN TRANSACTION;
	ALTER TABLE [KPONotificationsQueue] ADD [NextTime] datetime null;
COMMIT; 