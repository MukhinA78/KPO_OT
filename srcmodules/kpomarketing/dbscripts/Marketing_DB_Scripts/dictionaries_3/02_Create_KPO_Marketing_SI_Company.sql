-- Create KPO_Marketing_SI_Company tables
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_SI_Company]') AND type in (N'U'))
drop table KPO_Marketing_SI_Company;

begin
    CREATE TABLE [dbo].[KPO_Marketing_SI_Company](
    [Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
    [Attr_CompanyNameEng] [nvarchar](500) NOT NULL,
    [Attr_ContractNameEng] [nvarchar](500) NOT NULL,
    [Attr_Direction] [nvarchar](200) NOT NULL,
    [showInAttr] [int] NULL,
    [showInSearch] [int] NULL,
    CONSTRAINT [PK_KPO_Marketing_SI_Company] PRIMARY KEY CLUSTERED 
    (
    [Attr_RecordID] ASC
    )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
    ) ON [PRIMARY]

    ALTER TABLE [dbo].[KPO_Marketing_SI_Company] ADD  DEFAULT ((1)) FOR [showInAttr]

    ALTER TABLE [dbo].[KPO_Marketing_SI_Company] ADD  DEFAULT ((1)) FOR [showInSearch]
end
