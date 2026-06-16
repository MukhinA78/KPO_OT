IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('CDTS_Node_Relations') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [CDTS_Node_Relations](		
		[CDTS_Id] [int] NOT NULL,
		[NodeId] [int] NULL,
		[Tenant] [nvarchar]( 100 ) NOT NULL,		
		[Type] [nvarchar]( 100 ) NOT NULL,
		CONSTRAINT [PK_CDTS_Node_Relations] PRIMARY KEY CLUSTERED 
		(
			[CDTS_Id], [Tenant], [Type]
		));
	 CREATE NONCLUSTERED INDEX IX_NodeId ON [CDTS_Node_Relations] (NodeId);
	')
END
