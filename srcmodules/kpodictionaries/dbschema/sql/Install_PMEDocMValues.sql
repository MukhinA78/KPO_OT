IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValues') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocMValues](
	 [Value] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	 [Field] [int] NOT NULL
	) ON [PRIMARY]')
END