IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PATCH_OpenLinks') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PATCH_OpenLinks (
		  DataID bigint NOT NULL,
		  SubTypes nvarchar(248) NOT NULL DEFAULT (''{}''),
		  cmdtype nvarchar(50) NULL,
		  signature nvarchar(50) NOT NULL,
		  cascading int NOT NULL,
		  CONSTRAINT PK_KPO_PATCH_OpenLinks_DataID PRIMARY KEY CLUSTERED (DataID)
		)
		ON [PRIMARY]'
	)
END