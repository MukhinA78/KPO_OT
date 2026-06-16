-- Create KPO_Marketing_AOA_ContractorSigner tables

CREATE TABLE [dbo].[KPO_Marketing_AOA_ContractorSigner](
[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
[Attr_RecordName] [nvarchar](500) NOT NULL,
[Attr_ContractorID]  [nvarchar](20) NOT NULL,
[Attr_ContractorRepresenterEng] [nvarchar](500) NOT NULL,
[Attr_ContractorRepresenterRus] [nvarchar](500) NOT NULL,
[Attr_PositionContrRepresenterEng] [nvarchar](500) NOT NULL,
[Attr_PositionContrRepresenterRus] [nvarchar](500) NOT NULL,
[Attr_BuyerNameRus] [nvarchar](500) NOT NULL,
[Attr_DocumentEng] [nvarchar](500) NOT NULL,
[Attr_DocumentRus] [nvarchar](500) NOT NULL,
[Attr_Default] [int] NULL,
[showInAttr] [int] NULL,
[showInSearch] [int] NULL,
CONSTRAINT [PK_KPO_Marketing_AOA_ContractorSigner] PRIMARY KEY CLUSTERED 
(
[Attr_RecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[KPO_Marketing_AOA_ContractorSigner] ADD  DEFAULT ((1)) FOR [showInAttr]


