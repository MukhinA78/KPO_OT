
truncate table [KPO_Marketing_MFP_CompanySub]
SET IDENTITY_INSERT [KPO_Marketing_MFP_CompanySub] ON
INSERT INTO [dbo].[KPO_Marketing_MFP_CompanySub] ([Attr_RecordID], [Attr_CompanyNameEng], [Attr_CompanyNameRus], [Attr_ContractId], [Attr_ContractDate]) 
VALUES (1, N'Argus Rus Limited', N'Аргус Рус Лимитед', N'AP/Y/20/0291N', convert(date, '27.03.2020', 104))
INSERT INTO [dbo].[KPO_Marketing_MFP_CompanySub] ([Attr_RecordID], [Attr_CompanyNameEng], [Attr_CompanyNameRus], [Attr_ContractId], [Attr_ContractDate]) 
VALUES (2, N'ENERGY INTELLIGENCE GROUP INC.', N'ENERGY INTELLIGENCE GROUP INC.', N'AP/Y/20/1034', convert(date, '19.11.2020', 104))
INSERT INTO [dbo].[KPO_Marketing_MFP_CompanySub] ([Attr_RecordID], [Attr_CompanyNameEng], [Attr_CompanyNameRus], [Attr_ContractId], [Attr_ContractDate]) 
VALUES (3, N'Falcon Shipping Agency Inc.', N'Falcon Shipping Agency Inc.', N'AP/Y/08/1273U', convert(date, '08.02.2008', 104))
INSERT INTO [dbo].[KPO_Marketing_MFP_CompanySub] ([Attr_RecordID], [Attr_CompanyNameEng], [Attr_CompanyNameRus], [Attr_ContractId], [Attr_ContractDate]) 
VALUES (4, N'INFORMATION ANALYSIS CENTRE OF OIL AND GAS JSC', N'АО «ИНФОРМАЦИОННО-АНАЛИТИЧЕСКИЙ ЦЕНТР НЕФТИ И ГАЗА»', N'AP/Y/20/0768', convert(date, '12.09.2020', 104))
INSERT INTO [dbo].[KPO_Marketing_MFP_CompanySub] ([Attr_RecordID], [Attr_CompanyNameEng], [Attr_CompanyNameRus], [Attr_ContractId], [Attr_ContractDate]) 
VALUES (5, N'S&P Global', N'S&P Global', N'AP/Y/18/1325', convert(date, '01.02.2019', 104))
INSERT INTO [dbo].[KPO_Marketing_MFP_CompanySub] ([Attr_RecordID], [Attr_CompanyNameEng], [Attr_CompanyNameRus], [Attr_ContractId], [Attr_ContractDate]) 
VALUES (6, N'WOOD MACKENZIE LTD', N'WOOD MACKENZIE LTD', N'AP/Y/21/0502', convert(date, '26.05.2021', 104))
SET IDENTITY_INSERT [KPO_Marketing_MFP_CompanySub] OFF

