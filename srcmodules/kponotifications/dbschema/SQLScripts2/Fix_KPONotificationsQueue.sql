BEGIN TRANSACTION;
	ALTER TABLE [KPONotificationsQueue] ADD [ExtendedStrData] nvarchar(max) null;
	ALTER TABLE [KPONotificationsQueue] ADD [ExtendedIntData] bigint null;
COMMIT; 