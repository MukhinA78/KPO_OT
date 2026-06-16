BEGIN TRANSACTION;  
	ALTER TABLE [KPONotificationsLog] ADD [MapID] bigint NULL;
	ALTER TABLE [KPONotificationsLog] ADD [StepID] int NULL;
COMMIT;