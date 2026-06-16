CREATE TABLE KPO_JOC_Subjects (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_Subject nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_Subjects PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_Subjects ON
GO
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (1, N'Additional Funds Request (AFR)', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (2, N'Cost Recovery Audit (CRA)', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (3, N'Field Development Plan (FDP)', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (4, N'Sanction Agreement', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (5, N'Settlement Agreement (SA)', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (6, N'Status Update Meeting', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (7, N'Task Force', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (8, N'Work Program and Budget (WP&B)', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (9, N'Legislation', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (10, N'Contracts and Procurement (C&P)', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (11, N'Social and Infrastructure Projects (SIP)', 0, 0)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (12, N'4th Injection Compressor Project (4ICP)', 0, 0)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (13, N'Karachaganak Expansion Project (KEP1)', 0, 0)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (14, N'Infrastructure Consolidation Project (ICP)', 0, 0)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (15, N'Export Quota ', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (16, N'Tax Audit', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (17, N'Reporting', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (18, N'Fairness Index ', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (19, N'Land Plot', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (20, N'VAT Refund', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (21, N'Invitations', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (22, N'HSE ', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (23, N'Property Transferance', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (24, N'Outturn Report', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (25, N'Local Content', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (26, N'Digitalisation Projects', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (27, N'Authority Requests', 0, 0)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (28, N'Berezovka and Bestau Resettlement', 0, 0)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (29, N'Social and Economic Protests', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (30, N'PED Monthly Report', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (31, N'Requests', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (32, N'E-Procurement', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (33, N'Finance Directorate Archive', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (34, N'Shutdown', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (35, N'Sponsorship', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (36, N'Fire Fighting Services', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (37, N'E-License', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (38, N'Society of Petroleum Engineers (SPE)', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (39, N'Gas Processing Development Programme (GPDP)', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (40, N'Gas Chemical Complex', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (41, N'Subsurface', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (42, N'Meetings', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (43, N'Change of Representative', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (44, N'Notice of Disagreement', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (45, N'Joint Operating Committee (JOC)', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (46, N'Raw Gas Supply', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (47, N'Cost Classification', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (48, N'Aksai Consolidation Project', 0, 0)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (49, N'Settlement Negotiations', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (50, N'FFD Steering Committee', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (51, N'Uralsk Airport Operations', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (52, N'Tender Procedures', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (53, N'Export Custom Duty (ECD)', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (54, N'Gas and Condensate Sales', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (55, N'Environmental Emissions Permit', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (56, N'Projects', 1, 1)
INSERT KPO_JOC_Subjects(Attr_RecordID, Attr_Subject, showInAttr, showInSearch) VALUES (57, N'JPC Submission', 1, 1)

GO
SET IDENTITY_INSERT KPO_JOC_Subjects OFF
GO