IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOFolderOrganizeSettings') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPOFolderOrganizeSettings](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[Level] [bigint] NOT NULL,
	[RootID] [bigint] NOT NULL,
	[RootName] [nvarchar]( max ) NOT NULL,
	[CatID] [bigint] NOT NULL,
	[AttrID] [bigint] NOT NULL,
	[AttrType] [int] NOT NULL,
	[DictID] [bigint] NULL,
	[FieldID] [int] NULL,
	[ClassificationID] [bigint] NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DeleteNodesLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_DeleteNodesLog](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID]  [bigint] NOT NULL,
	[NodeName] [nvarchar]( max ) NOT NULL,
	[ParentID] [bigint] NULL,
	[VolumeID] [bigint] NULL,
	[UserID] [bigint] NOT NULL,
	[UserName] [nvarchar]( 250 ) NULL,
	[RemoteAddress] [nvarchar]( 100 ) NOT NULL,
	[RemoteHost] [nvarchar]( 100 ) NOT NULL,
	[toResycleTime][datetime] NULL,
	[fromResycleTime][datetime] NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PSR_Settings') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_PSR_Settings](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[CategoryID] [bigint] NOT NULL,
	[PRAttrID] [int] NOT NULL,
	[AttrIDList] [nvarchar](50) NOT NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDOCS_UNILINK') AND type = 'U')
BEGIN
	EXEC('
		CREATE TABLE [PMEDOCS_UNILINK](
			[DocID] [bigint] NOT NULL,
			[MajorVer] [int] NULL,
			[MinorVer] [int] NULL,
			[IsMajorMinorVer] [int] NULL,
			[Ver] [int] NULL ) 
	')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SignDelete_History') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_SignDelete_History](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[DeletedNodeID] [int] NULL,
	[DeletedNodeName] [nvarchar](255) NULL,
	[LinkedNodeID] [int] NULL,
	[LinkedNodeName] [nvarchar](255) NULL,
	[AttachFolderID] [int] NULL,
	[AttachFolderName] [nvarchar](50) NULL,
	[Comment] [nvarchar](50) NULL,
	CONSTRAINT UK_KPO_SignDelete_History UNIQUE(DeletedNodeID, LinkedNodeID)
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_category_update_queue') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [kpo_category_update_queue](
	[id] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[queue_id] bigint NULL,
	[parameters] [nvarchar](max) NOT NULL,
	[data] [nvarchar](max) NOT NULL,
	[attempt_number] int NOT NULL DEFAULT 0,
	[next_attempt] [datetime] NULL,
	[status] int NULL,
	[status_msg] [nvarchar](max) NULL,
	[m_date] [datetime] NULL DEFAULT GETDATE()
) ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_category_update_queues_info') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [kpo_category_update_queues_info](
	[id] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[queue_description] [nvarchar](max) NULL,
	[count_items] bigint NOT NULL,
	[m_date] [datetime] NULL DEFAULT GETDATE()
) ON [PRIMARY]')
END