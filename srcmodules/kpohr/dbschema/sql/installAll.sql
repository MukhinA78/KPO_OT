IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOHR_XML_Attributes_Map') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPOHR_XML_Attributes_Map](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[XMLTag] [nvarchar](256) NULL,
	[IsKey] [bit] DEFAULT(0),
	[IsMainDict] [bit] DEFAULT(0),
	[XMLValueTag] [nvarchar](256) NULL,
	[DictID] [bigint] NULL,
	[DictFieldID] [int] NULL,
	[CatID] [bigint] NULL,
	[AttrID] [bigint] NULL,
	[AttrType] [int] NULL
) ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOHR_XML_Dictionaries_Map') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPOHR_XML_Dictionaries_Map](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Enabled] [bit] DEFAULT(1),
	[DictID] [bigint] NULL,
	[DictName]  [nvarchar](max) NULL,
	[KeyField]  [bigint] NULL,
	[FieldID] [bigint] NULL,
	[FieldName]  [nvarchar](max) NULL,
) ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_PermissionsMapping') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_HR_PermissionsMapping](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ClassificationId] [int] NOT NULL,
	[DocumentTypeId] [int] NOT NULL,
	[GroupOrRole] [nvarchar](50) NOT NULL,
	[Permission] [int] NOT NULL
) ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Binders_TO_Workspaces_History') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_Binders_TO_Workspaces_History](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[BinderID] [int] NOT NULL,
	[WSID] [int] NOT NULL,
	[BinderName] [nvarchar](max) NULL,
	[Status] [bit] NOT NULL,
	[Message] [nvarchar](max) NULL
) ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_Classification_Cache') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_HR_Classification_Cache](
	[CacheID] [bigint] NOT NULL,
	[CacheValue] [nvarchar](max) NULL,
	[CreateDate] [datetime] DEFAULT GETDATE() 
) ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_CV_Exported_History') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_HR_CV_Exported_History](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[FullName] [nvarchar](300) NOT NULL,
	[BirthDate] [nvarchar](12) NOT NULL,
	[ExpDate] [datetime] DEFAULT GETDATE()
) ON [PRIMARY]')
	EXEC(
	'CREATE UNIQUE NONCLUSTERED INDEX [NCl_FullName_KPO_HR_CV_Exported_History] ON [KPO_HR_CV_Exported_History]
	(
		[FullName] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]')
	EXEC(
	'CREATE UNIQUE NONCLUSTERED INDEX [NCl_BirthDate_KPO_HR_CV_Exported_History] ON [KPO_HR_CV_Exported_History]
	(
		[BirthDate] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOHR_XML_EmployeeAttributes_Map') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPOHR_XML_EmployeeAttributes_Map](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[XMLTag] [nvarchar](256) NULL,
	[IsKey] [bit] DEFAULT(0),
	[IsMainDict] [bit] DEFAULT(0),
	[XMLValueTag] [nvarchar](256) NULL,
	[DictID] [bigint] NULL,
	[DictFieldID] [int] NULL,
	[CatID] [bigint] NULL,
	[AttrID] [bigint] NULL,
	[AttrType] [int] NULL
) ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_RoleChange_History') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_HR_RoleChange_History](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UserAcc] [nvarchar](250) NULL,
	[UserID] [int] NOT NULL,
	[Type] [nvarchar](250) NULL,
	[Description] [nvarchar](max) NULL,
	[Processed] [bit] DEFAULT 0,
	[EventDate] [datetime] DEFAULT GETDATE()
) ON [PRIMARY]')
END