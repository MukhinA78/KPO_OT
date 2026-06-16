IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDAttributesSAPAttrMapping') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDAttributesSAPAttrMapping](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[ClassID] [int] NOT NULL,
	[AttrID] [int] NULL,
	[CatID] [int] NULL,
	[ObjAttrID] [int] NULL,
	[ObjCatID] [int] NULL
)')
END 

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDocNumbers') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDDocNumbers](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[FolderID] [int] NOT NULL,
	[FolderName] [nvarchar]( max ) NULL,
	[NodeID] [bigint] NOT NULL,
	[Number] [bigint] NULL,
	[FullNumber] [nvarchar]( max ) NOT NULL,
	[RegDate] [date] NOT NULL
)')
END 

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDRegNumberRules') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDRegNumberRules](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[FolderID] [int] NOT NULL,
	[FolderName] [nvarchar]( max ) NULL,
	[InitNumber] [bigint] NOT NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDStatesUpdateProcurtmentContractsProfile') AND type = 'U')
BEGIN
	EXEC( 
	'CREATE TABLE [PAWDStatesUpdateProcurtmentContractsProfile](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[BWSID] [bigint] NOT NULL,
	[BWSName] [nvarchar]( max ) NULL,
	[ChildID] [bigint] NOT NULL,
	[ChildName] [nvarchar]( max ) NULL,
	[ChildrenState] [bit] NOT NULL,
	[FullState] [bit] NOT NULL,
	[ExistChangeAttr] [bit] NULL,
	[ChangedAttrName] [nvarchar]( max ) NOT NULL,
	[ChangedAttrValue] [nvarchar]( max ) NULL,
	[CountAgentIter] [int] NOT NULL DEFAULT(0),
	[LogDate] [datetime] NOT NULL DEFAULT( GETDATE() )
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDMailContractLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDMailContractLog](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[Type] [nvarchar]( 20 ) NULL,
	[Message] [nvarchar]( max ) NULL,
	[LogDate] [datetime] NOT NULL DEFAULT( GETDATE() )
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('CNPProfileBuyersChange') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [CNPProfileBuyersChange](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [bigint] NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SysNameAssignedNodes') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_SysNameAssignedNodes](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [int] NOT NULL,
	[DefSeq] [nvarchar](248) NOT NULL,
	[Seq] [bigint] NULL,
	[GenDate] [datetime] NOT NULL
)')
END 

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SysNameAttributeSeq') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_SysNameAttributeSeq](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[CatID] [int] NOT NULL,
	[DefSeq] [nvarchar](248) NOT NULL,
	[Seq] [bigint] NULL,
	[GenDate] [datetime] NOT NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('regNumBlock') AND type = 'U')
BEGIN
	EXEC( 
	'CREATE TABLE [regNumBlock](
	[DateTime] [datetime] NOT NULL
	);
	INSERT INTO [regNumBlock]([DateTime]) values(SYSDATETIMEOFFSET());'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SysNameBlock') AND type = 'U')
BEGIN
	EXEC( 
	'CREATE TABLE [KPO_SysNameBlock](
	[DateTime] [datetime] NOT NULL
	);
	INSERT INTO [KPO_SysNameBlock]([DateTime]) values(SYSDATETIMEOFFSET());'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PATCH_OpenLinks') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PATCH_OpenLinks (
		  DataID bigint NOT NULL,
		  SubTypes nvarchar(248) NOT NULL DEFAULT (''{}''),
		  cmdtype nvarchar(50) NULL,
		  signature nvarchar(50) NOT NULL,
		  cascading int NOT NULL,
		  CONSTRAINT PK_KPO_PATCH_OpenLinks_DataID PRIMARY KEY CLUSTERED (DataID)
		)
		ON [PRIMARY]'
	)
END