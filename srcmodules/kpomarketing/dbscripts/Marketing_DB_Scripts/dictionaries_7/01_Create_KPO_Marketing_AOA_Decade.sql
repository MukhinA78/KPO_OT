begin transaction;

-- Create KPO_Marketing_AOA_Decade tables
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_AOA_Decade]') AND type in (N'U'))
drop table KPO_Marketing_AOA_Decade;

IF OBJECT_ID(N'KPO_Marketing_AOA_Decade','U') IS NULL
begin
	CREATE TABLE [dbo].[KPO_Marketing_AOA_Decade](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_DecadeName] [nvarchar](50) NOT NULL,
	[Attr_DecadeValue] [nvarchar](50) NOT NULL,
	[Attr_DecadeValueEng] [nvarchar](50) NOT NULL,
	[showInAttr] [int] NULL,
	[showInSearch] [int] NULL,
	CONSTRAINT [PK_KPO_Marketing_AOA_Decade] PRIMARY KEY CLUSTERED 
	(
	[Attr_RecordID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	ALTER TABLE [dbo].[KPO_Marketing_AOA_Decade] ADD  DEFAULT ((1)) FOR [showInAttr]

	ALTER TABLE [dbo].[KPO_Marketing_AOA_Decade] ADD  DEFAULT ((1)) FOR [showInSearch]
end

commit transaction;


			

