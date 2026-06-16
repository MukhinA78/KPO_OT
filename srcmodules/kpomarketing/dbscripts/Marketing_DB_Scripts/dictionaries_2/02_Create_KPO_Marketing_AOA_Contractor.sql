begin transaction;
-- Create Marketing_AOA_Contractor tables
--IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_AOA_Contractor]') AND type in (N'U'))
drop table KPO_Marketing_AOA_Contractor;

CREATE TABLE [dbo].[KPO_Marketing_AOA_Contractor](
[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
[Attr_ContractorNameEng] [nvarchar](500) NOT NULL,
[Attr_ContractorNameRus] [nvarchar](500) NOT NULL,
[Attr_ContractorAdresse] [nvarchar](500) NOT NULL,
[Attr_ContractorID]  [nvarchar](20) NOT NULL,
[Attr_ContractorRepresenterEng] [nvarchar](500) NOT NULL,
[Attr_ContractorRepresenterRus] [nvarchar](500) NOT NULL,
[Attr_PositionContrRepresenterEng] [nvarchar](500) NOT NULL,
[Attr_PositionContrRepresenterRus] [nvarchar](500) NOT NULL,
[Attr_BuyerNameRus] [nvarchar](500) NOT NULL,
[showInAttr] [int] NULL,
[showInSearch] [int] NULL,
CONSTRAINT [PK_KPO_Marketing_AOA_Contractor] PRIMARY KEY CLUSTERED 
(
[Attr_RecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[KPO_Marketing_AOA_Contractor] ADD  DEFAULT ((1)) FOR [showInAttr]

commit transaction;

