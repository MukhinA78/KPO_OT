CREATE TABLE KPO_JOC_ProjectNames (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_ProjectName nvarchar(256) NOT NULL,
  Attr_ProjectType int NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_ProjectNames PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_ProjectNames ON
GO
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (1, N'4 Injection Compressor Project (4ICP)', 1, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (2, N'5 Trunk Line Project (5TLP)', 1, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (3, N'Additional SIP Funding', 3, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (4, N'Aksai Consolidation Project', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (5, N'Aksai Industrial Park', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (6, N'Burlin District SIP Projects', 3, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (7, N'Export of Gasoline Samples', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (8, N'Infrastructure Consolidation Project (ICP)', 1, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (9, N'Karachaganak Expansion Project (KEP1)', 1, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (10, N'Karachaganak Gas Debottlenecking Project (KGDBN)', 1, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (11, N'LIRA', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (12, N'LLP Neftezintez Thionol', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (13, N'P&M Projects', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (14, N'Phase III', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (15, N'Security Management System Project (SMS)', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (16, N'Services Projects', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (17, N'Social and Infrastructure Projects (SIP)', 3, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (18, N'Train 4', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (19, N'U3 Expertise', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (20, N'Uralsk Gas Pipeline Project (UGPP)', 2, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (21, N'WKO SIP Projects', 3, 1, 1)
INSERT KPO_JOC_ProjectNames(Attr_RecordID, Attr_ProjectName, Attr_ProjectType, showInAttr, showInSearch) VALUES (22, N'X-60', 2, 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_ProjectNames OFF
GO