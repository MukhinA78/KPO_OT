IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_MDicts_HistValues') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_MDicts_HistValues](
	[ID] [numeric](10, 0)  IDENTITY(1,1) NOT NULL,
	[Value] [bigint] NOT NULL,
	[RecordID] [bigint] NULL
	)
	CREATE UNIQUE CLUSTERED INDEX [KPO_MDicts_HistValues_Index] ON [dbo].[KPO_MDicts_HistValues]
	(
		[Value] ASC,
		[RecordID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	')
END