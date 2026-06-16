CREATE TABLE KPO_FIN_AstanaInvoiceStatuses (
	Attr_RecordID numeric(10) IDENTITY,
	Attr_Status nvarchar(50) NOT NULL,
	showInAttr int NULL DEFAULT (1),
	showInSearch int NULL DEFAULT (1),
	CONSTRAINT PK_FIN_AstanaInvoiceStatuses PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_FIN_AstanaInvoiceStatuses ON
GO
INSERT KPO_FIN_AstanaInvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (6, N'New Invoice', 1, 1)
INSERT KPO_FIN_AstanaInvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (10, N'To Treasury', 1, 1)
INSERT KPO_FIN_AstanaInvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (16, N'Completed', 1, 1)
INSERT KPO_FIN_AstanaInvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (24, N'To Archive', 1, 1)
INSERT KPO_FIN_AstanaInvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (3, N'To Accountants', 1, 1)
INSERT KPO_FIN_AstanaInvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (2, N'Cost controller', 1, 1)
GO
SET IDENTITY_INSERT KPO_FIN_AstanaInvoiceStatuses OFF
GO