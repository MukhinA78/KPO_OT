begin transaction;

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_DDM_DisciplineProjects]') AND type in(N'U') )
drop table KPO_DDM_DisciplineProjects;

CREATE TABLE [dbo].[KPO_DDM_DisciplineProjects](		
	[ID] [numeric](10,0) IDENTITY(1,1) NOT NULL,
	[DisciplineID] [int] NOT NULL,
	[ProjectID] [int] NOT NULL
)
ON [PRIMARY]
GO
commit transaction;