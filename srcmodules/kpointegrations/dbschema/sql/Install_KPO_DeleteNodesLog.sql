IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DeleteNodesLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_DeleteNodesLog](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID]  [bigint] NOT NULL,
	[NodeName] [nvarchar]( max ) NOT NULL,
	[ParentID] [bigint] NULL,
	[VolumeID] [bigint] NULL,
	[UserID] [bigint] NOT NULL,
	[UserName] [nvarchar]( 250 ) NULL,
	[RemoteAddress] [nvarchar]( 100 ) NOT NULL,
	[RemoteHost] [nvarchar]( 100 ) NOT NULL,
	[toResycleTime][datetime] NULL,
	[fromResycleTime][datetime] NULL
)')
END