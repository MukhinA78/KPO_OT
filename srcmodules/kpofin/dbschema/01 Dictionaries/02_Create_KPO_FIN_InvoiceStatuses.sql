CREATE TABLE KPO_FIN_InvoiceStatuses (
	Attr_RecordID numeric(10) IDENTITY,
	Attr_Status nvarchar(50) NOT NULL,
	showInAttr int NULL DEFAULT (1),
	showInSearch int NULL DEFAULT (1),
	CONSTRAINT PK_FIN_InvoiceStatuses PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO

SET IDENTITY_INSERT KPO_FIN_InvoiceStatuses ON
GO
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (2, N'For AP Manager Approval', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (4, N'For Approval SH', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (5, N'For Posting', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (6, N'New Invoice', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (10, N'To Treasury', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (12, N'MoA checked', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (14, N'Add supporting', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (16, N'Completed', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (24, N'To Archive', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (17, N'From User', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (18, N'Problem Invoice', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (19, N'Returned for correction', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (20, N'In process', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (21, N'Add codding and AoA', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (22, N'FI posting-cover sheet', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (23, N'FI posting-coded', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (25, N'Empty', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (26, N'Return to AP', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (27, N'Return to registrator', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (28, N'To Travel Request Store', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (29, N'To Travel Offset', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (31, N'Advance rejected', 1, 1)
INSERT KPO_FIN_InvoiceStatuses(Attr_RecordID, Attr_Status, showInAttr, showInSearch) VALUES (32, N'Cancelled', 1, 1)
GO
SET IDENTITY_INSERT KPO_FIN_InvoiceStatuses OFF
GO