package WAREHOUSEDOCS::NodeCallbacks::New

public Object CRTtoSAP inherits LLIAPI::NodeCallbacks

	override	Boolean	fEnabled = true
	override	List	fSubTypes = { 144 }
	override function Assoc CBCreate(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			createInfo,\
		Dynamic			context )
		
		Dynamic	apiError
		Assoc	rtnVal, catValues,
				attrData = Assoc{"fData":createInfo.fData, "fDefinitions":createInfo.fDefinitions}
		Boolean ok = true, isExistCat = false
		String	errMsg, batchPK
		Object	prgCtx = dapiCtx.fPrgCtx
		Assoc	ConstantsSettings	= CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'ConstantsSettings' )
		Assoc	CRTAgentSettings	 = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'CRTAgent' )
		Integer	batchMValue, DictionaryID
		
		//check category exists
		List itemCat
		for itemCat in Assoc.Keys(attrData.fData)
			if ConstantsSettings.fWarehouseCategoryIdNew in itemCat
				isExistCat  = true
				
				catValues = $SSCOMMON.Utils.GetAttrDefAndValues(attrData, ConstantsSettings.fWarehouseCategoryIdNew)
				if( isFeature( catValues, CRTAgentSettings.BatchAttrID ) )
					batchMValue = catValues.(CRTAgentSettings.BatchAttrID).values[1]
					//batchTableName = catValues.(CRTAgentSettings.BatchAttrID).DictionaryTableName
					batchPK = catValues.(CRTAgentSettings.BatchAttrID).CurrentPrimaryKey
					DictionaryID = catValues.(CRTAgentSettings.BatchAttrID).DictionaryID
					break 
				end
			end
		end
		
		If (isExistCat) && isFeature( catValues, CRTAgentSettings.DocTypeAttrID ) && catValues.(CRTAgentSettings.DocTypeAttrID).values[1] == CRTAgentSettings.CRTValueRecID //&& Check CRT doc type
			
			assoc	colData = $KPODICTIONARIES.CSUIUItils.getDictionaryColumns( prgCtx, DictionaryID, batchPK )
			recarray filters = RecArray.Create( {"name", "value", "xtype"} ) 
			
			assoc	data = $KPODICTIONARIES.Utils.getCurrentDictionaryData(	prgCtx,
																			DictionaryID,
																			colData.data.dict_type,
																			colData,
																			1,
																			100,
																			filters,//filtersValueData,
																			undefined,//sortData,
																			"",//.Url(), 
																			Undefined, 
																			true,//r.IsAttribute,
																			false,//r.IsSearch,
																			batchMValue )
			
			if( !data.ok )
				return data
			end
			
			RecArray rawData = data.rawData.data
			Record rawRow
			if length(rawData) > 0
				RecArray insertData = RecArray.Create( { "DataID", "Batch", "Material" } )
				RecArray insertHistoryData = RecArray.Create( { "DataID", "Batch", "Material" } )
				for rawRow in rawData
					
					RecArray.AddRecord( insertData, {node.pID, rawRow.(CRTAgentSettings.BatchField), rawRow.(CRTAgentSettings.MaterialField) } )
					RecArray.AddRecord( insertHistoryData, {node.pID, rawRow.(CRTAgentSettings.BatchField), rawRow.(CRTAgentSettings.MaterialField) } )
				end
				$WAREHOUSEDOCS.UtilsNew.insertToCRTQueue( prgCtx, insertData )
				$WAREHOUSEDOCS.UtilsNew.updateHistoryBachValue( prgCtx, insertHistoryData )
			end
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		
		return rtnVal
	end
	
	override function Assoc CBDeletePre(\
		DAPINODE		node,\
		Dynamic			deleteInfo		= UNDEFINED,\
		Dynamic			context			= UNDEFINED )
		
		Assoc	rtnVal
		String	errMsg
		Dynamic	apiError
		
		Integer	status = DAPI.OK
		Boolean	ok = TRUE
		Boolean	reallyDelete = TRUE
		
		//delete from KPO_Warehouse_CRTQueue and KPO_Warehouse_CRTErrors
		$WAREHOUSEDOCS.UtilsNew.removeBatchFromCRTByDataID($SSCOMMON.Utils.getAdminPrgCtx(), {node.pID})
		
		if IsUndefined( rtnVal.OK )
			
			rtnVal.OK = ok
			rtnVal.ReallyDelete = reallyDelete
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			rtnVal.Status = status
		end
		
		return rtnVal
	end
	
	override function Assoc CBCategoriesUpdatePost(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			updateInfo,\
		Dynamic			context )
		
		Assoc	rtnVal
		String	errMsg
		Dynamic	apiError
		
		Boolean	ok = TRUE
		
		Object	prgCtx = dapiCtx.fPrgCtx
		Assoc	ConstantsSettings 	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'ConstantsSettings' )
		Assoc	CRTAgentSettings 	=  CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'CRTAgent' )
		Integer	batchMValue, DictionaryID
		String	batchPK//,batchTableName
		Assoc	catValues
		//check category exists
		List	itemCat
		Boolean	isExistCat = false
		for itemCat in Assoc.Keys(updateInfo.AttrData.fData)
			if ConstantsSettings.fWarehouseCategoryIdNew in itemCat
				isExistCat  = true
				
				catValues = $SSCOMMON.Utils.GetAttrDefAndValues(updateInfo.AttrData, ConstantsSettings.fWarehouseCategoryIdNew)
				if( isFeature( catValues, CRTAgentSettings.BatchAttrID ) )
					batchMValue = catValues.(CRTAgentSettings.BatchAttrID).values[1]
					//batchTableName = catValues.(CRTAgentSettings.BatchAttrID).DictionaryTableName
					batchPK = catValues.(CRTAgentSettings.BatchAttrID).CurrentPrimaryKey
					DictionaryID = catValues.(CRTAgentSettings.BatchAttrID).DictionaryID
					break
				end
			end
		end
		If (isExistCat) && isFeature( catValues, CRTAgentSettings.DocTypeAttrID ) && catValues.(CRTAgentSettings.DocTypeAttrID).values[1] == CRTAgentSettings.CRTValueRecID //&& Check CRT doc type
			
			assoc	colData = $KPODICTIONARIES.CSUIUItils.getDictionaryColumns( prgCtx, DictionaryID, batchPK )
			recarray filters = RecArray.Create( {"name", "value", "xtype"} ) 
			
			assoc	data = $KPODICTIONARIES.Utils.getCurrentDictionaryData(	prgCtx,
																			DictionaryID,
																			colData.data.dict_type,
																			colData,
																			1,
																			100,
																			filters,//filtersValueData,
																			undefined,//sortData,
																			"",//.Url(), 
																			Undefined, 
																			true,//r.IsAttribute,
																			false,//r.IsSearch,
																			batchMValue )
			
			if( !data.ok )
				return data
			end
			
			RecArray rawData = data.rawData.data
			Record oldRow, rawRow
			RecArray insertData = RecArray.Create( { "DataID", "Batch", "Material" } )
			RecArray insertHistoryData = RecArray.Create( { "DataID", "Batch", "Material" } )
			if length(rawData) > 0
				
				assoc oldBachData = $WAREHOUSEDOCS.UtilsNew.getOldBachData( prgCtx, node.pID )
				
				for oldRow in oldBachData.data
					
					RecArray.AddRecord(
						insertData, { node.pID,
						oldRow.Batch,
						oldRow.Material }
					)
				end
				
				for rawRow in rawData
					boolean ins = true
					string	batch = rawRow.( CRTAgentSettings.BatchField ),
							material = rawRow.( CRTAgentSettings.MaterialField )
					for oldRow in oldBachData.data
						
						string	_batch = oldRow.( CRTAgentSettings.BatchField ),
								_material = oldRow.( CRTAgentSettings.MaterialField )
						if( batch == _batch && material == _material )
							ins = false
						end
					end
					if( ins )
						RecArray.AddRecord(
								insertData, { node.pID,
								rawRow.( CRTAgentSettings.BatchField ),
								rawRow.( CRTAgentSettings.MaterialField ) }
						)
					end
					//end
					
					RecArray.AddRecord( insertHistoryData, { node.pID,
						rawRow.( CRTAgentSettings.BatchField ),
						rawRow.( CRTAgentSettings.MaterialField ) }
					)
				end
				$WAREHOUSEDOCS.UtilsNew.insertToCRTQueue( prgCtx, insertData )
				// update old values
				$WAREHOUSEDOCS.UtilsNew.updateHistoryBachValue( prgCtx, insertHistoryData )
			else
				string getOldDataSql = "select * from KPO_Warehouse_CRTQBatchOldValues where DataID = %1"
				getOldDataSql = str.format( getOldDataSql, node.pID )
				assoc dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, getOldDataSql )
				if( dbResults.ok && length( dbResults.data ) > 0 )
					string delOldDataSql = "delete from KPO_Warehouse_CRTQBatchOldValues where Batch = N'%1' and Material = N'%2';delete from KPO_Warehouse_CRTQueue where Batch = N'%1' and Material = N'%2';"
					delOldDataSql = str.format( delOldDataSql, dbResults.data[1].Batch, dbResults.data[1].Material )
					$SSCOMMON.Utils.execSQL( prgCtx, this, delOldDataSql )
					RecArray.AddRecord(
						insertData, { node.pID,
						dbResults.data[1].Batch,
						dbResults.data[1].Material }
					)
					$WAREHOUSEDOCS.UtilsNew.insertToCRTQueue( prgCtx, insertData )
				end
			end
		end
		
		if IsUndefined( rtnVal.OK )
			
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		
		return rtnVal
	end
end