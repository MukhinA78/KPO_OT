CREATE TABLE KPO_JOC_PreparedBy (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_Code nvarchar(256) NOT NULL,
  Attr_PreparedBy nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_PreparedBy PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_PreparedBy ON
GO
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (1, N'ConCom', N'ConCom Chairman', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (2, N'CG', N'Corporate Governance', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (3, N'FD', N'Finance Directorate', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (4, N'HR', N'Human Resources', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (5, N'ICP', N'Inrastructure Consolidated Project', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (6, N'JS', N'JOC Secretariat', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (7, N'LD', N'Legal Directorate', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (8, N'MD', N'Marketing Directorate', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (9, N'OD', N'Operations Directorate', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (10, N'PDD', N'Project Development Directorate', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (11, N'PED', N'Project Execution Directorate', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (12, N'SAI', N'Safety and Asset Integrity', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (13, N'SCD', N'Supply Chain Directorate', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (14, N'VGD', N'Vice General Directorate', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (15, N'PWC', N'Price Waterhouse Coopers', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (16, N'PSA', N'PSA LLC', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (17, N'OpCom', N'OpCom Chairman', 1, 1)
INSERT KPO_JOC_PreparedBy(Attr_RecordID, Attr_Code, Attr_PreparedBy, showInAttr, showInSearch) VALUES (18, N'JOC', N'JOC Secretary', 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_PreparedBy OFF
GO