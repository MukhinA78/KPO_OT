IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('CDTS_Integration') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [CDTS_Integration](
		[Id] [int] IDENTITY NOT NULL CONSTRAINT [PK_CDTS_Integration] PRIMARY KEY,
		[CDTS_Id] [int] NOT NULL,
		[ActionDate][datetime] NOT NULL,
		[CreateDate][datetime] NOT NULL, 
		[UpdateDate][datetime] NOT NULL, 
		[ModifyType] [nvarchar]( 100 ) NOT NULL,
		[Type] [nvarchar]( 100 ) NOT NULL,
		[Tenant] [nvarchar]( 100 ) NOT NULL,
		[IsDone] [bit] NOT NULL DEFAULT 0,
		[ErrorMessage] [nvarchar]( 255 ) NULL,
		[NotUpdatedFieldsJson] [nvarchar]( max ) NULL,
		[IsSkipped] [bit] NOT NULL DEFAULT 0
		);
	')
END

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
