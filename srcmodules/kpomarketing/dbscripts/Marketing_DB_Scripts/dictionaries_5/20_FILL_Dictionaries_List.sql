DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)


INSERT @Tmp SELECT 33015, N'KPO_Marketing_MFP_CompanyCPC', 0
INSERT @Tmp SELECT 33016, N'KPO_Marketing_MFP_CompanySub', 0
INSERT @Tmp SELECT 33017, N'KPO_Marketing_MFP_Sender', 0
INSERT @Tmp SELECT 33018, N'KPO_Marketing_MFP_Receiver', 0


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