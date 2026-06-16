begin transaction;

-- Create KPO_Marketing_MFP_CompanySub tables
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_MFP_CompanySub]') AND type in (N'U'))
drop table KPO_Marketing_MFP_CompanySub;

IF OBJECT_ID(N'KPO_Marketing_MFP_CompanySub','U') IS NULL
begin
	CREATE TABLE [dbo].[KPO_Marketing_MFP_CompanySub](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_CompanyNameEng] [nvarchar](500) NOT NULL,
	[Attr_CompanyNameRus] [nvarchar](500) NOT NULL,
	[Attr_ContractId] [nvarchar](500) NOT NULL,
	[Attr_ContractDate] [date] NOT NULL,
	[showInAttr] [int] NULL,
	[showInSearch] [int] NULL,
	CONSTRAINT [PK_KPO_Marketing_MFP_CompanySub] PRIMARY KEY CLUSTERED 
	(
	[Attr_RecordID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	ALTER TABLE [dbo].[KPO_Marketing_MFP_CompanySub] ADD  DEFAULT ((1)) FOR [showInAttr]

	ALTER TABLE [dbo].[KPO_Marketing_MFP_CompanySub] ADD  DEFAULT ((1)) FOR [showInSearch]
end

commit transaction;



			

