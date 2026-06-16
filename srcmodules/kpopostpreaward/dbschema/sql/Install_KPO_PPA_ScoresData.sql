IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ScoresData') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_ScoresData (
		ID bigint IDENTITY,
		NodeID bigint not null,
		ItemID int,
		Value int,
		AttachID bigint,
		Comments nvarchar( max ),
		Actions nvarchar( max )
	)
	ON [PRIMARY]'
	)
END