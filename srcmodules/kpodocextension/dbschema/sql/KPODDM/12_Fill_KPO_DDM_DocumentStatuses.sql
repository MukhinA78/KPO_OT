truncate table [KPO_DDM_DocumentStatuses]
SET IDENTITY_INSERT [KPO_DDM_DocumentStatuses] ON
INSERT INTO [dbo].[KPO_DDM_DocumentStatuses] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (1,N'Active',N'The document is current, included in the DDM matrix and Roles are assigned.')
INSERT INTO [dbo].[KPO_DDM_DocumentStatuses] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (2,N'Pending Review',N'The document has been added, but the role assignment procedure has not yet been completed.')
INSERT INTO [dbo].[KPO_DDM_DocumentStatuses] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (3,N'Deleted',N'Excluded from the current DDM matrix, but stored as an archive record. Does not participate in work processes.')
SET IDENTITY_INSERT [KPO_DDM_DocumentStatuses] OFF
