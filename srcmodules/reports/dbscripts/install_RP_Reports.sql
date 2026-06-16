IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_Reports') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [RP_Reports](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Title] [nvarchar](255) NOT NULL,
	[SQLQuery] [ntext] NOT NULL,
	[ExcelExport] [bit] NOT NULL,
	[PDFExport] [bit] NOT NULL,
	[PageSize] [int] NOT NULL,
	[AccessAll] [bit] NOT NULL,
	[RowTemplate] [ntext] NULL,
 CONSTRAINT [PK_RP_Reports] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
))
')
END