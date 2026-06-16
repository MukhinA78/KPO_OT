BEGIN TRANSACTION;
	ALTER TABLE [KPONotificationsQueue] ALTER COLUMN [NodeID] bigint null;
	ALTER TABLE [KPONotificationsQueue] ADD [WorkID] bigint null;
	ALTER TABLE [KPONotificationsQueue] ADD [SubWorkID] bigint null;
	ALTER TABLE [KPONotificationsQueue] ADD [TaskID] int null;
	ALTER TABLE [KPONotificationsQueue] ADD [UserID] bigint null;
	ALTER TABLE [KPONotificationsQueue] ADD [ProxyID] bigint null;
COMMIT; 