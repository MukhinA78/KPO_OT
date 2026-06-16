
truncate table [KPO_Marketing_MFP_Receiver]

SET IDENTITY_INSERT [KPO_Marketing_MFP_Receiver] ON

INSERT INTO [dbo].[KPO_Marketing_MFP_Receiver] ([Attr_RecordID], [Attr_NameEng], [Attr_NameRus], [Attr_PositionEng], [Attr_PositionRus]) 
VALUES (1, N'Simone Zilocchi', N'Симоне Цилокки', N'Financial Controller', N'Управляющему финансами')
INSERT INTO [dbo].[KPO_Marketing_MFP_Receiver] ([Attr_RecordID], [Attr_NameEng], [Attr_NameRus], [Attr_PositionEng], [Attr_PositionRus]) 
VALUES (2, N'Askhat Abeldinov', N'Асхату Абельдинову', N'Financial Accounting and Reporting Manager', N'Начальнику отдела по финансовому учету и отчетности')
INSERT INTO [dbo].[KPO_Marketing_MFP_Receiver] ([Attr_RecordID], [Attr_NameEng], [Attr_NameRus], [Attr_PositionEng], [Attr_PositionRus]) 
VALUES (3, N'Ardak Utegulov', N'Ардаку Утегулову', N'Financial Reporting and Management Information Manager', N'Менеджеру финансовой отчетности и управленческой информации')

SET IDENTITY_INSERT [KPO_Marketing_MFP_Receiver] OFF						