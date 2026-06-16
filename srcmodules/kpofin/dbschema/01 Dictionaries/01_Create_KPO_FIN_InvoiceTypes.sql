CREATE TABLE KPO_FIN_InvoiceTypes (
	Attr_RecordID numeric(10) IDENTITY,
	Attr_Code nvarchar(10) NOT NULL,
	Attr_InvoiceType nvarchar(50) NOT NULL,
	showInAttr int NULL DEFAULT (1),
	showInSearch int NULL DEFAULT (1),
	CONSTRAINT PK_FIN_InvoiceTypes PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_FIN_InvoiceTypes ON
GO
INSERT KPO_FIN_InvoiceTypes(Attr_RecordID, Attr_Code, Attr_InvoiceType, showInAttr, showInSearch) VALUES (1, N'CNT', N'Contract n/a', 1, 1)
INSERT KPO_FIN_InvoiceTypes(Attr_RecordID, Attr_Code, Attr_InvoiceType, showInAttr, showInSearch) VALUES (2, N'MTR', N'Materials', 1, 1)
INSERT KPO_FIN_InvoiceTypes(Attr_RecordID, Attr_Code, Attr_InvoiceType, showInAttr, showInSearch) VALUES (3, N'SRV', N'Service', 1, 1)
GO
SET IDENTITY_INSERT KPO_FIN_InvoiceTypes OFF
GO