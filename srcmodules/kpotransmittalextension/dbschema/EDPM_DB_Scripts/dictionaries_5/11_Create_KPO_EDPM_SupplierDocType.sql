CREATE TABLE [dbo].[KPO_EDPM_SupplierDocType](
[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
[Attr_NameENG] [nvarchar](100) NOT NULL,
[Attr_NameRU]  [nvarchar](100) NOT NULL,
[showInAttr] [int] NULL,
[showInSearch] [int] NULL,
CONSTRAINT [PK_KPO_EDPM_SupplierDocType] PRIMARY KEY CLUSTERED 
(
[Attr_RecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[KPO_EDPM_SupplierDocType] ADD  DEFAULT ((1)) FOR [showInAttr]


