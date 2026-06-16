CREATE TABLE KPO_JOC_BudgetRevisions (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_BudgetRevision nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_BudgetRevisions PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

--SET DATEFORMAT ymd
--SET ARITHABORT, ANSI_PADDING, ANSI_WARNINGS, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER, ANSI_NULLS, NOCOUNT ON
--SET NUMERIC_ROUNDABORT, IMPLICIT_TRANSACTIONS, XACT_ABORT OFF
--GO

SET IDENTITY_INSERT KPO_JOC_BudgetRevisions ON
GO
INSERT KPO_JOC_BudgetRevisions(Attr_RecordID, Attr_BudgetRevision, showInAttr, showInSearch) VALUES (1, N'AFR1', 1, 1)
INSERT KPO_JOC_BudgetRevisions(Attr_RecordID, Attr_BudgetRevision, showInAttr, showInSearch) VALUES (2, N'AFR2', 1, 1)
INSERT KPO_JOC_BudgetRevisions(Attr_RecordID, Attr_BudgetRevision, showInAttr, showInSearch) VALUES (3, N'AFR3', 1, 1)
INSERT KPO_JOC_BudgetRevisions(Attr_RecordID, Attr_BudgetRevision, showInAttr, showInSearch) VALUES (4, N'Submission', 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_BudgetRevisions OFF
GO