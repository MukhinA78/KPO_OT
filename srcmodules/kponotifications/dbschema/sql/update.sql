Use [csdbtst2];
/*
--RENAME OLD TABLES
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsMap') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsMap'', ''KPONotificationsMap_old''
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsAttrsMap') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsAttrsMap'', ''KPONotificationsAttrsMap_old''
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsConditions') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsConditions'', ''KPONotificationsConditions_old''
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsRecipientsMap') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsRecipientsMap'', ''KPONotificationsRecipientsMap_old''
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueueWrite') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsQueueWrite'', ''KPONotificationsQueueWrite_old''
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSent) AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsSent'', ''KPONotificationsSent_old''
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsLog') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsLog'', ''KPONotificationsLog_old''
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsActionsMap') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsActionsMap'', ''KPONotificationsActionsMap_old''
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsCcMap') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsCcMap'', ''KPONotificationsCcMap_old''
	')
END
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsUnsubscribe') AND type = 'U')
BEGIN
	EXEC('
		EXEC sp_rename ''KPONotificationsUnsubscribe'', ''KPONotificationsUnsubscribe_old''
	')
END

-- CREATE NEW TABLES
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
	[EnableSend] [bit] NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsAttrsMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsAttrsMap](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NickName] [nvarchar]( 100 ) NOT NULL,
	[CatID] [int] NULL,
	[AttrID] [int] NULL,
	[AttrType] [int] NULL,
	[AliaceType] [nvarchar]( 100 ) NOT NULL DEFAULT(N''attribute''),
	[ServiceID] [int] NULL,
	CONSTRAINT KPONAM_Unique_Key_NickName UNIQUE( NickName ),
	CONSTRAINT KPONAM_Unique_Key_NickCatAttr UNIQUE( CatID, AttrID, ServiceID )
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

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueueWrite') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsQueueWrite](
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
	[Date] [nvarchar](100) NOT NULL DEFAULT GETDATE()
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
*/

