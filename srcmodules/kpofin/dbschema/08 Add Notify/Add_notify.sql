ALTER TABLE dbo.KPO_FIN_CategoriesOfMemo
  ADD  Attr_Notify nvarchar(max)
GO

DECLARE @Tmp TABLE(DictId numeric(10,0), InternalAttrName nvarchar(32),InternalDataType nvarchar(64)
		,DisplayOrder int,IsFiltering bit,IsShowInTable bit,IsShowInChoice bit,IsShowInAttribute bit,AttrDisplayType int
		,AttrValuesDivider nvarchar(16),IsOrdering bit,IsAPrimaryKey bit,refDictId numeric(10,0),refSubtypeId numeric(10,0),IsRequired bit,IsShowInFacet bit)

-- KPO_FIN_CategoriesOfMemo

INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_CategoriesOfMemo'),
		InternalAttrName=N'Attr_Notify', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1


INSERT INTO [PMEDocs_DictionariesAttrs]
	([DictId],[InternalAttrName],[InternalDataType],[DisplayOrder],[IsFiltering],[IsShowInTable],[IsShowInChoice],[IsShowInAttribute]
	,[AttrDisplayType],[AttrValuesDivider],[IsOrdering],[IsAPrimaryKey],[refDictId],[refSubtypeId],[IsRequired],[IsShowInFacet])
select
	t.[DictId],t.[InternalAttrName],t.[InternalDataType],t.[DisplayOrder],t.[IsFiltering],t.[IsShowInTable],t.[IsShowInChoice],t.[IsShowInAttribute]
	,t.[AttrDisplayType],t.[AttrValuesDivider],t.[IsOrdering],t.[IsAPrimaryKey],t.[refDictId],t.[refSubtypeId],t.[IsRequired],t.[IsShowInFacet] from @Tmp t

	
DECLARE @Tmp1 TABLE(ID numeric(10,0),AttrName nvarchar(256),languageCode nvarchar(11))


-- KPO_FIN_CategoriesOfMemo
INSERT @Tmp1 SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Notify'
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_FIN_CategoriesOfMemo')),
		N'Notify',N'_en_US'
INSERT @Tmp1 SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Priority' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_FIN_CategoriesOfMemo')),
		N'Notify',N'_ru_RU'

--SET IDENTITY_INSERT [PMEDocs_AttrNames] ON
MERGE INTO [PMEDocs_AttrNames] wt
	USING @Tmp1 t
	ON wt.ID = t.ID and wt.languageCode = t.languageCode
	WHEN MATCHED THEN
	UPDATE SET wt.[AttrName] = t.[AttrName]
	WHEN NOT MATCHED THEN
		INSERT
			([ID]
			,[AttrName]
			,[languageCode])
		VALUES
			(t.[ID]
			,t.[AttrName]
			,t.[languageCode]);
