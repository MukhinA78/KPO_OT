DECLARE @Tmp TABLE(DictId numeric(10,0), InternalAttrName nvarchar(32),InternalDataType nvarchar(64)
		,DisplayOrder int,IsFiltering bit,IsShowInTable bit,IsShowInChoice bit,IsShowInAttribute bit,AttrDisplayType int
		,AttrValuesDivider nvarchar(16),IsOrdering bit,IsAPrimaryKey bit,refDictId numeric(10,0),refSubtypeId numeric(10,0),IsRequired bit,IsShowInFacet bit, SortOrder int)

-- KPO_Warehouse_Contracts
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'),
		InternalAttrName=N'Attr_VendorName', InternalDataType=N'String', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'),
		InternalAttrName=N'Attr_Description', InternalDataType=N'String', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'),
		InternalAttrName=N'Attr_COCNum', InternalDataType=N'String', 
		DisplayOrder=0,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'),
		InternalAttrName=N'Attr_Prefix', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=2
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'),
		InternalAttrName=N'Attr_PONum', InternalDataType=N'String', 
		DisplayOrder=2,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'/',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=3
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'),
		InternalAttrName=N'Attr_VendorNum', InternalDataType=N'String', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'),
		InternalAttrName=N'Attr_Department', InternalDataType=N'String', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000

-- KPO_Warehouse_COCs
/*
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_COCs'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_COCs'),
		InternalAttrName=N'Attr_Description', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_COCs'),
		InternalAttrName=N'Attr_Prefix', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_COCs'),
		InternalAttrName=N'Attr_Num', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_COCs'),
		InternalAttrName=N'Attr_FinNum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_COCs'),
		InternalAttrName=N'Attr_CustNum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_COCs'),
		InternalAttrName=N'Attr_Department', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
*/
-- KPO_Warehouse_PO_LINES_Cascade
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_PO_LINES_Cascade'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0, SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_PO_LINES_Cascade'),
		InternalAttrName=N'Attr_COCNum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1, SortOrder = 1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_PO_LINES_Cascade'),
		InternalAttrName=N'Attr_PONum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1, SortOrder = 2
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_PO_LINES_Cascade'),
		InternalAttrName=N'Attr_POLineNum', InternalDataType=N'Integer', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N' - ',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1, SortOrder = 3
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_PO_LINES_Cascade'),
		InternalAttrName=N'Attr_ItemNum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1, SortOrder = 4
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_PO_LINES_Cascade'),
		InternalAttrName=N'Attr_ItemDescription', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1, SortOrder = 5
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_PO_LINES_Cascade'),
		InternalAttrName=N'Attr_OrdUnit', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1, SortOrder = 6
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_PO_LINES_Cascade'),
		InternalAttrName=N'Attr_OrdQty', InternalDataType=N'Integer', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1, SortOrder = 7

-- KPO_Warehouse_Materials_Cascade
/*
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Materials_Cascade'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Materials_Cascade'),
		InternalAttrName=N'Attr_ItemNum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Materials_Cascade'),
		InternalAttrName=N'Attr_ItemDescription', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=10000
*/
-- KPO_Warehouse_BATCH

INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_COCNum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_PONum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=2
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_Batch', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=3
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_POLineNum', InternalDataType=N'Integer', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=4
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_HeatNum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=5
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_SerialNum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=6
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_DeliveryNote', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=7
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_ShipInvoice', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=8
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_CertAvail', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=9
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_OrderNum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=10
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_ItemNum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=11

INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_StorageLocation', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=12


-- KPO_Warehouse_DELIVERY_NOTE
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_V_Warehouse_DELIVERY_NOTE'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_V_Warehouse_DELIVERY_NOTE'),
		InternalAttrName=N'Attr_PONum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_V_Warehouse_DELIVERY_NOTE'),
		InternalAttrName=N'Attr_DeliveryNote', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=2

-- KPO_Warehouse_SHIP_INVOICE
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_V_Warehouse_SHIP_INVOICE'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0,SortOrder=10000
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_V_Warehouse_SHIP_INVOICE'),
		InternalAttrName=N'Attr_PONum', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_V_Warehouse_SHIP_INVOICE'),
		InternalAttrName=N'Attr_ShipInvoice', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1,SortOrder=2

INSERT INTO [PMEDocs_DictionariesAttrs]
	([DictId],[InternalAttrName],[InternalDataType],[DisplayOrder],[IsFiltering],[IsShowInTable],[IsShowInChoice],[IsShowInAttribute]
	,[AttrDisplayType],[AttrValuesDivider],[IsOrdering],[IsAPrimaryKey],[refDictId],[refSubtypeId],[IsRequired],[IsShowInFacet],SortOrder)
select
	t.[DictId],t.[InternalAttrName],t.[InternalDataType],t.[DisplayOrder],t.[IsFiltering],t.[IsShowInTable],t.[IsShowInChoice],t.[IsShowInAttribute]
	,t.[AttrDisplayType],t.[AttrValuesDivider],t.[IsOrdering],t.[IsAPrimaryKey],t.[refDictId],t.[refSubtypeId],t.[IsRequired],t.[IsShowInFacet],t.SortOrder from @Tmp t