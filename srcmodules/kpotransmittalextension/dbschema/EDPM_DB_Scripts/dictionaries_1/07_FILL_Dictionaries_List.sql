DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

INSERT @Tmp SELECT 50000, N'KPO_EDPM_DocumentClasses', 0
INSERT @Tmp SELECT 50001, N'KPO_EDPM_EcmStatuses', 0
INSERT @Tmp SELECT 50002, N'KPO_EDPM_RevisionNumbers', 0
INSERT @Tmp SELECT 50003, N'KPO_EDPM_IssueReasons', 0
INSERT @Tmp SELECT 50004, N'KPO_EDPM_PurchaseOrders', 0
INSERT @Tmp SELECT 50005, N'KPO_EDPM_ReturnCodes', 0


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
