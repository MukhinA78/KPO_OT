IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_Invoice_Permissions_Map') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_FIN_Invoice_Permissions_Map (
		[ID] bigint IDENTITY,
		[status] int NOT NULL,
		[logicalParent] nvarchar( 200 ) NOT NULL,
		[sourceType] int NOT NULL,
		[source] int NOT NULL,
		[sourceName] nvarchar( max ) NULL,
		[see] bit NULL,
		[seeContent] bit NULL,
		[edit] bit NULL,
		[add] bit NULL,
		[fullAccess] bit NULL
	)
	ON [PRIMARY]
	TEXTIMAGE_ON [PRIMARY]'
	)
END