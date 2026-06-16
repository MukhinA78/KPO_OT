DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

INSERT @Tmp SELECT 51200, N'KPO_ConCom_Document_Types', 0
INSERT @Tmp SELECT 51202, N'KPO_ConCom_Statuses', 0
INSERT @Tmp SELECT 51203, N'KPO_ConCom_Years', 0
INSERT @Tmp SELECT 51204, N'KPO_ConCom_EMail_Subjects', 0

SET IDENTITY_INSERT [PMEDocs_DictionariesList] ON

MERGE INTO [PMEDocs_DictionariesList] wt
	USING @Tmp t
	ON wt.TableName = t.TableName
	WHEN MATCHED THEN 
		UPDATE SET wt.DictType = t.DictType
	WHEN NOT MATCHED THEN
		INSERT
			([ID], [TableName], [DictType])
		VALUES
			(t.[ID], t.[TableName], t.[DictType]);

SET IDENTITY_INSERT [PMEDocs_DictionariesList] OFF