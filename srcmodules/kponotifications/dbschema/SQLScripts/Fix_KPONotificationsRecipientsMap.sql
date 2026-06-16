BEGIN TRANSACTION;
	ALTER TABLE [KPONotificationsRecipientsMap] ALTER COLUMN [CatID] bigint null;
	ALTER TABLE [KPONotificationsRecipientsMap] ALTER COLUMN [UserID] bigint null;
	ALTER TABLE [KPONotificationsRecipientsMap] ALTER COLUMN [GroupID] bigint null;
	ALTER TABLE [KPONotificationsRecipientsMap] ALTER COLUMN [AttrSource] [nvarchar]( 30 ) NULL;
	ALTER TABLE [KPONotificationsRecipientsMap] ADD  [MapID] bigint null;
	ALTER TABLE [KPONotificationsRecipientsMap] ADD [StepID] int null;
COMMIT;