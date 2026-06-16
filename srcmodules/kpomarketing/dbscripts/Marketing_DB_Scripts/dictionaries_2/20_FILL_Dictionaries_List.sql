DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

INSERT @Tmp SELECT 33006, N'KPO_Marketing_AOA_PowerOfAttorney', 0
INSERT @Tmp SELECT 33007, N'KPO_Marketing_AOA_Contractor', 0
INSERT @Tmp SELECT 33008, N'KPO_Marketing_AOA_ContractNumber', 0
INSERT @Tmp SELECT 33009, N'KPO_Marketing_ActsPeriod', 0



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









