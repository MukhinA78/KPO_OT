IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsMap](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar]( 100 ) NOT NULL,
	[Description] [nvarchar]( max )NOT NULL,
	[SingleSend] [bit] NULL,
	[MessageTemplateID] [nvarchar]( 100 ) NULL,
	[Aliaces] [nvarchar]( max ) NULL,
	[Actions] [nvarchar]( max ) NULL,
	[From] [nvarchar]( 300 ) NOT NULL,
	[IsActive] [bit] NULL,
	[IsUnsubscribe] [bit] NULL,
	[UsubscribeTemplateID] [nvarchar]( 100 ) NULL,
	[IsRecipientsNull] [nvarchar]( 100 ) NULL,
	[EnableSend] [bit] NULL,
	[RuleType] [int] NOT NULL DEFAULT 1,
	[WFMapID] [bigint] NULL,
	[DayMask] [int] NOT NULL DEFAULT 127,
	[HourMask] [int] DEFAULT 164352,
	[MinuteMask] [int] DEFAULT 1
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsAttrsMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsAttrsMap](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NickName] [nvarchar]( 100 ) NOT NULL,
	[MapID] [bigint] NULL,
	[CatID] [bigint] NULL,
	[AttrID] [int] NULL,
	[AttrType] [int] NULL,
	[AliaceType] [nvarchar]( 100 ) NOT NULL DEFAULT(N''attribute''),
	[ServiceID] [int] NULL,
	CONSTRAINT KPONAM_UniqueKeyNickName UNIQUE( NickName ),
	CONSTRAINT KPONAM_UniqueKeyNickCatAttr UNIQUE( MapID, CatID, AttrID, NickName )
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsConditions') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsConditions](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [bigint] NOT NULL,
	[IsGroup] [bit] NULL,	
	[GroupID] [bigint] NULL,
	[ConditionType] [nvarchar]( 50 ) NOT NULL,
	[CatID] [int] NULL,
	[AttrID] [int] NULL,
	[AttrType] [int] NULL,
	[AttrSource] [nvarchar]( 50 ) NULL,
	[ParentID] [int] NULL,
	[ParentName] [nvarchar](max) NULL,
	[DictID] [int] NULL,
	[DictField] [int] NULL,
	[ClassificationID] [int] NULL,
	[SubType] [int] NULL,
	[Condition] [nvarchar]( 50 ) NULL,
	[Operand] [nvarchar]( 50 ) NULL,
	[GroupOperand] [nvarchar]( 50 ) NULL,
	[OrderNum] [int] NULL,
	[GroupOrderNum] [int] NULL,
	[CheckValue] [nvarchar]( 50 ) NULL,
	[fromSQL] [nvarchar]( max ) NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsWFConditions') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsWFConditions](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [bigint] NOT NULL,
	[IsGroup] [bit] NULL,	
	[GroupID] [bigint] NULL,
	[ConditionType] [nvarchar]( 50 ) NOT NULL,
	[StepID] [bigint] NULL,
	[AttrID] [int] NULL,
	[AttrType] [int] NULL,
	[DictID] [int] NULL,
	[DictField] [int] NULL,
	[Condition] [nvarchar]( 50 ) NULL,
	[Operand] [nvarchar]( 50 ) NULL,
	[GroupOperand] [nvarchar]( 50 ) NULL,
	[OrderNum] [int] NULL,
	[GroupOrderNum] [int] NULL,
	[CheckValue] [nvarchar]( max ) NULL,
	[fromSQL] [nvarchar]( max ) NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsRecipientsMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsRecipientsMap](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [bigint] NOT NULL,	
	[Type] [nvarchar]( 30 ) NOT NULL,
	[CatID] [int] NULL,
	[AttrID] [int] NULL,
	[AttrSource] [nvarchar]( 30 ) NOT NULL,
	[UserID] [int] NULL,
	[GroupID] [int] NULL,
	[UGName] [nvarchar]( 300 ) NULL,
	[eMail] [nvarchar]( 100 ) NULL,
	[ServiceID] [int] NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueue') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsQueue](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [bigint] NOT NULL,
	[RuleID] [int] NOT NULL,
	[WriteTime] [datetime] NOT NULL,
	[eMail] [nvarchar](100) NOT NULL,
	[cc] [nvarchar](max) NULL,
	[Recipient] [nvarchar](200) NULL,
	[SingleSend] [int] NULL,
	[NextTime] datetime null,
	[ExtendedStrData] nvarchar(max) null,
	[ExtendedIntData] bigint null
)')
END
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSent') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsSent](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [bigint] NOT NULL,
	[RuleID] [bigint] NOT NULL,
	[eMail] [nvarchar](100) NOT NULL,
	[cc] [nvarchar](max) NULL,
	[SingleSend] [int] NULL,
	[eTemplateID] [nvarchar](300) NULL,
	[eTemplateBody] [nvarchar](max) NULL,
	[Subject] [nvarchar](max) NULL,
	[Date] [datetime] NOT NULL DEFAULT GETDATE()
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSentLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsSentLog](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [bigint] NOT NULL,
	[RuleID] [bigint] NOT NULL,
	[eMail] [nvarchar](100) NOT NULL,
	[cc] [nvarchar](max) NULL,
	[SingleSend] [int] NULL,
	[eTemplateID] [nvarchar](300) NULL,
	[eTemplateBody] [nvarchar](max) NULL,
	[Subject] [nvarchar](max) NULL,
	[Date] [datetime] NOT NULL DEFAULT GETDATE()
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsLog](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [bigint] NULL,
	[NodeID] [bigint] NULL,
	[NodeName] [nvarchar](max) NULL,
	[DTime] [datetime],
	[Message] [nvarchar](max) NULL,
	[Status] [nvarchar](20) NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsActionsMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsActionsMap](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [int] NOT NULL,
	[ActionID] [int] NOT NULL,
	[ActionType] [nvarchar](50) NOT NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsCcMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsCcMap](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [bigint] NOT NULL,	
	[Type] [nvarchar]( 30 ) NOT NULL,
	[CatID] [int] NULL,
	[AttrID] [int] NULL,
	[AttrSource] [nvarchar]( 30 ) NOT NULL,
	[UserID] [int] NULL,
	[GroupID] [int] NULL,
	[UGName] [nvarchar]( 300 ) NULL,
	[eMail] [nvarchar]( 100 ) NULL,
	[ServiceID] [int] NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsUnsubscribe') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsUnsubscribe](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [bigint] NOT NULL,
	[UserID] [bigint] NOT NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueue') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsQueue](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [bigint] NOT NULL,
	[RuleID] [int] NOT NULL,
	[WriteTime] [datetime] NOT NULL,
	[eMail] [nvarchar](100) NOT NULL,
	[cc] [nvarchar](max) NULL,
	[Recipient] [nvarchar](200) NULL,
	[SingleSend] [int] NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSQL') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsSQL](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[RuleID] [int] NOT NULL,
	[SQL] nvarchar(max) null
)')
END