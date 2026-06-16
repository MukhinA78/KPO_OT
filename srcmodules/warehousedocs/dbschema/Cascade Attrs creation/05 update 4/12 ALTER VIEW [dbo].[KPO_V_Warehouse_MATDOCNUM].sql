ALTER VIEW [dbo].[KPO_V_Warehouse_MATDOCNUM] AS
		with T
		as (
		select 
			bat.[Attr_RecordID],
			bat.[Attr_PONum],
			bat.[Attr_MatDocNum]
		from dbo.[KPO_Warehouse_BATCH] bat 
		where isnull([Attr_MatDocNum], N'')<>N'')

		select 
			min(bat.[Attr_RecordID]) [Attr_RecordID]
			,bat.[Attr_PONum]
			,bat.[Attr_MatDocNum]
			,1 [showInAttr]
			,1 [showInSearch]
		from T bat 
		group by [Attr_PONum], [Attr_MatDocNum]



GO


