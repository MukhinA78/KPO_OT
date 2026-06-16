IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_UMDelegates') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_UMDelegates(
		ID bigint IDENTITY,
		FBNodeID bigint not null,
		UMID bigint not null,
		DeputyID bigint not null,
		DelegateFrom datetime DEFAULT null,
		DelegateTo datetime DEFAULT null
	)
	ON [PRIMARY]'
	)
END