begin transaction;

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_DDM_DisciplineProjectUsers]') AND type in(N'U') )
drop table KPO_DDM_DisciplineProjectUsers;

CREATE TABLE [dbo].[KPO_DDM_DisciplineProjectUsers](		
	[ID] [numeric](10,0) IDENTITY(1,1) NOT NULL,
	[DisciplineProject] [int] NOT NULL,
	[UserID] [int] NOT NULL,
)
ON [PRIMARY]
GO
commit transaction;