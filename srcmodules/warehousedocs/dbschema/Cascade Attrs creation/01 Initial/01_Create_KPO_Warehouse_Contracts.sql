IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Warehouse_Contracts') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_Warehouse_Contracts](
		[Attr_RecordID] [numeric]( 10, 0 ) IDENTITY( 1, 1 ) NOT NULL,
		[Attr_Description] [nvarchar]( max ) NULL,
		[Attr_COCNum] [nvarchar]( 25 ) NULL,
		[Attr_Prefix] [nvarchar]( 10 ) NULL,
		[Attr_PONum] [nvarchar]( 25 ) NULL,
		[Attr_VendorNum] [nvarchar]( 25 ) NULL,
		[Attr_VendorName] [nvarchar]( max ) NULL,
		[Attr_Department] [nvarchar]( 25 ) NULL,
		[showInAttr] [bit] default(1) , 
		[showInSearch] [bit] default(1)
		CONSTRAINT [PK_KPO_Warehouse_Contracts] PRIMARY KEY ( [Attr_RecordID] ASC )
	)
	')
END

GO