--SET IDENTITY_INSERT [PMEDocs_AttrNames] OFF

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'MukasG@kpo.kz; KulikS@kpo.kz; Initiator'
where Attr_MemoCategory = N'Retention'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'MukasG@kpo.kz; KulikS@kpo.kz; IskalNu@kpo.kz; BayekT@kpo.kz; Initiator'
where Attr_MemoCategory = N'Corporate Card (Payment to, replenishment)'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'UtepbR@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz; KhussAl@kpo.kz; UtegeN@kpo.kz; KhamiN@kpo.kz; BekteD@kpo.kz; IskalNu@kpo.kz; Initiator'
where Attr_MemoCategory = N'Tax payments'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'UtepbR@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz; KhussAl@kpo.kz; UtegeN@kpo.kz; KhamiN@kpo.kz, BekteD@kpo.kz; IskalNu@kpo.kz; Initiator'
where Attr_MemoCategory = N'HR memorandums'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'UtepbR@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz; UtegeN@kpo.kz; KhamiN@kpo.kz; Initiator'
where Attr_MemoCategory = N'Enviroment, Land, fines, duties'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'UtepbR@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz;  UtegeN@kpo.kz; IskalNu@kpo.kz; BayekT@kpo.kz; Initiator'
where Attr_MemoCategory = N'IT&T equipment damage (KPO employee)'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'MukasG@kpo.kz; KulikS@kpo.kz'
where Attr_MemoCategory = N'Invoices'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'MukasG@kpo.kz; KulikS@kpo.kz'
where Attr_MemoCategory = N'Customs declarations'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'TukhvG@kpo.kz; BekteD@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz; KuyusA@kpo.kz; KhussAl@kpo.kz; ShimaI@kpo.kz; Initiator'
where Attr_MemoCategory = N'Quality Bank (payment)'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'TukhvG@kpo.kz; KuyusA@kpo.kz; ShimaI@kpo.kz; AbiloA@kpo.kz; BakhtD@kpo.kz; Initiator'
where Attr_MemoCategory = N'Quality Bank (offset only)'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'SarseV@kpo.kz; UtepbR@kpo.kz; TukhvG@kpo.kz; BekteD@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz; KuyusA@kpo.kz; KhussAl@kpo.kz; ShimaI@kpo.kz; UtegeN@kpo.kz; KhamiN@kpo.kz; Initiator'
where Attr_MemoCategory = N'CPC/KTO'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'SarseV@kpo.kz;  TukhvG@kpo.kz; BekteD@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz; KuyusA@kpo.kz; KhussAl@kpo.kz; ShimaI@kpo.kz; Initiator'
where Attr_MemoCategory = N'Distribution/RoK Share'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'SarseV@kpo.kz; UtepbR@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz; KuyusA@kpo.kz;  UtegeN@kpo.kz; KhamiN@kpo.kz; Initiator'
where Attr_MemoCategory = N'PSA salary'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'FC; SarseV@kpo.kz; UtepbR@kpo.kz; Initiator; MukasG@kpo.kz; KulikS@kpo.kz'
where Attr_MemoCategory = N'Acceleration payment /prior due date'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'FC; SarseV@kpo.kz; UtepbR@kpo.kz;  MukasG@kpo.kz; KulikS@kpo.kz; Initiator'
where Attr_MemoCategory = N'Out of contract payment request'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'FC; UtepbR@kpo.kz; AbeldA@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz; Initiator'
where Attr_MemoCategory = N'Compensation received from 3rd parties'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'FC; UtepbR@kpo.kz; AbeldA@kpo.kz;  MukasG@kpo.kz; KulikS@kpo.kz; Initiator'
where Attr_MemoCategory = N'IT&T equipment damage (KPO Contractor)'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'AbeldA@kpo.kz; KalimE@kpo.kz; AbiloA@kpo.kz; BakhtD@kpo.kz; SarseV@kpo.kz; KuyusA@kpo.kz; Initiator'
where Attr_MemoCategory = N'MKT Memo (BUYER)'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'FC; UtepbR@kpo.kz; AbeldA@kpo.kz; SarseV@kpo.kz; Initiator'
where Attr_MemoCategory = N'Payment as per Court Decision'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'AbeldA@kpo.kz; KalimE@kpo.kz; AbiloA@kpo.kz; BakhtD@kpo.kz; Initiator'
where Attr_MemoCategory = N'GL correction, write off'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'FC; SarseV@kpo.kz; TukhvG@kpo.kz; KuyusA@kpo.kz; ShimaI@kpo.kz; UtepbR@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz; Initiator'
where Attr_MemoCategory = N'Issues causes payment transaction revoke'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'FC; SarseV@kpo.kz; TukhvG@kpo.kz; KuyusA@kpo.kz; ShimaI@kpo.kz; BakisD@kpo.kz; Initiator'
where Attr_MemoCategory = N'Corporate cards limit increase'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'FC; SarseV@kpo.kz; TukhvG@kpo.kz; KuyusA@kpo.kz; ShimaI@kpo.kz;  UtepbR@kpo.kz; MukasG@kpo.kz; KulikS@kpo.kz; Initiator'
where Attr_MemoCategory = N'Bank Guarantee change of retention vice versa'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'FC; SarseV@kpo.kz; TukhvG@kpo.kz; KuyusA@kpo.kz; ShimaI@kpo.kz;  BakisD@kpo.kz; Initiator'
where Attr_MemoCategory = N'Bank Guarantee (to close, return)'

update KPO_FIN_CategoriesOfMemo
set Attr_Notify = N'SapieR@kpo.kz; MussiS@kpo.kz; KuyusA@kpo.kz; KostyA@kpo.kz; SarseV@kpo.kz; KuyusA@kpo.kz; BakisD@kpo.kz; AltynZ@kpo.kz; AmantMa@kpo.kz; GerasI@kpo.kz'
where Attr_MemoCategory = N'Salary to Treasury'