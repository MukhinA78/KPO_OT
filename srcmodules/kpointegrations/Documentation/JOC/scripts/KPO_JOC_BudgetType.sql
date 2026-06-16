CREATE TABLE KPO_JOC_BudgetType (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_BudgetType nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_BudgetType PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_BudgetType ON
GO
INSERT KPO_JOC_BudgetType(Attr_RecordID, Attr_BudgetType, showInAttr, showInSearch) VALUES (1, N'G&A', 1, 1)
INSERT KPO_JOC_BudgetType(Attr_RecordID, Attr_BudgetType, showInAttr, showInSearch) VALUES (2, N'Opex', 1, 1)
INSERT KPO_JOC_BudgetType(Attr_RecordID, Attr_BudgetType, showInAttr, showInSearch) VALUES (3, N'Capex', 1, 1)
INSERT KPO_JOC_BudgetType(Attr_RecordID, Attr_BudgetType, showInAttr, showInSearch) VALUES (4, N'P&M', 1, 1)
INSERT KPO_JOC_BudgetType(Attr_RecordID, Attr_BudgetType, showInAttr, showInSearch) VALUES (5, N'Common Costs', 1, 1)
INSERT KPO_JOC_BudgetType(Attr_RecordID, Attr_BudgetType, showInAttr, showInSearch) VALUES (6, N'General', 1, 1)
INSERT KPO_JOC_BudgetType(Attr_RecordID, Attr_BudgetType, showInAttr, showInSearch) VALUES (7, N'Drilling', 1, 1)
INSERT KPO_JOC_BudgetType(Attr_RecordID, Attr_BudgetType, showInAttr, showInSearch) VALUES (8, N'Development Costs', 1, 1)
INSERT KPO_JOC_BudgetType(Attr_RecordID, Attr_BudgetType, showInAttr, showInSearch) VALUES (9, N'Additional Materials', 1, 1)

GO                                        
SET IDENTITY_INSERT KPO_JOC_BudgetType OFF
GO

