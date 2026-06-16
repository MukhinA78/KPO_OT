--WData
CREATE TABLE KPO_WData (
  Data_WorkID bigint NOT NULL,
  Data_SubWorkID bigint NOT NULL,
  Data_Type int NOT NULL,
  Data_SubType int NOT NULL,
  Data_UserData nvarchar(max) NULL,
  Data_Description nvarchar(max) NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX KPO_WData_Index1
  ON KPO_WData (Data_WorkID, Data_SubWorkID)
  ON [PRIMARY]
GO

CREATE UNIQUE CLUSTERED INDEX KPO_WData_Primary
  ON KPO_WData (Data_WorkID, Data_SubWorkID, Data_Type, Data_SubType)
  ON [PRIMARY]
GO

--WMap
CREATE TABLE KPO_WMap (
  Map_MapID bigint NOT NULL,
  Map_StartLinks nvarchar(255) NOT NULL,
  Map_EndLinks nvarchar(255) NOT NULL,
  Map_InitiateCb nvarchar(max) NULL,
  Map_CompleteCb nvarchar(max) NULL,
  Map_DeleteCb nvarchar(max) NULL,
  Map_Painter nvarchar(max) NULL,
  Map_Flags int NULL,
  Map_Title nvarchar(255) NULL,
  Map_Description nvarchar(max) NULL,
  Map_Instructions nvarchar(max) NULL,
  Map_Priority int NULL,
  Map_Project nvarchar(255) NULL,
  Map_OwnerID bigint NULL,
  Map_UserData nvarchar(max) NULL,
  Map_ManagerID bigint NULL,
  Map_DueDuration int NULL,
  Map_DueDate datetime NULL,
  Map_DueTime int NULL,
  Map_StartDate datetime NULL,
  Map_StopCb nvarchar(max) NULL,
  Map_SuspendCb nvarchar(max) NULL,
  Map_ResumeCb nvarchar(max) NULL,
  Map_ArchiveCb nvarchar(max) NULL,
  Map_CustomData nvarchar(max) NULL,
  Map_Type int NULL,
  Map_SubType int NULL,
  Map_MapObjID bigint NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX KPO_WMap_Index1
  ON KPO_WMap (Map_MapObjID)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WMap_Index2
  ON KPO_WMap (Map_MapID, Map_MapObjID)
  ON [PRIMARY]
GO

CREATE UNIQUE CLUSTERED INDEX KPO_WMap_Primary
  ON KPO_WMap (Map_MapID)
  ON [PRIMARY]
GO

--WWork
CREATE TABLE KPO_WWork (
  Work_WorkID bigint NOT NULL,
  Work_Flags int NULL,
  Work_DateDue_Min datetime NULL,
  Work_DateDue_Max datetime NULL,
  Work_DateInitiated datetime NULL,
  Work_DateCompleted datetime NULL,
  Work_OwnerID bigint NULL,
  Work_ManagerID bigint NULL,
  Work_Status smallint NULL,
  Work_Project nvarchar(255) NULL,
  Work_UserData nvarchar(max) NULL,
  Work_CustomData nvarchar(max) NULL,
  Work_OwnerPerms int NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX KPO_WWork_Index1
  ON KPO_WWork (Work_OwnerID)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WWork_Index2
  ON KPO_WWork (Work_ManagerID)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WWork_Index3
  ON KPO_WWork (Work_Status)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WWork_Index4
  ON KPO_WWork (Work_OwnerID, Work_ManagerID)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WWork_Index5
  ON KPO_WWork (Work_OwnerPerms)
  ON [PRIMARY]
GO

CREATE UNIQUE CLUSTERED INDEX KPO_WWork_Primary
  ON KPO_WWork (Work_WorkID)
  ON [PRIMARY]
GO

--WSubWork
CREATE TABLE KPO_WSubWork (
  SubWork_WorkID bigint NOT NULL,
  SubWork_SubWorkID bigint NOT NULL,
  SubWork_MapID bigint NOT NULL,
  SubWork_Flags int NULL,
  SubWork_ReturnSubWorkID bigint NULL,
  SubWork_ReturnTaskID int NULL,
  SubWork_DateDue_Min datetime NULL,
  SubWork_DateDue_Max datetime NULL,
  SubWork_DateInitiated datetime NULL,
  SubWork_DateCompleted datetime NULL,
  SubWork_Status smallint NULL,
  SubWork_Title nvarchar(255) NULL,
  SubWork_Project nvarchar(255) NULL,
  SubWork_UserData nvarchar(max) NULL,
  SubWork_CustomData nvarchar(max) NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWork_Index1
  ON KPO_WSubWork (SubWork_Status)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWork_Index2
  ON KPO_WSubWork (SubWork_MapID)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWork_Index3
  ON KPO_WSubWork (SubWork_Project)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWork_Index4
  ON KPO_WSubWork (SubWork_Status, SubWork_WorkID, SubWork_SubWorkID)
  INCLUDE (SubWork_DateInitiated, SubWork_MapID, SubWork_DateDue_Max)
  ON [PRIMARY]
GO

CREATE UNIQUE CLUSTERED INDEX KPO_WSubWork_Primary
  ON KPO_WSubWork (SubWork_WorkID, SubWork_SubWorkID)
  ON [PRIMARY]
GO

--WSubWorkTask
CREATE TABLE KPO_WSubWorkTask (
  SubWorkTask_WorkID bigint NOT NULL,
  SubWorkTask_SubWorkID bigint NOT NULL,
  SubWorkTask_TaskID int NOT NULL,
  SubWorkTask_WaitCount int NOT NULL,
  SubWorkTask_PerformerID bigint NULL,
  SubWorkTask_DateDue_Min datetime NULL,
  SubWorkTask_DateDue_Max datetime NULL,
  SubWorkTask_DateMilestone datetime NULL,
  SubWorkTask_DateReady datetime NULL,
  SubWorkTask_DateDone datetime NULL,
  SubWorkTask_Status smallint NULL,
  SubWorkTask_Flags int NULL,
  SubWorkTask_Type int NULL,
  SubWorkTask_Title nvarchar(255) NULL,
  SubWorkTask_UserData nvarchar(max) NULL,
  SubWorkTask_CustomData nvarchar(max) NULL,
  SubWorkTask_IterNum int NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWorkTask_Index1
  ON KPO_WSubWorkTask (SubWorkTask_WaitCount, SubWorkTask_WorkID, SubWorkTask_SubWorkID, SubWorkTask_TaskID)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWorkTask_Index2
  ON KPO_WSubWorkTask (SubWorkTask_PerformerID)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWorkTask_Index3
  ON KPO_WSubWorkTask (SubWorkTask_Status)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWorkTask_Index4
  ON KPO_WSubWorkTask (SubWorkTask_PerformerID, SubWorkTask_Status)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWorkTask_Index5
  ON KPO_WSubWorkTask (SubWorkTask_WorkID, SubWorkTask_SubWorkID)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWorkTask_Index6
  ON KPO_WSubWorkTask (SubWorkTask_SubWorkID)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWorkTask_Index7
  ON KPO_WSubWorkTask (SubWorkTask_Status, SubWorkTask_WorkID, SubWorkTask_SubWorkID)
  INCLUDE (SubWorkTask_DateDue_Max, SubWorkTask_DateMilestone)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WSubWorkTask_Index8
  ON KPO_WSubWorkTask (SubWorkTask_Status, SubWorkTask_WorkID, SubWorkTask_SubWorkID, SubWorkTask_TaskID)
  INCLUDE (SubWorkTask_PerformerID, SubWorkTask_DateDue_Max, SubWorkTask_DateMilestone, SubWorkTask_DateReady, SubWorkTask_Title)
  ON [PRIMARY]
GO

CREATE UNIQUE CLUSTERED INDEX KPO_WSubWorkTask_Primary
  ON KPO_WSubWorkTask (SubWorkTask_WorkID, SubWorkTask_SubWorkID, SubWorkTask_TaskID)
  ON [PRIMARY]
GO

--WWorkAudit
CREATE TABLE KPO_WWorkAudit (
  WorkAudit_WorkID bigint NOT NULL,
  WorkAudit_AuditID bigint NOT NULL,
  WorkAudit_SubWorkID bigint NOT NULL,
  WorkAudit_TaskID int NOT NULL,
  WorkAudit_PerformerID bigint NULL,
  WorkAudit_Date datetime NULL,
  WorkAudit_Status int NULL,
  WorkAudit_UserData nvarchar(max) NULL,
  WorkAudit_TaskIterNum int NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX KPO_WWorkAudit_Index1
  ON KPO_WWorkAudit (WorkAudit_WorkID, WorkAudit_SubWorkID)
  ON [PRIMARY]
GO

CREATE UNIQUE CLUSTERED INDEX KPO_WWorkAudit_Primary1
  ON KPO_WWorkAudit (WorkAudit_WorkID, WorkAudit_SubWorkID, WorkAudit_TaskID, WorkAudit_AuditID)
  ON [PRIMARY]
GO

--WFAttrData
CREATE TABLE KPO_WFAttrData (
  WF_ID bigint NOT NULL,
  WF_AttrID int NOT NULL,
  WF_AttrType int NOT NULL,
  WF_EntryNum int NOT NULL,
  WF_ValInt bigint NULL,
  WF_ValReal numeric(28, 14) NULL,
  WF_ValDate datetime NULL,
  WF_ValStr nvarchar(248) NULL,
  WF_ValLong nvarchar(max) NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX KPO_WFAttrData_ID
  ON KPO_WFAttrData (WF_ID)
  ON [PRIMARY]
GO

CREATE CLUSTERED INDEX KPO_WFAttrData_Index1
  ON KPO_WFAttrData (WF_ID, WF_AttrID, WF_EntryNum)
  ON [PRIMARY]
GO


--WFComments
CREATE TABLE KPO_WFComments (
  WF_WorkflowID bigint NOT NULL,
  WF_TaskID int NOT NULL,
  WF_Value nvarchar(max) NULL,
  WF_DateSaved datetime NOT NULL,
  WF_Sequence int NULL,
  WF_PerformerID bigint NULL,
  WF_CommentID bigint NOT NULL DEFAULT (0)
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX KPO_WFComments_Index1
  ON KPO_WFComments (WF_WorkflowID, WF_TaskID)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WFComments_Index2
  ON KPO_WFComments (WF_WorkflowID)
  ON [PRIMARY]
GO

CREATE CLUSTERED INDEX KPO_WFComments_Index3
  ON KPO_WFComments (WF_WorkflowID, WF_TaskID, WF_Sequence)
  ON [PRIMARY]
GO

CREATE INDEX KPO_WFComments_Index4
  ON KPO_WFComments (WF_CommentID)
  ON [PRIMARY]
GO

--WFDispositions
CREATE TABLE KPO_WFDispositions (
  WF_WorkflowID bigint NOT NULL,
  WF_TaskID int NOT NULL,
  WF_Value nvarchar(max) NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE CLUSTERED INDEX KPO_WFDispositions_Index1
  ON KPO_WFDispositions (WF_WorkflowID, WF_TaskID)
  ON [PRIMARY]
GO
