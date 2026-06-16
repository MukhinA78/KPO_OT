CREATE TABLE KPO_JOC_DocumentTypes (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_DocumentType nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_DocumentTypes PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_DocumentTypes ON
GO
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (1, N'Action Log', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (2, N'Agenda', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (3, N'Agreement', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (4, N'Assumption', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (5, N'Attachment', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (6, N'Confirmation', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (7, N'Cost Estimate', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (8, N'Cost Time Resources', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (9, N'Decision Support Package (DSP)', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (10, N'Diagram', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (11, N'Eclypse Files ', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (12, N'Economic Model', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (13, N'E-mail', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (14, N'Government Resolution', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (15, N'Guidelines', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (16, N'JOC Resolution', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (17, N'JPC Resolution', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (18, N'Letter', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (19, N'Manual', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (20, N'Memorandum', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (21, N'Minutes of Meeting', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (22, N'Notes of Meeting', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (23, N'Notice of Arbitration', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (25, N'Permit and Licences', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (26, N'Plan', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (27, N'Policy', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (28, N'Power of Attorney (POA)', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (29, N'Presentation', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (30, N'Procedure', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (31, N'Programme', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (32, N'Registry', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (33, N'Regulation', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (34, N'Report', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (35, N'Resolution', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (36, N'Schedule', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (37, N'Scheme', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (38, N'Scope of Work ', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (39, N'Strategy', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (40, N'Supporting Documents', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (41, N'Terms of Reference', 1, 1)
INSERT KPO_JOC_DocumentTypes(Attr_RecordID, Attr_DocumentType, showInAttr, showInSearch) VALUES (42, N'Translation', 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_DocumentTypes OFF
GO