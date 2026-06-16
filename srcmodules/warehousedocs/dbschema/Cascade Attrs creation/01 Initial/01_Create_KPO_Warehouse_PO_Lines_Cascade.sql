IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Warehouse_PO_LINES_Cascade') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_Warehouse_PO_LINES_Cascade](
		[Attr_RecordID] [numeric]( 10, 0 ) IDENTITY( 1, 1 ) NOT NULL,
		[Attr_PONum] [nvarchar]( 25 ) NULL,
		[Attr_POLineNum] int NULL,
		[Attr_ItemNum] [nvarchar]( 2000 ) NULL,
		[Attr_ItemDescription] [nvarchar]( max ) NULL,
		[Attr_OrdUnit] [nvarchar]( 10 ) NULL,
		[Attr_OrdQty] int NULL,
		[Attr_COCNum] [nvarchar]( 10 ) NULL,
		[showInAttr] [bit] default( 1 ), 
		[showInSearch] [bit] default( 1 )
		CONSTRAINT [PK_KPO_Warehouse_PO_LINES_Cascade] PRIMARY KEY ( [Attr_RecordID] ASC )
	)
	')
END

GO