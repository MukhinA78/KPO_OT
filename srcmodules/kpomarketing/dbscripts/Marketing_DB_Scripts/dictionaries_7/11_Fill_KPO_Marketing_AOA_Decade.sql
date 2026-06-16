
truncate table [KPO_Marketing_AOA_Decade]
SET IDENTITY_INSERT [KPO_Marketing_AOA_Decade] ON
INSERT INTO [dbo].[KPO_Marketing_AOA_Decade] ([Attr_RecordID], [Attr_DecadeName], [Attr_DecadeValue], [Attr_DecadeValueEng]) 
VALUES (1, N'I (1-10 days of month)', N'первые', N'first')
INSERT INTO [dbo].[KPO_Marketing_AOA_Decade] ([Attr_RecordID], [Attr_DecadeName], [Attr_DecadeValue], [Attr_DecadeValueEng]) 
VALUES (2, N'II (11-20 days of month)', N'вторые', N'second')
INSERT INTO [dbo].[KPO_Marketing_AOA_Decade] ([Attr_RecordID], [Attr_DecadeName], [Attr_DecadeValue], [Attr_DecadeValueEng]) 
VALUES (3, N'III (21-last day of month)', N'третьи', N'third')

SET IDENTITY_INSERT [KPO_Marketing_AOA_Decade] OFF