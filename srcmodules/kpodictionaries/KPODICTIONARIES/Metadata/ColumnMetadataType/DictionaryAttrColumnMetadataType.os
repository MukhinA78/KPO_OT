package KPODICTIONARIES::Metadata::ColumnMetadataType

public object DictionaryAttrColumnMetadataType inherits LLIAPI::MetadataType::ColumnMetadataType
	
	override	Integer	fDataType = 600
	override	Boolean	fEnabled = True
	override	Integer	fType = 600
	//Boolean 	fCharSize255 = True
	
	override function Assoc GetDisplayValue(\
							Object		prgCtx, \
							Dynamic		value) 
		
		String		errMsg
		Assoc		rtnVal
		
		Boolean		ok 	= TRUE
		String		displayValue = Undefined
		
		if (Type(value) == IntegerType)
			displayValue = Str.ValueToString(value)
		elseif (Type(value) == StringType)
			displayValue = value
		end
		
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue
		
		return rtnVal
	end
	
	override function Dynamic ConvertDataSourceValueToDBValue(\
		Dynamic	value, 
		Frame	dataSource = Undefined,
		Integer objectID = undefined)
		
		if IsDefined(dataSource)
			
			return .GetDictValue(value, dataSource.fCatID, dataSource.fAttID, objectID)
		else
			
			return value
		end	
	end
	
	public function Dynamic GetDictValue(Dynamic value, Integer CatID, Integer AttrID, Integer ObjectID = undefined)
		
		Object		prgCtx = $RecMan.RIMSUtils._GetPrgCtx()
		
		String		query
		Integer		dictID, sourceNodeID, sourceNodeVersionNum
		
		Object		dbConnect = prgCtx.fDbConnect
		CAPICONNECT	LLConnect = dbConnect.fConnection
		Dynamic		dbResults, retValue = value
		DAPINODE	sourceNode
		
		if(IsDefined(ObjectID))
			sourceNode = DAPI.GetNodeByID(prgCtx.DSession().fSession, ObjectID)
			if IsError(sourceNode)
				return retValue
			else
				sourceNodeID = sourceNode.pID
				sourceNodeVersionNum = sourceNode.pVersionNum
			end
		else
			query  = "SELECT top 1 att.ID DataID, att.VerNum "
			query += "FROM LLAttrData att " 
			query += "inner join DTree dt on dt.DataID = att.ID "
			query += "WHERE  DefID = %1 and att.EntryNum = 1 "
			query += "ORDER BY DefVerN desc"
			
			query = Str.Format(query, CatID)
			dbResults = CAPI.Exec(LLConnect, query)
			if !(IsUnDefined(dbResults) || IsError(dbResults)) && (Length(dbResults) > 0)
				sourceNodeID = dbResults[1].DataID
				sourceNodeVersionNum = dbResults[1].VerNum
			else
				return retValue
			end
		end
		
		Dynamic 	attrData, catDefAssoc, attrValueToSet, catDefList
		Integer		sourceType = $LLIApi.AttrSourceOriginal,
					secSourceID = 0,
					secSourceVNum = 0
		Boolean		removeNonInherit = false,
					srcRemoveNonInherit = true
		Assoc		result = $LLIApi.AttrUtil.GetAttrDataWithSourceOption(\
			prgCtx, \
			0, \
			sourceNodeID, \
			sourceNodeVersionNum, \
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
					
					query = "SELECT  (" + sqlData.AttrShow + ") ColumnValue " +
							"FROM " + sqlData.TableName + " dict where dict." + sqlData.AttrCode + " = :A1 "
					
					dbResults = CAPI.Exec(LLConnect, query, value)
					if !(IsUnDefined(dbResults) || IsError(dbResults)) && (Length(dbResults) > 0)
						retValue = dbResults[1].ColumnValue
					end
				end
			end
		end
		
		return retValue
	end
	override function Dynamic ConvertValueToDBValue(Dynamic	value)
		
		return value
	end
end