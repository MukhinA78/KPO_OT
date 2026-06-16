IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DictsRecordsRights') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_DictsRecordsRights](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[DictionaryID] [bigint] NOT NULL,
	[RecordID] [bigint] NOT NULL,
	[RoleID] [bigint] NOT NULL,
	[RoleName] [nvarchar](max) NULL,
	[RoleType] [int] NOT NULL
) ON [PRIMARY]')
END