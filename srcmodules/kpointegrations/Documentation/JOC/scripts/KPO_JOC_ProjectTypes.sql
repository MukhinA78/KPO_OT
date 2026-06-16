CREATE TABLE KPO_JOC_ProjectTypes (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_ProjectType nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_ProjectTypes PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_ProjectTypes ON
GO
INSERT KPO_JOC_ProjectTypes(Attr_RecordID, Attr_ProjectType, showInAttr, showInSearch) VALUES (1, N'Major', 1, 1)
INSERT KPO_JOC_ProjectTypes(Attr_RecordID, Attr_ProjectType, showInAttr, showInSearch) VALUES (2, N'Other', 1, 1)
INSERT KPO_JOC_ProjectTypes(Attr_RecordID, Attr_ProjectType, showInAttr, showInSearch) VALUES (3, N'Social', 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_ProjectTypes OFF
GO