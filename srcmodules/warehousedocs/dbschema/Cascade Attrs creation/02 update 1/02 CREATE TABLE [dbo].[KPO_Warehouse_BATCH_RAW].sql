/****** Object:  Table [dbo].[KPO_Warehouse_BATCH_RAW]    Script Date: 20/01/2023 17:13:33 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[KPO_Warehouse_BATCH_RAW](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_COCNum] [nvarchar](30) NULL,
	[Attr_PONum] [nvarchar](20) NULL,
	[Attr_Batch] [nvarchar](10) NULL,
	[Attr_POLineNum] [int] NULL,
	[Attr_HeatNum] [nvarchar](30) NULL,
	[Attr_SerialNum] [nvarchar](20) NULL,
	[Attr_MatDocNum] [nvarchar](30) NULL,
	[Attr_DeliveryNote] [nvarchar](30) NULL,
	[Attr_ShipInvoice] [nvarchar](30) NULL,
	[Attr_CertAvail] [nvarchar](30) NULL,
	[Attr_OrderNum] [nvarchar](30) NULL,
	[Attr_ItemNum] [nvarchar](30) NULL,
	[Attr_StorageLocation] [nvarchar](10) NULL,
	[showInAttr] [int] NULL,
	[showInSearch] [int] NULL,
 CONSTRAINT [PK_KPO_Warehouse_BATCH_RAW] PRIMARY KEY CLUSTERED 
(
	[Attr_RecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[KPO_Warehouse_BATCH_RAW] ADD  DEFAULT ((1)) FOR [showInAttr]
GO

ALTER TABLE [dbo].[KPO_Warehouse_BATCH_RAW] ADD  DEFAULT ((1)) FOR [showInSearch]
GO


