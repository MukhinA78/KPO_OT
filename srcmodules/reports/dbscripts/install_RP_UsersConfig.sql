IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_UsersConfig') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [RP_UsersConfig](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UserId] [int] NOT NULL,
	[ReportId] [int] NOT NULL,
	[ConfigName] [nvarchar](250) NOT NULL,
	[Config] [nvarchar](max) NOT NULL,
	CONSTRAINT [PK_RP_UsersConfig] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
))
')
END