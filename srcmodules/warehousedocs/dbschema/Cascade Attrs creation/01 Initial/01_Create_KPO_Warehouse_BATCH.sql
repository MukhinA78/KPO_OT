IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Warehouse_BATCH') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_Warehouse_BATCH](
		[Attr_RecordID] [numeric]( 10, 0 ) IDENTITY( 1, 1 ) NOT NULL,
		[Attr_COCNum] [nvarchar]( 30 ) NULL,
		[Attr_PONum] [nvarchar]( 20 ) NULL,
		[Attr_Batch] [nvarchar]( 10 ) NULL,
		[Attr_POLineNum] int NULL,
		[Attr_HeatNum] [nvarchar]( 30 ) NULL,
		[Attr_SerialNum] [nvarchar]( 20 ) NULL,
		[Attr_DeliveryNote] [nvarchar]( 30 ) NULL,
		[Attr_ShipInvoice] [nvarchar]( 30 ) NULL,
		[Attr_CertAvail] [nvarchar]( 30 ) NULL,
		[Attr_OrderNum] [nvarchar]( 30 ) NULL,
		[Attr_ItemNum] [nvarchar]( 30 ) NULL,
		[Attr_StorageLocation] [nvarchar]( 10 ) NULL,
		[showInAttr] [bit] default( 1 ),
		[showInSearch] [bit] default( 1 )
		CONSTRAINT [PK_KPO_Warehouse_BATCH] PRIMARY KEY ( [Attr_RecordID] ASC )
	)
	')
END

GO