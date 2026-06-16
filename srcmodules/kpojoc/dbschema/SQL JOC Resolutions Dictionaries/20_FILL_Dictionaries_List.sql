DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

INSERT @Tmp SELECT 30200, N'KPO_JOC_Resolution_Document_Types', 0
INSERT @Tmp SELECT 30201, N'KPO_JOC_Resolution_Subjects', 0
INSERT @Tmp SELECT 30202, N'KPO_JOC_Resolution_Statuses', 0
INSERT @Tmp SELECT 30203, N'KPO_JOC_Resolution_Years', 0
INSERT @Tmp SELECT 30204, N'KPO_JOC_Resolution_EMail_Templates', 0
INSERT @Tmp SELECT 30205, N'KPO_JOC_Resolution_EMail_Subjects', 0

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









