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
	[CheckValue] [nvarchar]( max ) NULL,
	[fromSQL] [nvarchar]( max ) NULL
)')
END