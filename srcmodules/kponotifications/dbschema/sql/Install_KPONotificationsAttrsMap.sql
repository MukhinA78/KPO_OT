IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsAttrsMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsAttrsMap](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NickName] [nvarchar]( 100 ) NOT NULL,
	[MapID] [bigint] NULL,
	[CatID] [bigint] NULL,
	[AttrID] [int] NULL,
	[AttrType] [int] NULL,
	[AliaceType] [nvarchar]( 100 ) NOT NULL DEFAULT(N''attribute''),
	[ServiceID] [int] NULL,
	CONSTRAINT KPONAM_UniqueKeyNickName UNIQUE( NickName ),
	CONSTRAINT KPONAM_UniqueKeyNickCatAttr UNIQUE( MapID, CatID, AttrID, NickName )
)')
END