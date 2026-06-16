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