IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_Parameters') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [RP_Parameters](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ReportId] [int] NOT NULL,
	[Title] [nvarchar](255) NOT NULL,
	[DataType] [nvarchar](10) NOT NULL,
	[SQLTag] [nvarchar](10) NOT NULL,
	[OrderNumber] [int] NOT NULL,
	[SQLDataList] [ntext] NULL,
 CONSTRAINT [PK_RP_Parameters] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
))
')
END