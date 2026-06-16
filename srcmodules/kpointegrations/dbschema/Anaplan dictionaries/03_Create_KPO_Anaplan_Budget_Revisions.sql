IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Anaplan_Budget_Revisions') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_Anaplan_Budget_Revisions](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Budget_Revision] [nvarchar](300) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT [PK_KPO_Anaplan_Budget_Revisions] PRIMARY KEY ([Attr_RecordID] ASC))
	')
END

GO