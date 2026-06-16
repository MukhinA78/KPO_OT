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