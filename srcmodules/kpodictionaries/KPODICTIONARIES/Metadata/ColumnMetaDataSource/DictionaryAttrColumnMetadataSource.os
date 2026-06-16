package KPODICTIONARIES::Metadata::ColumnMetaDataSource

public object DictionaryAttrColumnMetadataSource inherits LLIAPI::MetadataSource::ColumnMetadataSource::CategoryColumnMetadataSource

	override	Boolean	fEnabled = True
	override	Integer	fType = 600
	Integer		fDataType = IntegerType
	//Boolean 	fCharSize255 = True 
	
	public function Assoc GetDisplayValue(\
							Object		prgCtx, \
							Dynamic		value) 
		
		String		errMsg
		Assoc		rtnVal
		String		displayValue = ""
		
		Boolean		ok 	= TRUE
		
		if(value)
			
			if (Type(value) == IntegerType)
				
				displayValue = Str.ValueToString(value)
			else
				
				displayValue = value
			end
		end
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue
		
		return rtnVal
	end
	
	override function Assoc PopulateColumnTable(
		Object		prgCtx,
		DAPINODE	column,
		Integer		minDataID,
		Integer		maxDataID)
		
		String		errMsg
		Dynamic		apiError
		Dynamic		checkVal
		
		String		query		= ._GetSQLQueryNew(prgCtx, .fCatID, .fAttID)
		Object		llnode		= $LLIAPI.LLNodeSubsystem.GetItem($TypeColumn)
		Boolean		ok			= true
		
		if query <> ""
			checkVal = llnode.PopulateColumnTableFromSQL(prgCtx,
													column,
													query,
													{ .fCatID, .fAttID, minDataID, maxDataID })
			
			if (checkVal.OK == FALSE)
				
				ok = FALSE
				errMsg = checkVal.ErrMsg
				apiError = checkVal.ApiError
			
			end
		end	
		
		return Assoc{
				'ok': ok,
				'errMsg': errMsg,
				'apiError': apiError }
	end

	function String _GetSQLQueryNew(Object prgCtx, Integer CatID, Integer AttrID)
		
		String		query
		Integer		dictID
		
		Object				dbConnect = prgCtx.fDbConnect
		CAPICONNECT			LLConnect = dbConnect.fConnection
		Dynamic				dbResults
		
		query  = "SELECT top 1 att.ID DataID, att.VerNum "
		query += "FROM LLAttrData att " 
		query += "inner join DTree dt on dt.DataID = att.ID "
		query += "WHERE  DefID = %1 and att.EntryNum = 1 "
		query += "ORDER BY DefVerN desc"
			
			query = Str.Format(query, CatID)
  			dbResults = CAPI.Exec(LLConnect, query)
			
			if !(IsUnDefined(dbResults) || IsError(dbResults)) && (Length(dbResults) > 0)
				
				Dynamic 	attrData
				Dynamic		catDefAssoc
				Boolean		removeNonInherit = FALSE
				Boolean		srcRemoveNonInherit = TRUE
				Integer		secSourceID = 0
				Integer		secSourceVNum = 0
				Integer		sourceType = $LLIApi.AttrSourceOriginal
				
				Dynamic		catDefList, attrValueToSet
				
				Assoc		result = $LLIApi.AttrUtil.GetAttrDataWithSourceOption(\
								prgCtx, \
								0, \
								dbResults[1].DataID, \
								dbResults[1].VerNum, \
								removeNonInherit, \
								sourceType, \
								secSourceID, \
								secSourceVNum, \
								srcRemoveNonInherit)
				
				if result.OK
					// Get attributedata from result frame
				attrData = result.AttrData
				attrData.fDefID = CatID
				//Loop over node categories
				for catDefList in Assoc.Keys(attrData.fDefinitions)
					// Check if category is right category to update
					if (catDefList[ 1 ] == catID)
						// Get category definition (from definition can read attribute type, length, multivalue etc. for use later)
						catDefAssoc = attrData.fDefinitions.(catDefList)
						// Loop over category attributes
						for attrValueToSet in catDefAssoc.Children
							// if found right attribute
							if (attrValueToSet.ID == AttrID)
								dictID = attrValueToSet.DictionaryID
								break
							end
						end
					end
				end
				
				if IsDefined(dictID) && (dictID > 0)
					
					Assoc sqlData = $KPODICTIONARIES.Utils.getSQLPartsForColumnUpgarade(dictID, LLConnect)
					if (sqlData.ok)
						
						query = "SELECT att.ID DataID, (" + sqlData.AttrShow + ") ColumnValue " +
							"FROM LLAttrData att " +
							"  left join DTree dt 	on att.ID = dt.DataID " +
							"  left join " + sqlData.TableName + " dict on dict." + sqlData.AttrCode + " = att.ValInt " +
							"WHERE (" +
								"(dt.Major IS NULL AND att.VerNum = dt.VersionNum) " +
								"OR (dt.Major IS NOT NULL AND att.VerNum = dt.Major) " +
								"OR (att.VerNum = 0)) " + \
							"AND DefID = :A1 " +
							"AND AttrID = :A2 " +
							"AND att.ValInt IS NOT NULL " +
							"AND att.ID BETWEEN :A3 AND :A4 " +
							"AND att.EntryNum = 1"
					end
				end
			end
		end
		
		return query
	end
end