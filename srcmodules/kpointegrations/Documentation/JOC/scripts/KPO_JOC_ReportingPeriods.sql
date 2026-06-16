CREATE TABLE KPO_JOC_ReportingPeriods (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_ReportingPeriod nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_ReportingPeriods PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_ReportingPeriods ON
GO
INSERT KPO_JOC_ReportingPeriods(Attr_RecordID, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (1, N'Annual', 1, 1)
INSERT KPO_JOC_ReportingPeriods(Attr_RecordID, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (2, N'Daily', 1, 1)
INSERT KPO_JOC_ReportingPeriods(Attr_RecordID, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (3, N'Monthly', 1, 1)
INSERT KPO_JOC_ReportingPeriods(Attr_RecordID, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (4, N'Quarterly', 1, 1)
INSERT KPO_JOC_ReportingPeriods(Attr_RecordID, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (5, N'Semi-annual', 1, 1)
INSERT KPO_JOC_ReportingPeriods(Attr_RecordID, Attr_ReportingPeriod, showInAttr, showInSearch) VALUES (6, N'Weekly', 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_ReportingPeriods OFF
GO