CREATE TABLE dbo.KPONotificationsWFConditions (
  ID bigint IDENTITY,
  RuleID bigint NOT NULL,
  IsGroup bit NULL,
  GroupID bigint NULL,
  ConditionType nvarchar(50) NOT NULL,
  StepID bigint NULL,
  AttrID int NULL,
  AttrType int NULL,
  DictID int NULL,
  DictField int NULL,
  Condition nvarchar(50) NULL,
  Operand nvarchar(50) NULL,
  GroupOperand nvarchar(50) NULL,
  OrderNum int NULL,
  GroupOrderNum int NULL,
  CheckValue nvarchar(max) NULL,
  fromSQL nvarchar(max) NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO