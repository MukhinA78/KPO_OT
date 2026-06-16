IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DictsFilters') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_DictsFilters](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[SecondaryDictID] [bigint] NOT NULL,
	[SecondaryAttributeID] [bigint] NOT NULL,
	[Condition] [nvarchar](20) NOT NULL,
	[PrimaryDictID] [bigint] NOT NULL,
	[PrimaryAttributeID] [bigint] NOT NULL,
	[AndOr] [nvarchar](5) NULL,
	[Order] [int] NOT NULL
	) 
	CREATE NONCLUSTERED INDEX [KPO_DictsFilters_Index1] ON [KPO_DictsFilters]
	(
		[PrimaryDictID] ASC,
		[PrimaryAttributeID] ASC
	)
	WITH ( PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON )
	CREATE NONCLUSTERED INDEX [KPO_DictsFilters_Index2] ON [KPO_DictsFilters]
	(
		[SecondaryDictID] ASC,
		[SecondaryAttributeID] ASC
	)
	WITH ( PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
	)
	ON [PRIMARY]
')
END