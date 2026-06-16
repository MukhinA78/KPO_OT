DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

INSERT @Tmp SELECT 47008, N'KPO_HR_E_Jobs', 0
INSERT @Tmp SELECT 47009, N'KPO_HR_E_Departments', 0
INSERT @Tmp SELECT 47010, N'KPO_HR_E_Divisions', 0
INSERT @Tmp SELECT 47011, N'KPO_HR_E_ContractTypes', 0
INSERT @Tmp SELECT 47012, N'KPO_HR_E_Companies', 0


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

