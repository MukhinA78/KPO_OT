IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDStatesUpdateProcurtmentContractsProfile') AND type = 'U')
BEGIN
	EXEC( 
	'CREATE TABLE [PAWDStatesUpdateProcurtmentContractsProfile](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[BWSID] [bigint] NOT NULL,
	[BWSName] [nvarchar]( max ) NULL,
	[ChildID] [bigint] NOT NULL,
	[ChildName] [nvarchar]( max ) NULL,
	[ChildrenState] [bit] NOT NULL,
	[FullState] [bit] NOT NULL,
	[ExistChangeAttr] [bit] NULL,
	[ChangedAttrName] [nvarchar]( max ) NOT NULL,
	[ChangedAttrValue] [nvarchar]( max ) NULL,
	[CountAgentIter] [int] NOT NULL DEFAULT(0),
	[LogDate] [datetime] NOT NULL DEFAULT( GETDATE() )
)')
END