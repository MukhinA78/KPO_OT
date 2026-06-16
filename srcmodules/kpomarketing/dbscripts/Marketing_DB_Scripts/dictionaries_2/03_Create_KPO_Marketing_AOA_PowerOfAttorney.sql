begin transaction;
-- Create Marketing_AOA_PowerOfAttorney tables
--IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_AOA_PowerOfAttorney]') AND type in (N'U'))
drop table KPO_Marketing_AOA_PowerOfAttorney;

CREATE TABLE [dbo].[KPO_Marketing_AOA_PowerOfAttorney](
[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
[Attr_PositionFrom] [nvarchar](252) NOT NULL,
[Attr_SellerNameEng] [nvarchar](252) NOT NULL,
[Attr_SellerNameRus] [nvarchar](252) NOT NULL,
[Attr_SellerNameFrom] [nvarchar](252) NOT NULL,
[Attr_Position] [nvarchar](252) NOT NULL,
[Attr_PositionRus] [nvarchar](252) NOT NULL,
[Attr_AttorneyDate] [date] NOT NULL,
[showInAttr] [int] NULL,
[showInSearch] [int] NULL,
CONSTRAINT [PK_KPO_Marketing_AOA_PowerOfAttorney] PRIMARY KEY CLUSTERED 
(
[Attr_RecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[KPO_Marketing_AOA_PowerOfAttorney] ADD  DEFAULT ((1)) FOR [showInAttr]

ALTER TABLE [dbo].[KPO_Marketing_AOA_PowerOfAttorney] ADD  DEFAULT ((1)) FOR [showInSearch]

commit transaction;
