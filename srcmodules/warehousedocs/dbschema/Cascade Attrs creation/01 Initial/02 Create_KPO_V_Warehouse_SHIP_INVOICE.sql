IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_V_Warehouse_SHIP_INVOICE') AND type = 'V' )
BEGIN
	EXEC('
	CREATE VIEW [KPO_V_Warehouse_SHIP_INVOICE] AS
		with T
		as (
		select 
			bat.[Attr_RecordID]
			,bat.[Attr_PONum]
			,bat.[Attr_ShipInvoice]
		from [KPO_Warehouse_BATCH] bat 
		where isnull(bat.[Attr_ShipInvoice], N'''') <>N'''')

		select 
			min(bat.[Attr_RecordID]) [Attr_RecordID]
			,bat.[Attr_PONum]
			,bat.[Attr_ShipInvoice]
			,1 [showInAttr]
			,1 [showInSearch]
		from T bat 
		group by [Attr_PONum], [Attr_ShipInvoice]
	')
END

GO