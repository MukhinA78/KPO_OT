
truncate table [KPO_Marketing_MFP_Copy]
SET IDENTITY_INSERT [KPO_Marketing_MFP_Copy] ON
INSERT INTO [dbo].[KPO_Marketing_MFP_Copy] ([Attr_RecordID], [Attr_NameEng], [Attr_NameRus], [Attr_PositionEng], [Attr_PositionRus]) 
VALUES (1, N'Valeriya Sarsenova', N'Валерии Сарсеновой', N'Treasury Manager', N'Начальнику отдела казначейства')
INSERT INTO [dbo].[KPO_Marketing_MFP_Copy] ([Attr_RecordID], [Attr_NameEng], [Attr_NameRus], [Attr_PositionEng], [Attr_PositionRus]) 
VALUES (2, N'Rimma Utepbergenova', N'Римме Утепбергеновой', N'Accounts Payable Manager', N'Начальнику отдела по кредиторской задолженности')
INSERT INTO [dbo].[KPO_Marketing_MFP_Copy] ([Attr_RecordID], [Attr_NameEng], [Attr_NameRus], [Attr_PositionEng], [Attr_PositionRus]) 
VALUES (3, N'Ardak Utegulov', N'Ардаку Утегулову', N'Financial Reporting and Management Information Manager', N'Менеджер финансовой отчетности и управленческой информации')
SET IDENTITY_INSERT [KPO_Marketing_MFP_Copy] OFF
