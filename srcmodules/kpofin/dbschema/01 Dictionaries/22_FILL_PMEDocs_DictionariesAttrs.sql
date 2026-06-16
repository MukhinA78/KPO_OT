DECLARE @Tmp TABLE(DictId numeric(10,0), InternalAttrName nvarchar(32),InternalDataType nvarchar(64)
		,DisplayOrder int,IsFiltering bit,IsShowInTable bit,IsShowInChoice bit,IsShowInAttribute bit,AttrDisplayType int
		,AttrValuesDivider nvarchar(16),IsOrdering bit,IsAPrimaryKey bit,refDictId numeric(10,0),refSubtypeId numeric(10,0),IsRequired bit,IsShowInFacet bit)

-- KPO_FIN_InvoiceTypes
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceTypes'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceTypes'),
		InternalAttrName=N'Attr_Code', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceTypes'),
		InternalAttrName=N'Attr_InvoiceType', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1

-- KPO_FIN_InvoiceStatuses
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceStatuses'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceStatuses'),
		InternalAttrName=N'Attr_Status', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
		
-- KPO_FIN_AstanaInvoiceStatuses
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_AstanaInvoiceStatuses'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_AstanaInvoiceStatuses'),
		InternalAttrName=N'Attr_Status', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
		
--KPO_FIN_InvoiceReasons
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceReasons'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceReasons'),
		InternalAttrName=N'Attr_Reason', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
		
--KPO_FIN_InvoiceDepartments
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceDepartments'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceDepartments'),
		InternalAttrName=N'Attr_Code', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceDepartments'),
		InternalAttrName=N'Attr_Department', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceDepartments'),
		InternalAttrName=N'Attr_Inv_Owner_GroupID', InternalDataType=N'UserAndGroups',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1

--KPO_FIN_InvoiceBinVendors
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceBinVendors'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceBinVendors'),
		InternalAttrName=N'VendorID', InternalDataType=N'Integer',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceBinVendors'),
		InternalAttrName=N'VendorName', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
		
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceBinVendors'),
		InternalAttrName=N'BusID', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1
		
-- KPO_FIN_InvoiceReferenceDocumentTypes
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceReferenceDocumentTypes'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceReferenceDocumentTypes'),
		InternalAttrName=N'Attr_Type', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
		
-- KPO_FIN_InvoiceYears
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceYears'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_InvoiceYears'),
		InternalAttrName=N'Attr_Year', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
		
INSERT INTO [PMEDocs_DictionariesAttrs]
	([DictId],[InternalAttrName],[InternalDataType],[DisplayOrder],[IsFiltering],[IsShowInTable],[IsShowInChoice],[IsShowInAttribute]
	,[AttrDisplayType],[AttrValuesDivider],[IsOrdering],[IsAPrimaryKey],[refDictId],[refSubtypeId],[IsRequired],[IsShowInFacet])
select
	t.[DictId],t.[InternalAttrName],t.[InternalDataType],t.[DisplayOrder],t.[IsFiltering],t.[IsShowInTable],t.[IsShowInChoice],t.[IsShowInAttribute]
	,t.[AttrDisplayType],t.[AttrValuesDivider],t.[IsOrdering],t.[IsAPrimaryKey],t.[refDictId],t.[refSubtypeId],t.[IsRequired],t.[IsShowInFacet] from @Tmp t
