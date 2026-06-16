truncate table [KPO_DDM_Roles]
SET IDENTITY_INSERT [KPO_DDM_Roles] ON
INSERT INTO [dbo].[KPO_DDM_Roles] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (1,N'A',N'Approver')
INSERT INTO [dbo].[KPO_DDM_Roles] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (2,N'R',N'Reviewer')
INSERT INTO [dbo].[KPO_DDM_Roles] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (3,N'I',N'For Information')
SET IDENTITY_INSERT [KPO_DDM_Roles] OFF