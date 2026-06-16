DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

INSERT @Tmp SELECT 30210, N'KPO_CG_PoA_Years', 0
INSERT @Tmp SELECT 30211, N'KPO_CG_DoA_Years', 0
INSERT @Tmp SELECT 30212, N'KPO_CG_PoA_Types', 0
INSERT @Tmp SELECT 30213, N'KPO_CG_DoA_Types', 0
INSERT @Tmp SELECT 30214, N'KPO_CG_PoA_ApprovedBy', 0
INSERT @Tmp SELECT 30215, N'KPO_CG_DoA_ApprovedBy', 0
INSERT @Tmp SELECT 30216, N'KPO_CG_DoA_DirCom_Members', 0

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