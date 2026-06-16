IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('regNumBlock') AND type = 'U')
BEGIN
	EXEC( 
	'CREATE TABLE [regNumBlock](
	[DateTime] [datetime] NOT NULL
	);
	INSERT INTO [regNumBlock]([DateTime]) values(SYSDATETIMEOFFSET());'
	)
END