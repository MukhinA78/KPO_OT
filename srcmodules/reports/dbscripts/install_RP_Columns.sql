IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_Columns') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [RP_Columns](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ReportId] [int] NOT NULL,
	[DataField] [nvarchar](50) NOT NULL,
	[Title] [nvarchar](255) NOT NULL,
	[Aggregate] [nvarchar](10) NULL,
	[FooterTemplate] [ntext] NULL,
	[GroupFooterTemplate] [ntext] NULL,
	[GroupHeaderTemplate] [ntext] NULL,
	[MergeColumnTitle] [nvarchar](255) NULL,
	[DataType] [nvarchar](10) NOT NULL,
	[Template] [ntext] NULL,
	[OrderNumber] [int] NOT NULL,
	[ColumnWidth] [int] NULL,
 CONSTRAINT [PK_RP_Columns] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
))
')
END