truncate table [KPO_DDM_MatrixStatuses]
SET IDENTITY_INSERT [KPO_DDM_MatrixStatuses] ON
INSERT INTO [dbo].[KPO_DDM_MatrixStatuses] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (1,N'Draft',N'The DDM matrix has been created but has not yet been launched into the process or the filling step without engineers has not been completed. Editing is available.')
INSERT INTO [dbo].[KPO_DDM_MatrixStatuses] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (2,N'In Progress',N'The DDM matrix has been sent to the disciplines, roles are being collected.')
INSERT INTO [dbo].[KPO_DDM_MatrixStatuses] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (3,N'Awaiting Approval',N'All disciplines have completed entering roles. Awaiting final EIS approval.')
INSERT INTO [dbo].[KPO_DDM_MatrixStatuses] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (4,N'Approved',N'The DDM matrix has been approved and can be used in EDPM processes. Editing is blocked.')
INSERT INTO [dbo].[KPO_DDM_MatrixStatuses] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (5,N'Cancelled',N'The process for this DDM matrix has been interrupted. Can be deleted if necessary.')
INSERT INTO [dbo].[KPO_DDM_MatrixStatuses] ([Attr_RecordID], [Attr_Code], [Attr_Description])
VALUES (6,N'Archived',N'The DDM matrix is in the archive, work on the project it has been completed. For viewing only. Only admin or EIS must manually send it to the Archived status.')
SET IDENTITY_INSERT [KPO_DDM_MatrixStatuses] OFF

