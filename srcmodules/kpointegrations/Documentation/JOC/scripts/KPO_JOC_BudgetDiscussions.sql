CREATE TABLE KPO_JOC_BudgetDiscussions (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_BudgetDiscussion nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_BudgetDiscussions PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

--SET DATEFORMAT ymd
--SET ARITHABORT, ANSI_PADDING, ANSI_WARNINGS, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER, ANSI_NULLS, NOCOUNT ON
--SET NUMERIC_ROUNDABORT, IMPLICIT_TRANSACTIONS, XACT_ABORT OFF
--GO

SET IDENTITY_INSERT KPO_JOC_BudgetDiscussions ON
GO
INSERT KPO_JOC_BudgetDiscussions(Attr_RecordID, Attr_BudgetDiscussion, showInAttr, showInSearch) VALUES (1, N'Additional KPO Responses', 1, 1)
INSERT KPO_JOC_BudgetDiscussions(Attr_RecordID, Attr_BudgetDiscussion, showInAttr, showInSearch) VALUES (2, N'Additional PSA Questions ', 1, 1)
INSERT KPO_JOC_BudgetDiscussions(Attr_RecordID, Attr_BudgetDiscussion, showInAttr, showInSearch) VALUES (3, N'KPO Proposal', 1, 1)
INSERT KPO_JOC_BudgetDiscussions(Attr_RecordID, Attr_BudgetDiscussion, showInAttr, showInSearch) VALUES (4, N'KPO Responses', 1, 1)
INSERT KPO_JOC_BudgetDiscussions(Attr_RecordID, Attr_BudgetDiscussion, showInAttr, showInSearch) VALUES (5, N'PSA Position', 1, 1)
INSERT KPO_JOC_BudgetDiscussions(Attr_RecordID, Attr_BudgetDiscussion, showInAttr, showInSearch) VALUES (6, N'PSA Questions ', 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_BudgetDiscussions OFF
GO