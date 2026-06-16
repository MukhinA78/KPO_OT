IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_JOC_Users_Proxy') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_JOC_Users_Proxy](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[userID] [int] NOT NULL,
	[ProxyUserID] [int] NOT NULL,
	[WFMapID] [bigint] NOT NULL,
	[userName] [nvarchar](max) NOT NULL,
	[before] [date] NULL
) ON [PRIMARY]')
END