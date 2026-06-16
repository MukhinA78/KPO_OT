
CREATE TABLE KPO_FIN_InvoiceReferenceDocumentTypes (
	Attr_RecordID numeric(10) IDENTITY,
	Attr_Type nvarchar(10) NOT NULL,
	showInAttr int NULL DEFAULT (1),
	showInSearch int NULL DEFAULT (1),
	CONSTRAINT PK_KPO_FIN_InvoiceReferenceDocumentTypes PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_FIN_InvoiceReferenceDocumentTypes ON
GO
INSERT KPO_FIN_InvoiceReferenceDocumentTypes(Attr_RecordID, Attr_Type, showInAttr, showInSearch) VALUES (1, N'Invoice', 1, 1)
INSERT KPO_FIN_InvoiceReferenceDocumentTypes(Attr_RecordID, Attr_Type, showInAttr, showInSearch) VALUES (2, N'AoA/SES', 1, 1)
INSERT KPO_FIN_InvoiceReferenceDocumentTypes(Attr_RecordID, Attr_Type, showInAttr, showInSearch) VALUES (3, N'DN', 1, 1)
INSERT KPO_FIN_InvoiceReferenceDocumentTypes(Attr_RecordID, Attr_Type, showInAttr, showInSearch) VALUES (4, N'MRR', 1, 1)
INSERT KPO_FIN_InvoiceReferenceDocumentTypes(Attr_RecordID, Attr_Type, showInAttr, showInSearch) VALUES (5, N'MRR 107', 1, 1)
GO
SET IDENTITY_INSERT KPO_FIN_InvoiceReferenceDocumentTypes OFF
GO