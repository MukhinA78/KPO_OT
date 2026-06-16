IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_Access') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [RP_Access](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ReportId] [int] NOT NULL,
	[UserOrGroupId] [int] NOT NULL,
	CONSTRAINT [PK_RP_Access1] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
))
')
END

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
 CONSTRAINT [PK_RP_Parameters] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
))
')
END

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

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_UsersConfig') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [RP_UsersConfig](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UserId] [int] NOT NULL,
	[ReportId] [int] NOT NULL,
	[ConfigName] [nvarchar](250) NOT NULL,
	[Config] [nvarchar](max) NOT NULL,
	CONSTRAINT [PK_RP_UsersConfig] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
))
')
END