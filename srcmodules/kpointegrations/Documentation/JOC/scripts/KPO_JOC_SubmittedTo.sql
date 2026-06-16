CREATE TABLE KPO_JOC_SubmittedTo (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_Code nvarchar(256) NOT NULL,
  Attr_Organization nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_SubmittedTo PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_SubmittedTo ON
GO
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (1, N'CNG', N'CapitalNefteGas', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (2, N'CEDC', N'CEDC', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (3, N'Contr', N'Contractors', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (4, N'GeoCom', N'Geology Committee', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (5, N'IAC', N'Information Analytical Center of Oil and Gas', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (6, N'KazEnergy', N'KazEnergy Association', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (7, N'KEGOC', N'KEGOC', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (8, N'KMG', N'KMG', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (9, N'KMG-K', N'KMG-K', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (10, N'KPO', N'Karachaganak Petroleum Operating B.V.', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (11, N'MA', N'Ministry of Agriculture', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (12, N'MCS', N'Ministry of Culture and Sport', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (13, N'MD', N'Ministry of Defence', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (14, N'MES', N'Ministry of Education and Science', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (15, N'ME', N'Ministry of Energy', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (16, N'MF', N'Ministry of Finance', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (17, N'MFA', N'Ministry of Foreign Affairs', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (18, N'MIID', N'Ministry of Industry and Infrustructure Development', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (19, N'MISD', N'Ministry of Information and Social Development', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (20, N'MIA', N'Ministry of Internal Affairs', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (21, N'MJ', N'Ministry of Justice', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (22, N'MLSP', N'Ministry of Labour and Social Protection', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (23, N'MNE', N'Ministry of National Economy', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (24, N'PM', N'Prime Minister ', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (25, N'PSA', N'PSA LLC', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (26, N'Atameken', N'RoK National Chamber of Entrepreneurs Atameken', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (27, N'SRC', N'State Revenue Committee', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (28, N'WKO', N'WKO Akimat', 1, 1)
INSERT KPO_JOC_SubmittedTo(Attr_RecordID, Attr_Code, Attr_Organization, showInAttr, showInSearch) VALUES (29, N'LCD', N'Local Content Development (Supplier Proposal)', 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_SubmittedTo OFF
GO