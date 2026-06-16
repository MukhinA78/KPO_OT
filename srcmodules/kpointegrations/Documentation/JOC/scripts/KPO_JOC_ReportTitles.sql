CREATE TABLE KPO_JOC_ReportTitles (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_ReportTitle nvarchar(256) NOT NULL,
  Attr_ReportingPeriod int NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_ReportTitles PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_ReportTitles ON
GO
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (1, N'Author Supervision Reports', 1, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (2, N'Cost Recovery Statement Report', 1, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (3, N'Daily Operations Report', 2, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (4, N'Daily Production Report', 2, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (5, N'Distribution Statement Cash Forecast', 3, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (6, N'Fairness Index Quarterly Report', 4, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (7, N'HR Monthly Reports', 3, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (8, N'HR Outturn Report', 1, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (9, N'HR Quarterly Reports', 4, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (10, N'KEP1 Monthly Report', 3, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (11, N'KPO Monthly Reports', 3, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (12, N'KPO Weekly Reports', 6, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (13, N'Petroleum Operations Account', 1, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (14, N'Production Monthly Report', 3, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (15, N'Shutdown Daily Report', 2, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (16, N'Tax Quarterly Report', 4, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (17, N'Weekly reports on JOCR status', 6, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (18, N'Semi-Annual Training and Development Report', 5, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (19, N'Semi-Annual HR Outturn Report', 5, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (20, N'KPO Brought Into Service report', 3, 1, 1)

INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (21, N'Goods, Works, Services Quarterly Report', 4, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (22, N'SIP Monthly Report', 3, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (23, N'Uralsk Gas Pipeline Weekly', 6, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (24, N'Unit 3 Risk Reduction Monthly Report', 3, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (25, N'SaiPar Quarterly Reports', 4, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (26, N'Reserves Redetermination', 1, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (27, N'Production Forecast', 1, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (28, N'Phase III Gas Study Report', 1, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (29, N'KPO Flaring Monthly Reports', 1, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (30, N'Drilling & Workover Monthly Report', 3, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (31, N'Author Supervision Reports', 3, 1, 1)
INSERT KPO_JOC_ReportTitles(Attr_RecordID, Attr_ReportTitle, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (32, N'6GR Reports', 1, 1, 1)

GO
SET IDENTITY_INSERT KPO_JOC_ReportTitles OFF
GO