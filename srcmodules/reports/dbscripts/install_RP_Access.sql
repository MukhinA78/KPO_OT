IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_Access') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [RP_Access](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ReportId] [int] NOT NULL,
	[UserOrGroupId] [int] NOT NULL,
	CONSTRAINT [PK_RP_Access1] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
))
')
END