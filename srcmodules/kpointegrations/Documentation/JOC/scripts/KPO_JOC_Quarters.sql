CREATE TABLE KPO_JOC_Quarters (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_Quarter nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_Quarters PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_Quarters ON
GO
INSERT KPO_JOC_Quarters(Attr_RecordID, Attr_Quarter, showInAttr, showInSearch) VALUES (1, N'Q1', 1, 1)
INSERT KPO_JOC_Quarters(Attr_RecordID, Attr_Quarter, showInAttr, showInSearch) VALUES (2, N'Q2', 1, 1)
INSERT KPO_JOC_Quarters(Attr_RecordID, Attr_Quarter, showInAttr, showInSearch) VALUES (3, N'Q3', 1, 1)
INSERT KPO_JOC_Quarters(Attr_RecordID, Attr_Quarter, showInAttr, showInSearch) VALUES (4, N'Q4', 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_Quarters OFF
GO