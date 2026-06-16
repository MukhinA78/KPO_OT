DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

INSERT @Tmp SELECT 33010, N'KPO_Marketing_CS_Company', 0
INSERT @Tmp SELECT 33011, N'KPO_Marketing_SI_Company', 0
INSERT @Tmp SELECT 33012, N'KPO_Marketing_MFP_Copy', 0
INSERT @Tmp SELECT 33013, N'KPO_Marketing_SI_Direction', 0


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








