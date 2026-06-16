IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DictsPerm' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_DictsPerm] (
	[ID] [numeric](10, 0) IDENTITY( 1, 1 ) NOT NULL,
	[DictID] [bigint] NOT NULL,
	[GroupID] [bigint] NOT NULL,
	[GroupName] [nvarchar](250) NOT NULL,
	[Mask] [bigint] NOT NULL
) ON [PRIMARY]')
END