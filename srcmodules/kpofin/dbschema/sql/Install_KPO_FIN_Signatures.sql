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