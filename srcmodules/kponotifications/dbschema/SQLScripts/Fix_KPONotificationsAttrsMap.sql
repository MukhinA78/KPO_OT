
BEGIN TRANSACTION;
	IF COL_LENGTH(OBJECT_ID('KPONotificationsAttrsMap','U'),'MapID') IS NULL
	BEGIN
		ALTER TABLE [KPONotificationsAttrsMap] ADD [MapID] [bigint] NULL
	END
	ALTER TABLE [KPONotificationsAttrsMap] DROP CONSTRAINT [DF__KPONotifi__Aliac__6EC13C93]
	ALTER TABLE [KPONotificationsAttrsMap] DROP CONSTRAINT [KPONAM_Unique_Key_NickCatAttr]
	ALTER TABLE [KPONotificationsAttrsMap] DROP CONSTRAINT [KPONAM_Unique_Key_NickName]
	ALTER TABLE [KPONotificationsAttrsMap] ALTER COLUMN [CatID] bigint;
	ALTER TABLE [KPONotificationsAttrsMap] ADD CONSTRAINT KPONAM_UniqueKeyNickName UNIQUE( NickName );
	ALTER TABLE [KPONotificationsAttrsMap] ADD CONSTRAINT KPONAM_UniqueKeyNickCatAttr UNIQUE( MapID, CatID, AttrID, NickName );
	ALTER TABLE [KPONotificationsAttrsMap] ADD  DEFAULT(N'attribute') FOR [AliaceType]
COMMIT;