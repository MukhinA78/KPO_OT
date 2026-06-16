CREATE TABLE KPO_Warehouse_ICMapping (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_FromCategory int NOT NULL,
  Attr_FromAttr int NOT NULL,
  Attr_ToCategory int NOT NULL,
  Attr_ToAttr int NOT NULL,
  Attr_ToFieldName nvarchar(100) NULL,
  Attr_Delimiter nvarchar(2) NULL,
  Attr_Description nvarchar(100) NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_KPO_Warehouse_ICMapping PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO


SET IDENTITY_INSERT KPO_Warehouse_ICMapping ON
GO
INSERT KPO_Warehouse_ICMapping(Attr_RecordID, Attr_FromCategory, Attr_FromAttr, Attr_ToCategory, Attr_ToAttr, Attr_ToFieldName, Attr_Delimiter, Attr_Description, showInAttr, showInSearch) VALUES (1, 7058190, 10, 422985, 5, N'Attr_Code', NULL, N'Document Type - Dictionary attribute - KPO_Warehouse_DocumentTypes - Required', 1, 1)
INSERT KPO_Warehouse_ICMapping(Attr_RecordID, Attr_FromCategory, Attr_FromAttr, Attr_ToCategory, Attr_ToAttr, Attr_ToFieldName, Attr_Delimiter, Attr_Description, showInAttr, showInSearch) VALUES (2, 7058190, 7, 422985, 4, NULL, NULL, N'Old Number - Text: Field', 1, 1)
INSERT KPO_Warehouse_ICMapping(Attr_RecordID, Attr_FromCategory, Attr_FromAttr, Attr_ToCategory, Attr_ToAttr, Attr_ToFieldName, Attr_Delimiter, Attr_Description, showInAttr, showInSearch) VALUES (3, 7058190, 4, 422985, 8, NULL, NULL, N'PID - Text: Field ', 1, 1)
INSERT KPO_Warehouse_ICMapping(Attr_RecordID, Attr_FromCategory, Attr_FromAttr, Attr_ToCategory, Attr_ToAttr, Attr_ToFieldName, Attr_Delimiter, Attr_Description, showInAttr, showInSearch) VALUES (4, 7058190, 5, 422985, 20, N'Attr_WoNum', NULL, N'WO Number - Dictionary attribute - KPO_Warehouse_Workorders', 1, 1)
INSERT KPO_Warehouse_ICMapping(Attr_RecordID, Attr_FromCategory, Attr_FromAttr, Attr_ToCategory, Attr_ToAttr, Attr_ToFieldName, Attr_Delimiter, Attr_Description, showInAttr, showInSearch) VALUES (5, 7058190, 6, 422985, 33, N'Attr_PO', N';', N'PO - Dictionary multiply attribute - KPO_Warehouse_PO', 1, 1)
INSERT KPO_Warehouse_ICMapping(Attr_RecordID, Attr_FromCategory, Attr_FromAttr, Attr_ToCategory, Attr_ToAttr, Attr_ToFieldName, Attr_Delimiter, Attr_Description, showInAttr, showInSearch) VALUES (6, 7058190, 8, 422985, 34, N'Attr_Itemnum', N';', N'Materials - Dictionary multiply attribute - KPO_Warehouse_Materials', 1, 1)

GO
SET IDENTITY_INSERT KPO_Warehouse_ICMapping OFF
GO