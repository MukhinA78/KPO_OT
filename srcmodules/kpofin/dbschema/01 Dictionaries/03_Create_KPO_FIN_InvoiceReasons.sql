CREATE TABLE KPO_FIN_InvoiceReasons (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_Reason nvarchar(50) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_FIN_InvoiceReasons PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_FIN_InvoiceReasons ON
GO
INSERT KPO_FIN_InvoiceReasons(Attr_RecordID, Attr_Reason, showInAttr, showInSearch) VALUES (1, N'AoA/DN Incorrect', 1, 1)
INSERT KPO_FIN_InvoiceReasons(Attr_RecordID, Attr_Reason, showInAttr, showInSearch) VALUES (2, N'CON not Released', 1, 1)
INSERT KPO_FIN_InvoiceReasons(Attr_RecordID, Attr_Reason, showInAttr, showInSearch) VALUES (3, N'Incorrect Entry', 1, 1)
INSERT KPO_FIN_InvoiceReasons(Attr_RecordID, Attr_Reason, showInAttr, showInSearch) VALUES (4, N'Invoice to be Re-issued', 1, 1)
INSERT KPO_FIN_InvoiceReasons(Attr_RecordID, Attr_Reason, showInAttr, showInSearch) VALUES (5, N'Mismatch in Backup', 1, 1)
INSERT KPO_FIN_InvoiceReasons(Attr_RecordID, Attr_Reason, showInAttr, showInSearch) VALUES (6, N'MRR is Missing', 1, 1)
INSERT KPO_FIN_InvoiceReasons(Attr_RecordID, Attr_Reason, showInAttr, showInSearch) VALUES (7, N'Waiting for MRR', 1, 1)
INSERT KPO_FIN_InvoiceReasons(Attr_RecordID, Attr_Reason, showInAttr, showInSearch) VALUES (8, N'Waiting for SES', 1, 1)
GO
SET IDENTITY_INSERT KPO_FIN_InvoiceReasons OFF
GO