DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

INSERT @Tmp SELECT 42020, N'KPO_Anaplan_Package_Types', 0
INSERT @Tmp SELECT 42021, N'KPO_Anaplan_Departments', 0
INSERT @Tmp SELECT 42022, N'KPO_Anaplan_Budget_Revisions', 0
INSERT @Tmp SELECT 42023, N'KPO_Anaplan_Years', 0
INSERT @Tmp SELECT 42024, N'KPO_Anaplan_Budget_Categories', 0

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