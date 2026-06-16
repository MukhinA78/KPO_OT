IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_WFHistory') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_WFHistory(
		ID bigint IDENTITY,
		NodeID bigint not null,
		WorkID bigint not null,
		ContractNumber nvarchar( 50 ) default null,
		InitiatorID bigint not null,
		InitionDate datetime DEFAULT( getdate() ),
		ComletionDate datetime DEFAULT null
	)
	ON [PRIMARY]'
	)
END