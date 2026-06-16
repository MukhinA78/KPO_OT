IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEUniqueNickName') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEUniqueNickName](
	[ID] [bigint] IDENTITY(1000,1) NOT NULL,
	[NickName] [bigint] NULL
)')
END