IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ScoresHistory') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_ScoresHistory (
		ID bigint IDENTITY,
		UserID bigint not null,
		NodeID bigint not null,
		ItemID int,
		Value int,
		AttachID bigint,
		AttachName nvarchar( 255 ),
		Comments nvarchar( max ),
		Actions nvarchar( max ),
		EditDate datetime DEFAULT( getdate() )
	)
	ON [PRIMARY]'
	)
END