--FILL NEW TABLES
/*
SET IDENTITY_INSERT [KPONotificationsMap] ON;
INSERT INTO [KPONotificationsMap] ( [ID],[Name],[Description],[SingleSend],[MessageTemplateID],[Aliaces],[Actions],[From],[IsActive],[IsUnsubscribe], [UsubscribeTemplateID], [EnableSend] )
SELECT [ID],[Name],[Description],[SingleSend],[MessageTemplateID],[Aliaces],[Actions],[From],[IsActive], 0 as [IsUnsubscribe], null as [UsubscribeTemplateID], null as [EnableSend] FROM [KPONotificationsMap_old];
SET IDENTITY_INSERT [KPONotificationsMap] OFF;

SET IDENTITY_INSERT [KPONotificationsAttrsMap] ON;
INSERT INTO [KPONotificationsAttrsMap] ( [ID],[NickName],[CatID],[AttrID],[AttrType],[AliaceType],[ServiceID] )
SELECT [ID],[NickName],[CatID],[AttrID],[AttrType],'attribute' as [AliaceType], null as [ServiceID]  FROM [KPONotificationsAttrsMap_old];
SET IDENTITY_INSERT [KPONotificationsAttrsMap] OFF;

SET IDENTITY_INSERT [KPONotificationsConditions] ON;
INSERT INTO [KPONotificationsConditions] ( [ID],[RuleID],[IsGroup],[GroupID],[ConditionType],[CatID],[AttrID],[AttrType],[AttrSource],[ParentID],[ParentName],[DictID],[DictField],[ClassificationID],[SubType],[Condition],[Operand],[GroupOperand],[OrderNum],[GroupOrderNum],[CheckValue],[fromSQL] )
SELECT [ID],[RuleID],[IsGroup],[GroupID],[ConditionType],[CatID],[AttrID],[AttrType],[AttrSource],[ParentID],[ParentName],[DictID],[DictField],[ClassificationID],[SubType],[Condition],[Operand],[GroupOperand],[OrderNum],[GroupOrderNum],[CheckValue],null as [fromSQL]  FROM [KPONotificationsConditions_old];
SET IDENTITY_INSERT [KPONotificationsConditions] OFF;

SET IDENTITY_INSERT [KPONotificationsRecipientsMap] ON;
INSERT INTO [KPONotificationsRecipientsMap] ( [ID],[RuleID],[Type],[CatID],[AttrID],[AttrSource],[UserID],[GroupID],[UGName],[eMail],[ServiceID] )
SELECT [ID],[RuleID],[Type],[CatID],[AttrID],[AttrSource],[UserID],[GroupID],[UGName],[eMail],[ServiceID]  FROM [KPONotificationsRecipientsMap_old];
SET IDENTITY_INSERT [KPONotificationsRecipientsMap] OFF;

IF NOT EXISTS (SELECT * FROM syscolumns
  WHERE ID=OBJECT_ID('KPONotificationsQueueWrite_old') AND NAME='cc')
BEGIN
    ALTER TABLE [KPONotificationsQueueWrite_old]
    ADD [cc] [NVARCHAR](MAX) NULL
END;

SET IDENTITY_INSERT [KPONotificationsQueueWrite] ON;
INSERT INTO [KPONotificationsQueueWrite] ( [ID],[NodeID],[RuleID],[WriteTime],[eMail],[cc],[Recipient],[SingleSend] )
SELECT [ID],[NodeID],[RuleID],[WriteTime],[eMail],[cc],[Recipient],[SingleSend]  FROM [KPONotificationsQueueWrite_old];
SET IDENTITY_INSERT [KPONotificationsQueueWrite] OFF;

SET IDENTITY_INSERT [KPONotificationsSent] ON;
INSERT INTO [KPONotificationsSent] ( [ID],[NodeID],[RuleID],[eMail],[cc],[SingleSend],[eTemplateID],[eTemplateBody],[Subject],[Date] )
SELECT [ID],[NodeID],[RuleID],[eMail],[cc],[SingleSend],[eTemplateID],[eTemplateBody],[Subject],[Date] FROM [KPONotificationsSent_old];
SET IDENTITY_INSERT [KPONotificationsSent] OFF;

SET IDENTITY_INSERT [KPONotificationsLog] ON;
INSERT INTO [KPONotificationsLog] ( [ID],[RuleID],[NodeID],[NodeName],[DTime],[Message],[Status] )
SELECT [ID],[RuleID],[NodeID],[NodeName],[DTime],[Message],[Status]  FROM [KPONotificationsLog_old];
SET IDENTITY_INSERT [KPONotificationsLog] OFF;

SET IDENTITY_INSERT [KPONotificationsActionsMap] ON;
INSERT INTO [KPONotificationsActionsMap] ( [ID],[RuleID],[ActionID],[ActionType] )
SELECT [ID],[RuleID],[ActionID],'post' as [ActionType]  FROM [KPONotificationsActionsMap_old];
SET IDENTITY_INSERT [KPONotificationsActionsMap] OFF;

SET IDENTITY_INSERT [KPONotificationsCcMap] ON;
INSERT INTO [KPONotificationsCcMap] ([ID],[RuleID],[Type],[CatID],[AttrID],[AttrSource],[UserID],[GroupID],[UGName],[eMail],[ServiceID])
SELECT [ID],[RuleID],[Type],[CatID],[AttrID],[AttrSource],[UserID],[GroupID],[UGName],[eMail],[ServiceID] FROM [KPONotificationsCcMap_old];
SET IDENTITY_INSERT [KPONotificationsCcMap] OFF;

SET IDENTITY_INSERT [KPONotificationsUnsubscribe] ON;
INSERT INTO [KPONotificationsUnsubscribe] ([ID],[RuleID],[UserID])
SELECT [ID],[RuleID],[UserID] FROM [KPONotificationsUnsubscribe_old];
SET IDENTITY_INSERT [KPONotificationsUnsubscribe] OFF;

--DELETE OLD OBJECTS
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsMap_old') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsMap_old]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsAttrsMap_old') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsAttrsMap_old]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsConditions_old') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsConditions_old]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsRecipientsMap_old') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsRecipientsMap_old]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueueWrite_old') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsQueueWrite_old]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsSent_old') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsSent_old]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsLog_old') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsLog_old]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsActionsMap_old') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsActionsMap_old]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsCcMap_old') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsCcMap_old]
	')
END
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsUnsubscribe_old') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPONotificationsUnsubscribe_old]
	')
END
*/