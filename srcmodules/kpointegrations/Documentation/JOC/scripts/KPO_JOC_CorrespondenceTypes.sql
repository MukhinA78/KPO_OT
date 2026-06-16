CREATE TABLE KPO_JOC_CorrespondenceTypes (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_CorrespondenceType nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_CorrespondenceTypes PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_CorrespondenceTypes ON
GO
INSERT KPO_JOC_CorrespondenceTypes(Attr_RecordID, Attr_CorrespondenceType, showInAttr, showInSearch) VALUES (1, N'Incoming', 1, 1)
INSERT KPO_JOC_CorrespondenceTypes(Attr_RecordID, Attr_CorrespondenceType, showInAttr, showInSearch) VALUES (2, N'Outgoing', 1, 1)
INSERT KPO_JOC_CorrespondenceTypes(Attr_RecordID, Attr_CorrespondenceType, showInAttr, showInSearch) VALUES (3, N'ConCom Chairman', 1, 1)
INSERT KPO_JOC_CorrespondenceTypes(Attr_RecordID, Attr_CorrespondenceType, showInAttr, showInSearch) VALUES (4, N'JS-Out', 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_CorrespondenceTypes OFF
GO