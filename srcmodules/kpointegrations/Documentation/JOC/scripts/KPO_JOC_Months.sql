CREATE TABLE KPO_JOC_Months (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_Month nvarchar(256) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_JOC_Months PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_JOC_Months ON
GO
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (1, N'01 - January', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (2, N'02 - February', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (3, N'03 - March', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (4, N'04 - April', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (5, N'05 - May', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (6, N'06 - June', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (7, N'07 - July', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (8, N'08 - August', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (9, N'09 - September', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (10, N'10 - October', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (11, N'11 - November', 1, 1)
INSERT KPO_JOC_Months(Attr_RecordID, Attr_Month, showInAttr, showInSearch) VALUES (12, N'12 - December', 1, 1)
GO
SET IDENTITY_INSERT KPO_JOC_Months OFF
GO