begin transaction;

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_DDM_Documents]') AND type in(N'U') )
drop table KPO_DDM_Documents;

CREATE TABLE [dbo].[KPO_DDM_Documents](		
	[ID] [numeric](10,0) IDENTITY(1,1) NOT NULL,
	[DDMID] [int] NOT NULL,
	[DocumentNumber] [nvarchar](255) NOT NULL,
	[Title] [nvarchar](255) NULL,
	[KPODocumentNumber] [nvarchar](255) NULL,
	[Discipline] [nvarchar](255) NULL,
	[BookSequenceNumber] [int] NULL,
	[ParentBookDocNum] [nvarchar](255) NULL,
	[DocumentStatus] [int] NULL,
	[DocMetaData] [nvarchar](max) NULL,
	CONSTRAINT [PK_KPO_DDM_Documents] PRIMARY KEY CLUSTERED(ID)
)
ON [PRIMARY]
GO
commit transaction;