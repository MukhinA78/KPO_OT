DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

--INSERT @Tmp SELECT 42030, N'KPO_FIN_InvoiceTypes', 0
--INSERT @Tmp SELECT 42031, N'KPO_FIN_InvoiceStatuses', 0
--INSERT @Tmp SELECT 42032, N'KPO_FIN_InvoiceReasons', 0
--INSERT @Tmp SELECT 42033, N'KPO_FIN_InvoiceDepartments', 0
--INSERT @Tmp SELECT 42034, N'KPO_FIN_InvoiceBinVendors', 0
--INSERT @Tmp SELECT 42035, N'KPO_FIN_InvoiceReferenceDocumentTypes', 0
--INSERT @Tmp SELECT 42036, N'KPO_FIN_InvoiceYears', 0
INSERT @Tmp SELECT 42037, N'KPO_FIN_AstanaInvoiceStatuses', 0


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

