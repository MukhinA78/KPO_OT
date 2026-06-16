IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_InvoiceAndXml') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_FIN_InvoiceAndXml (
		ID bigint IDENTITY,
		registrationNumber nvarchar(50) NOT NULL,
		sessionID bigint NOT NULL DEFAULT (0),
		status int NOT NULL DEFAULT (0),
		errMsg nvarchar(248) NULL DEFAULT (''Uploaded, not processed''),
		invDataID bigint NULL,
		invUploadDate datetime NULL DEFAULT (getdate()),
		xmlDataID bigint NULL,
		xmlUploadDate datetime NULL DEFAULT (getdate()),
		content nvarchar(max) NULL,
		CONSTRAINT PK_KPO_FIN_InvoiceAndXml_ID PRIMARY KEY CLUSTERED (ID),
		CONSTRAINT KEY_KPO_FIN_InvoiceAndXml_registrationNumber UNIQUE (registrationNumber)
	)
	ON [PRIMARY]
	TEXTIMAGE_ON [PRIMARY]
	) ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_Invoice_Permissions_Map') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_FIN_Invoice_Permissions_Map (
		[ID] bigint IDENTITY,
		[status] int NOT NULL,
		[logicalParent] nvarchar( 200 ) NOT NULL,
		[sourceType] int NOT NULL,
		[source] int NOT NULL,
		[UGName] nvarchar(max) NULL,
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

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_Audit') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_FIN_Audit (
		ID bigint IDENTITY,
		DataID bigint,
		NodeName nvarchar(255),
		SubType int,
		EventTypeStr nvarchar(50),
		EventTypeCode int,
		OldValue nvarchar(255),
		NewValue nvarchar(255),
		EventDate datetime NULL DEFAULT (getdate()),
		UserID bigint,
		UserFullName nvarchar(255),
		IsSapEvent bit DEFAULT 0
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_Signatures') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_FIN_Signatures (
		ID int IDENTITY,
		UserID bigint,
		UserName nvarchar(255),
		SignatureImg  nvarchar( max )
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_SentToUserHistory') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_FIN_SentToUserHistory(
		ID int IDENTITY,
		UserID bigint,
		NodeID bigint
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_ContentAudit') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_FIN_ContentAudit (
		ID bigint IDENTITY,
		DataID bigint,
		ParentID bigint,
		NodeName nvarchar(255),
		EventTypeStr nvarchar(50),
		EventTypeCode int,
		EventDate datetime NULL DEFAULT (getdate()),
		UserID bigint,
		UserFullName nvarchar(255)
	)
	ON [PRIMARY]'
	)
END