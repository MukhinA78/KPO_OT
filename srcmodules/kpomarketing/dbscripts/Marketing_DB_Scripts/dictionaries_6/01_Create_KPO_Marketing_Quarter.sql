begin transaction;

-- Create KPO_Marketing_Quarter tables
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_Quarter]') AND type in (N'U'))
drop table KPO_Marketing_Quarter;

IF OBJECT_ID(N'KPO_Marketing_Quarter','U') IS NULL
begin
	CREATE TABLE [dbo].[KPO_Marketing_Quarter](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_QuarterEng] [nvarchar](10) NOT NULL,
	[Attr_QuarterRus] [nvarchar](10) NOT NULL,
	[showInAttr] [int] NULL,
	[showInSearch] [int] NULL,
	CONSTRAINT [PK_KPO_Marketing_Quarter] PRIMARY KEY CLUSTERED 
	(
	[Attr_RecordID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	ALTER TABLE [dbo].[KPO_Marketing_Quarter] ADD  DEFAULT ((1)) FOR [showInAttr]

	ALTER TABLE [dbo].[KPO_Marketing_Quarter] ADD  DEFAULT ((1)) FOR [showInSearch]
end

commit transaction;


			

