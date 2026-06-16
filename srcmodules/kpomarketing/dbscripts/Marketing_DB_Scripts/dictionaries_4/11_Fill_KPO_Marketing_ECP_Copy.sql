
truncate table [KPO_Marketing_ECP_Copy]
SET IDENTITY_INSERT [KPO_Marketing_ECP_Copy] ON
INSERT INTO [dbo].[KPO_Marketing_ECP_Copy] ([Attr_RecordID], [Attr_NameEng], [Attr_NameRus], [Attr_PositionEng], [Attr_PositionRus]) 
VALUES (1, N'R. Utepbergenova', N'Р. Утепбергеновой', N'Accounts Payable Manager', N'Начальнику отдела по кредиторской задолженности')
SET IDENTITY_INSERT [KPO_Marketing_ECP_Copy] OFF
