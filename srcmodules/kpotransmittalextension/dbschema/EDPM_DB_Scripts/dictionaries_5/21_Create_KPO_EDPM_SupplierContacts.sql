CREATE TABLE [dbo].[KPO_EDPM_SupplierContacts](
[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
[Attr_Description] [int] NULL,
[Attr_Description_DisplayAttrValue] [nvarchar](256) NULL,
[Attr_Contact] [int] NULL,
[Attr_Contact_DisplayAttrValue] [nvarchar](256) NULL,
[showInAttr] [int] NULL,
[showInSearch] [int] NULL,
CONSTRAINT [PK_KPO_EDPM_SupplierContacts] PRIMARY KEY CLUSTERED 
(
[Attr_RecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[KPO_EDPM_SupplierContacts] ADD  DEFAULT ((1)) FOR [showInAttr]


