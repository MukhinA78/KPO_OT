begin transaction;

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_DDM_DocumentStatuses]') AND type in(N'U') )
drop table KPO_DDM_DocumentStatuses;

CREATE TABLE [dbo].[KPO_DDM_DocumentStatuses](		
	[Attr_RecordID] [numeric](10,0) IDENTITY(1,1) NOT NULL,
	[Attr_Code] [nvarchar](50) NOT NULL,
	[Attr_Description] [nvarchar](255) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
)
ON [PRIMARY]
GO
commit transaction;
