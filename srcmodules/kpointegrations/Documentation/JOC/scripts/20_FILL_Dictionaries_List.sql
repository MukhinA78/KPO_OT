DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

INSERT @Tmp SELECT 30100, N'KPO_JOC_DocumentTypes', 0
INSERT @Tmp SELECT 30101, N'KPO_JOC_ProjectTypes', 0
INSERT @Tmp SELECT 30102, N'KPO_JOC_ProjectNames', 0
INSERT @Tmp SELECT 30103, N'KPO_JOC_Subjects', 0
INSERT @Tmp SELECT 30104, N'KPO_JOC_PreparedBy', 0
INSERT @Tmp SELECT 30105, N'KPO_JOC_Years', 0
INSERT @Tmp SELECT 30106, N'KPO_JOC_Months', 0
INSERT @Tmp SELECT 30107, N'KPO_JOC_Quarters', 0
INSERT @Tmp SELECT 30108, N'KPO_JOC_ReportingPeriods', 0
INSERT @Tmp SELECT 30109, N'KPO_JOC_ReportTitles', 0
INSERT @Tmp SELECT 30110, N'KPO_JOC_SubmittedTo', 0
INSERT @Tmp SELECT 30111, N'KPO_JOC_CorrespondenceTypes', 0
INSERT @Tmp SELECT 30112, N'KPO_JOC_BudgetRevisions', 0
INSERT @Tmp SELECT 30113, N'KPO_JOC_BudgetDiscussions', 0
INSERT @Tmp SELECT 30114, N'KPO_JOC_BudgetType', 0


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

