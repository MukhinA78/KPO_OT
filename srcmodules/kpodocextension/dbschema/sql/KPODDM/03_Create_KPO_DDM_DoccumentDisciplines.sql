begin transaction;
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_DDM_DocumentDisciplines]') AND type in(N'U') )
drop table KPO_DDM_DocumentDisciplines;

CREATE TABLE [dbo].[KPO_DDM_DocumentDisciplines](		
	[ID] [numeric](10,0) IDENTITY(1,1) NOT NULL,
	[DDMDocumentID] [int] NOT NULL,
	[DisciplineID] [int] NOT NULL,
	[Role] [nvarchar](2) NULL
)
ON [PRIMARY]
commit transaction;