IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_PurchaseOrders') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_PurchaseOrders](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Code] [nvarchar](12) NOT NULL,
	[Attr_Contractor] [nvarchar](100) NOT NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	
	CONSTRAINT [PK_EDPM_PurchaseOrders] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO
