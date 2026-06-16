IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPOEDPM_test' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPOEDPM_test(
		ID bigint IDENTITY,
		NodeID bigint not null,
		Settings nvarchar( max ) null
	)
	ON [PRIMARY]'
	)
END