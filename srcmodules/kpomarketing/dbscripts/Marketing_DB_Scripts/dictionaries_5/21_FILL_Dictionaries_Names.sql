
DECLARE @Tmp TABLE(ID numeric(10,0), DictName NVARCHAR(256), DictDescr NVARCHAR(1028), languageCode nvarchar(11))


---- KPO_Marketing_MFP_CompanyCPC
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_MFP_CompanyCPC'), 
		N'Marketing MFP CompanyCPC', 
		N'Marketing MFP CompanyCPC', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_MFP_CompanyCPC'), 
		N'Marketing MFP CompanyCPC', 
		N'Marketing MFP CompanyCPC', 
		N'_ru_RU'
				
---- KPO_Marketing_MFP_CompanySub
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_MFP_CompanySub'), 
		N'Marketing MFP CompanySub', 
		N'Marketing MFP CompanySub', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_MFP_CompanySub'), 
		N'Marketing MFP CompanySub', 
		N'Marketing MFP CompanySub', 
		N'_ru_RU'
				
---- KPO_Marketing_MFP_Sender
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_MFP_Sender'), 
		N'Marketing MFP Sender', 
		N'Marketing MFP Sender', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_MFP_Sender'), 
		N'Marketing MFP Sender', 
		N'Marketing MFP Sender',  
		N'_ru_RU'
				
---- KPO_Marketing_MFP_Receiver
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_MFP_Receiver'), 
		N'Marketing MFP Receiver', 
		N'Marketing MFP Receiver',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_MFP_Receiver'), 
		N'Marketing MFP Receiver',
		N'Marketing MFP Receiver', 
		N'_ru_RU'
		
		
MERGE INTO [PMEDocs_DictNames] wt
	USING @Tmp t
	ON wt.ID = t.ID	and wt.languageCode = t.languageCode
	WHEN MATCHED THEN 
		UPDATE SET wt.DictName = t.DictName, wt.DictDescr = t.DictDescr
	WHEN NOT MATCHED THEN
		INSERT
			([ID], [DictName], [DictDescr], [languageCode])
		VALUES
			(t.[ID], t.[DictName], t.[DictDescr], t.[languageCode]);	


