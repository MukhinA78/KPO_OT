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
	TEXTIMAGE_ON [PRIMARY]'
	)
END