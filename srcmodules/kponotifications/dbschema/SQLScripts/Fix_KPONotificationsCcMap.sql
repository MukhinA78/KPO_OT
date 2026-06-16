BEGIN TRANSACTION;
	ALTER TABLE [KPONotificationsCcMap] ALTER COLUMN [CatID] bigint null;
	ALTER TABLE [KPONotificationsCcMap] ALTER COLUMN [UserID] bigint null;
	ALTER TABLE [KPONotificationsCcMap] ALTER COLUMN [GroupID] bigint null;
	ALTER TABLE [KPONotificationsCcMap] ALTER COLUMN [AttrSource] [nvarchar]( 30 ) NULL;
	ALTER TABLE [KPONotificationsCcMap] ADD  [MapID] bigint null;
	ALTER TABLE [KPONotificationsCcMap] ADD [StepID] int null;
COMMIT; 