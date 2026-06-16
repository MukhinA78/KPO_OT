
/****** Object:  Table [dbo].[KPO_Warehouse_PO_LINES_Cascade]    Script Date: 20/01/2023 17:15:24 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[KPO_Warehouse_PO_LINES_Cascade](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_PONum] [nvarchar](25) NULL,
	[Attr_POLineNum] [int] NULL,
	[Attr_ItemNum] [nvarchar](2000) NULL,
	[Attr_ItemDescription] [nvarchar](max) NULL,
	[Attr_OrdUnit] [nvarchar](10) NULL,
	[Attr_OrdQty] [int] NULL,
	[Attr_COCNum] [nvarchar](10) NULL,
	[showInAttr] [int] NULL,
	[showInSearch] [int] NULL,
 CONSTRAINT [PK_KPO_Warehouse_PO_LINES_Cascade] PRIMARY KEY CLUSTERED 
(
	[Attr_RecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[KPO_Warehouse_PO_LINES_Cascade] ADD  DEFAULT ((1)) FOR [showInAttr]
GO

ALTER TABLE [dbo].[KPO_Warehouse_PO_LINES_Cascade] ADD  DEFAULT ((1)) FOR [showInSearch]
GO


