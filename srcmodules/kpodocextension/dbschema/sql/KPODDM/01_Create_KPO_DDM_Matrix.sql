begin transaction;

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_DDM_Matrix]') AND type in (N'U') )
drop table KPO_DDM_Matrix;

CREATE TABLE [dbo].[KPO_DDM_Matrix](		
	[ID] [numeric](10,0) IDENTITY(1,1) NOT NULL,
	[ProjectID] [int] NOT NULL,
	[ContractorID] [int] NOT NULL,
	[ContractID] [int] NOT NULL,
	[Date] [datetime] NOT NULL,		
	[Status] [int] NOT NULL,
	[AuthorID] [int] NOT NULL,
	[UpdateDate] [datetime] NULL,
	CONSTRAINT [PK_DDM_Matrix] PRIMARY KEY CLUSTERED(ID)
) 
ON [PRIMARY]
GO
commit transaction;