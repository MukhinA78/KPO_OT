CREATE TABLE KPO_FIN_ParsePDFInvoces (
  ID bigint IDENTITY,
  sessionID uniqueidentifier NOT NULL,
  status int NOT NULL DEFAULT (0),
  statusText nvarchar(248) NULL DEFAULT ('Processing...'),
  srcID bigint NULL,
  uploadDate datetime NULL DEFAULT (getdate()),
  parsedDate datetime NULL,
  completeDate datetime NULL,
  dataIDs nvarchar(max) NULL,
  CONSTRAINT PK_KPO_FIN_ParsePDFInvoces_ID PRIMARY KEY CLUSTERED (ID),
  CONSTRAINT KEY_KPO_FIN_ParsePDFInvoces_sessionID UNIQUE (sessionID)
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO