IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SysNameBlock') AND type = 'U')
BEGIN
	EXEC( 
	'CREATE TABLE [KPO_SysNameBlock](
	[DateTime] [datetime] NOT NULL
	);
	INSERT INTO [KPO_SysNameBlock]([DateTime]) values(SYSDATETIMEOFFSET());'
	)
END