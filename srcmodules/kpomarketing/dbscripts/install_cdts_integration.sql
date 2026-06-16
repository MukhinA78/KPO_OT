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