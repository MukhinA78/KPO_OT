	ALTER VIEW [dbo].[KPO_V_Warehouse_DELIVERY_NOTE] AS
		with T
		as (
		select 
			bat.[Attr_RecordID],
			bat.[Attr_PONum],
			bat.[Attr_DeliveryNote]
		from dbo.[KPO_Warehouse_BATCH] bat 
		where isnull(Attr_DeliveryNote, N'')<>N'')

		select 
			min(bat.[Attr_RecordID]) [Attr_RecordID]
			,bat.[Attr_PONum]
			,bat.[Attr_DeliveryNote]
			,1 [showInAttr]
			,1 [showInSearch]
		from T bat 
		group by [Attr_PONum], [Attr_DeliveryNote]
GO


