

/****** Object:  Table [dbo].[KPO_Warehouse_Contracts]    Script Date: 20/01/2023 17:15:04 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[KPO_Warehouse_Contracts](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Description] [nvarchar](max) NULL,
	[Attr_COCPrefix] [nvarchar](10) NULL,
	[Attr_COCNum] [nvarchar](25) NULL,
	[Attr_Prefix] [nvarchar](10) NULL,
	[Attr_PONum] [nvarchar](25) NULL,
	[Attr_VendorNum] [nvarchar](25) NULL,
	[Attr_VendorName] [nvarchar](max) NULL,
	[Attr_Department] [nvarchar](25) NULL,
	[Attr_FinNum] as (trim(case when isnull(Attr_COCPrefix,'')<>'' then Attr_COCPrefix + '/' else '' end + isnull(Attr_COCNum,'') + ' ' +  Attr_Prefix + '/' + Attr_PONum) ),
	[showInAttr] [int] NULL,
	[showInSearch] [int] NULL,
 CONSTRAINT [PK_KPO_Warehouse_Contracts] PRIMARY KEY CLUSTERED 
(
	[Attr_RecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[KPO_Warehouse_Contracts] ADD  DEFAULT ((1)) FOR [showInAttr]
GO

ALTER TABLE [dbo].[KPO_Warehouse_Contracts] ADD  DEFAULT ((1)) FOR [showInSearch]
GO


