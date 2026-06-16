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