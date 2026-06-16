package KPOINTEGRATIONS::Utils

public object Utils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	public Assoc fCacheForJocRedirect = Assoc{}
	
	function void copyAttrsFromNodeToNode()
		
		Object prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		Integer nodeFromID = 11735235
		Integer nodeToID = 11735241
		
		DAPINODE nodeFrom = DAPI.GetNodeByID(prgCtx.DSession().fSession, nodeFromID)
		DAPINODE nodeTo = DAPI.GetNodeByID(prgCtx.DSession().fSession, nodeToID)
		
		Object		attrDataObjTo = $LLIApi.AttrData.New(prgCtx, nodeTo.pID, nodeTo.pVersionNum)
		
		object llnode = $LLIApi.LLNodeSubsystem.GetItem(nodeFrom.pSubType)
		dynamic nodeDataFrom = llnode.NodeCategoriesGet(nodeFrom)
		dynamic attrDataObjFrom = nodeDataFrom.attrData
		
		
		attrDataObjTo.fData = attrDataObjFrom.fData
		attrDataObjTo.fDefinitions = attrDataObjFrom.fDefinitions
		
		attrDataObjTo.DBPut()
		
		echo(1)
	end
	
	function Assoc GetDataForUpdateCategories(Object prgCtx, 
											integer parentID = undefined, 
											integer subType = undefined, 
											string Query = undefined,
											integer groupCount = undefined )
		
		List		groupIds
		
		Assoc		ret	= Assoc{"ok":true}
		// create history table
		String sqlStr = "IF OBJECT_ID ('update_categories_history_tmp', N'U') IS NULL  begin create table [update_categories_history_tmp] ( [DataID] [int] NULL, [QueueID] [bigint] NULL, [Type] [nvarchar] (10), [Status] [bit], [ErrMsg] [nvarchar] (max) ) end"
		Assoc  res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		//if(  !isDefined( subType ) || isError( subType ) || subType < 0 ) 
		//	subType = 144
		//end 
		
		//string excludeSql = "	and t.DataID not in ( select DataID from [update_categories_history_tmp] ) "
		string excludeSql = " select distinct t.DataID from uData t " +
							" left join update_categories_history_tmp as h on  h.DataID = t.DataID " +
							" where h.DataID is null"
		
		if( isDefined( parentID ) && isNotError( parentID ) )
			sqlStr = Str.Format(	"with uData( DataID ) as (" +
									"select abs(DataID) from ( " +
									"	select distinct dt.DataID  from DTreeAncestors t " +
									"	left join DTreeCore dt on dt.DataID = t.DataID " +
									"		where (t.AncestorID = %1 or  t.AncestorID = -%1) " +
									"			and ( t.DataID <> AncestorID and t.DataID + AncestorID <> 0 ) " +
									((  isDefined( subType ) && subType >= 0 ) ? "and dt.SubType = %2 " : "" ) + 
									
									") r )", parentID, SubType )
			sqlStr = sqlStr + excludeSql
		end
		 
		if(  isDefined( Query ) && isNotError( Query) && Query != '' )
			string sqlMainPart = Str.FromBase64( Query )
			sqlStr = "with uData( DataID ) as (" + sqlMainPart + " ) " + excludeSql
		end
		 
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		 
		if( !isDefined( groupCount ) )
			groupCount = 20
		end
		
		ret.count = 0
		Integer	len = 0
		if( res.ok )
			integer i = 1, j = 1
			list	iterArr 
			len = Length( res.data )
			len = (len>0)?len:0
			for( i = 1; i<=len; i+=1 )
				if( j < groupCount && i < Length( res.data ) )
					iterArr = List.SetAdd( iterArr, res.data[i].DataID )
				else
					iterArr = List.SetAdd( iterArr, res.data[i].DataID )
					groupIds = List.setAdd( groupIds, iterArr )
					j = 0
					iterArr = {}
				end
				j+=1
			end
			ret.count = len
			ret.dataForUpdate = groupIds
			return ret
		else
			return res
		end
	end
	
	function Assoc MoveNodeJOC( Object dapiCtx, DAPINODE node, RecArray settings, Dynamic attrData )
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined}
		Dynamic res
		Assoc folderStruc
		
		//get folder struc
		res = .GetFolderStrucJOC($sscommon.Utils.GetAdminPrgCtx(), node, settings, attrData)
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg
			return RetVal
		end
		folderStruc = res.data
		
		//create folder struc
		DAPINODE parent = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, settings[1].RootID)
		Integer level
		for level in List.Sort(Assoc.Keys(folderStruc))
		 	if (Assoc.IsKey(folderStruc, level))
				//check name
				res = $LLIAPI.NodeUtil.IsNameUnique( folderStruc.(level), parent )
				if ( !res.ok )
					parent =  DAPI.GetNode( folderStruc.(level), parent )
					if  isUndefined( parent ) or isError ( parent )
						retVal.ok = false
						retVal.errMsg = "Cant get folder node, level = " + Str.String(level)
						return RetVal
					end	
				else
					res = .CreateNode( dapiCtx, parent, folderStruc.(level), $ApplTypeFolder)
					if !res.ok
						retVal.ok = false
						retVal.errMsg = res.errMsg
						return RetVal
					end
					parent = res.node
				end
			end
		end
		
		//check dest folder
		if node.pPARENTID == parent.pID
			//already in the folder
			retVal.ok = true
			return RetVal
		end
		
		// move node
		Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSUBTYPE )
		if isDefined( llNode ) && isNotError( llNode )
			res = llNode.NodeMove(node, parent, node.pNAME)
			if ( IsError( res ) )
				retVal.ok = FALSE
				retVal.errMsg = Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], node.pName, parent.pName )
				return retVal
			end
			if !res.ok
				retVal.ok = false
				retVal.errMsg = res.errMsg
				return RetVal
			end
		else
			retVal.ok = FALSE
			retVal.errMsg = "Can't get llnode object"
			return retVal
		end
		
		return retVal
	end
	
	function Assoc GetFolderStrucJOC(Object prgCtx, DAPINODE node, RecArray settings, Dynamic attrData)
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined, "data":Assoc{}}
		Dynamic res
		Record rec
		Assoc categoryValues
		
		String dictTableName, pkName, fieldName, refTableName, refPkName, refFieldName, folderName, internalDataType, refDictId
		String stmt
		
		Dynamic rawValue
		for rec in settings
			
			folderName = Undefined
			categoryValues = $SSCOMMON.Utils.GetAttrValues(attrData, rec.CatID)

			if !categoryValues.(rec.AttrID)
				retVal.ok = false
				retVal.errMsg = "One or more categories of ""Folder organizer"" settings is missing."
				return RetVal
			end
			
			rawValue = categoryValues.(rec.AttrID)[1]
			if( !isDefined( rawValue ) )
				retVal.ok = false
				retVal.errMsg = "One or more attributes of ""Folder organizer"" settings was't filled."
				return RetVal
			end
			if rec.AttrType == 600 //dictionary
				
				// table name
				stmt = "select TableName from PMEDocs_DictionariesList where ID = " + Str.String(rec.DictID)
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
				
				if !res.ok
					retVal.ok = false
					retVal.errMsg = res.errMsg
					return RetVal
				end	
				if Length(res.data) == 0
					retVal.ok = false
					retVal.errMsg = "Cant find dictionary table"
					return RetVal
				end
				dictTableName = res.data[1].TableName
				
				//primary key name
				stmt = "select InternalAttrName from PMEDocs_DictionariesAttrs where DictId = " + \
						Str.String(rec.DictID) + \
						" and IsAPrimaryKey = 1"
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
				
				if !res.ok
					retVal.ok = false
					retVal.errMsg = res.errMsg
					return RetVal
				end	
				if Length(res.data) == 0
					retVal.ok = false
					retVal.errMsg = "Cant find dictionary primary key name"
					return RetVal
				end
				pkName = res.data[1].InternalAttrName
				
				//field name
				stmt = "select InternalAttrName, InternalDataType, refDictId from PMEDocs_DictionariesAttrs where DictId = " + \
						Str.String(rec.DictID) + \
						" and ID = " + Str.String(rec.FieldID)
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
				
				if !res.ok
					retVal.ok = false
					retVal.errMsg = res.errMsg
					return RetVal
				end	
				if Length(res.data) == 0
					retVal.ok = false
					retVal.errMsg = "Cant find field name"
					return RetVal
				end
				fieldName = res.data[1].InternalAttrName
				internalDataType = res.data[1].InternalDataType
				refDictId = Str.String(res.data[1].refDictId)
				
				//finally get folder name
				stmt = "select " + fieldName + " from " + dictTableName + " where " + pkName + " = " + Str.String(rawValue)
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
				
				if !res.ok
					retVal.ok = false
					retVal.errMsg = res.errMsg
					return RetVal
				end	
				if Length(res.data) == 0
					retVal.ok = false
					retVal.errMsg = "Cant find dictionary value"
					return RetVal
				end
				folderName = Str.String(res.data[1].(fieldName))
				
				if internalDataType == "DictRef"
					// ref table name
					stmt = "select TableName from PMEDocs_DictionariesList where ID = " + refDictId
					res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
					if !res.ok
						retVal.ok = false
						retVal.errMsg = res.errMsg
						return RetVal
					end	
					if Length(res.data) == 0
						retVal.ok = false
						retVal.errMsg = "Cant find ref table name"
						return RetVal
					end
					refTableName = res.data[1].TableName
					
					//ref primary key name
					stmt = "select InternalAttrName from PMEDocs_DictionariesAttrs where DictId = " + \
							refDictId + \
							" and IsAPrimaryKey = 1"
					res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
					
					if !res.ok
						retVal.ok = false
						retVal.errMsg = res.errMsg
						return RetVal
					end	
					if Length(res.data) == 0
						retVal.ok = false
						retVal.errMsg = "Cant find ref dictionary primary key name"
						return RetVal
					end
					refPkName = res.data[1].InternalAttrName
					
					//ref field name
					stmt = "select InternalAttrName from PMEDocs_DictionariesAttrs where DictId = " + \
							refDictId + \
							" and IsAPrimaryKey = 0"
					res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
					
					if !res.ok
						retVal.ok = false
						retVal.errMsg = res.errMsg
						return RetVal
					end	
					if Length(res.data) == 0
						retVal.ok = false
						retVal.errMsg = "Cant find ref field name"
						return RetVal
					end
					refFieldName = res.data[1].InternalAttrName
					
					//finally get folder name
					stmt = "select " + refFieldName + " from " + refTableName + " where " + refPkName + " = " + folderName
					res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
					
					if !res.ok
						retVal.ok = false
						retVal.errMsg = res.errMsg
						return RetVal
					end	
					if Length(res.data) == 0
						retVal.ok = false
						retVal.errMsg = "Cant find ref dictionary value"
						return RetVal
					end
					folderName = Str.String(res.data[1].(refFieldName))
				end
			elseif rec.AttrType == 10058 //date
				folderName = Date.DateToString(rawValue, "%Y%m%d")
			else
				folderName = Str.String(rawValue)
			end
			If IsUndefined(folderName)
				retVal.ok = false
				retVal.errMsg = "Cant find folder name for level " + Str.String(rec.Level)
				return RetVal
			end
			retVal.data.(rec.Level) = folderName
		end
		
		return retVal
	end
	
	function Assoc CreateNode( Object dapiCtx, DAPINODE parent, String name, Integer subType = $ApplTypeFolder)
		
		Assoc retVal
		retVal.ok = TRUE
		Dynamic status
		Object llnode
		
		status = DAPI.GetNode( name, parent, false )
		if ( IsNotError( status ) )
			retVal.node = status
		else
			llnode = $LLIAPI.LLNodeSubsystem.GetItem( subType )
			status = llnode.NodeAlloc( parent, name )
			if ( status.ok )
				status = llnode.NodeCreate( status.node, parent )
				if ( status.ok )
					retVal.node = status.node
				else
					retVal.ok = FALSE
					retVal.errMsg = status.errMsg
					retVal.apiError = status.apiError
				end
			else
				retVal.ok = FALSE
				retVal.errMsg = status.errMsg
				retVal.apiError = status.apiError
			end
		end
		
		return retVal
	end
	
	function Assoc GetAttrValues(Dynamic attrData, Integer categoryID,  Boolean useNameKey = false)
		Assoc retVal = Assoc.CreateAssoc()
		Assoc attrDefinition
		
		Dynamic		catDefList, attrValueToSet
		//Loop over node categories
		for catDefList in Assoc.Keys( attrData.fDefinitions )
					
			// Check if category is right category to update
			if ( categoryID in catDefList)
			
				// Loop over category attributes
					Dynamic attrfData = attrData.fData.( catDefList ).Values[ 1 ]
					Dynamic attrfDef = attrData.fDefinitions.(catDefList).Children
				for attrDefinition in attrfDef
					Assoc attr = Assoc{"def":Undefined, "val":Undefined}
					attr.def = attrDefinition
					attrValueToSet = attrfData.(attrDefinition.ID)
					attr.val = attrValueToSet.Values
				
				
				//for attrValueToSet in attrfData
				//	Assoc attr = Assoc{"def":Undefined, "val":Undefined}
				//	for attrDefinition in attrfDef
				//		if attrDefinition.ID == attrValueToSet.ID
				//			attr.def = attrDefinition
				//			break
				//		end
				//	end
					
				//	attr.val = attrValueToSet.Values
					Assoc formatedVal = Assoc{"ok":true, "errMsg":Undefined, "value":""}
					//Assoc retVal2 = Assoc{"ok":true, "errMsg":Undefined, "value":""}
				//	if (attr.def.type == 600 && isdefined(ttt)&& Length(ttt) > 0)
						
				//		for dict in ttt.(attr.def.DictionaryTableName)
				//					if (dict.Attr_RecordID == attr.def.ID)
				//						//Dynamic test = attr.def.DictionaryDisplayFieldName
				//						formatedVal.value = dict.(attr.def.DictionaryDisplayFieldName)
				//						break
										
				//					end
								
				//		end
						 
						
						 //formatedVal = Assoc{"ok":true, "errMsg":Undefined, "value":""}				
				//	else
						 formatedVal = .getFormattedValue(attr.def, attr.val)
				//	end
					if formatedVal.ok
						attr.fVal = formatedVal.value
					else
						attr.fVal = "~ incorrect value ~"
					end
					if useNameKey
						retVal.("A_" + Str.ReplaceAll(attr.def.DisplayName, " ", "_")) = attr
					else
						retVal.("A_" + Str.String(attrValueToSet.ID)) = attr
					end
				end
			end
		end		
		return retVal
	end
	
	function string getMdictStrVal( object prgCtx, assoc attrDef, attrVal )
		/*
		string value = ''
		string getDictAttrDataSql = "select distinct t.* from [%1] t " + \
									"left join PMEDocDictList v on v.RecID = t.%3 " + \ 
									"left join KPO_MDicts_Values v1 on v1.RecordID = t.%3 " + \
									"where ( ( v.DocID = %2 and v.Version = ( select max(Version) from PMEDocDictList where DocID = %2 ) ) or v1.Value = %2 ) "
		 
		getDictAttrDataSql = str.format( getDictAttrDataSql, attrDef.DictionaryTableName, attrVal, attrDef.CurrentPrimaryKey )
		assoc 	resData = $SSCOMMON.Utils.execSQL(prgCtx, this, getDictAttrDataSql )
		if( resData.ok && Length( resData.data ) > 0 )
			record rec
			assoc res
			for rec in resData.data 
				Object rh = OS.NewTemp( KPODICTIONARIES::NoAdminLLRequestHandler::GetAttrDisplayValue )
				integer v = rec.( attrDef.CurrentPrimaryKey )
				Record newRequest = Assoc.ToRecord(Assoc{	"currentDictionaryID":attrDef.DictionaryID,
															"DictionaryTableName":attrDef.DictionaryTableName,
															"CurrentPrimaryKey":attrDef.CurrentPrimaryKey,
															"RecordID": v } )
				res = rh.Execute(Undefined, Undefined, newRequest) 
				res = Web.FromJSON(res.JSONStr) 
				if( res.ok )
					if ( value )
						value += ", " + res.value
					else
						value = res.value
					end
				end
				OS.Delete(rh)
			end
		end
		return value
		*/
		string value = '' 
		string getDictAttrDataSql = "select DisplayValue from KPO_MDicts_DisplayValues " + \
									"where [Value] = %1 "
		 
		getDictAttrDataSql = str.format( getDictAttrDataSql,  attrVal )
		assoc 	resData = $SSCOMMON.Utils.execSQL(prgCtx, this, getDictAttrDataSql )
		if( resData.ok && Length( resData.data ) > 0 )
			dynamic rec
			dynamic v_records = web.fromJSON( resData.data[1].DisplayValue )
			for rec in v_records 
				
				if ( value )
					value += ", " + rec
				else
					value = rec
				end
			end
		end
		return value
	end
	
	function Assoc getFormattedValue(Assoc attrDef, Dynamic attrValue)
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined, "value":""}
		Dynamic res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		String stmt
		
		if IsUndefined(attrValue) or Length(attrValue) == 0 or attrValue == '' or IsUndefined(attrValue[1])
			retVal.value = ''
			return retVal
		end
		
		if Type(attrValue) != ListType
			attrValue = {attrValue}
		end
		Dynamic attrValueItem
		Integer i = 1
		String formatedValue = ""
		Object rh = OS.NewTemp( KPODICTIONARIES::NoAdminLLRequestHandler::Get::GetAttrDisplayValue )
		for attrValueItem in attrValue
			switch attrDef.Type
				
				case 620  //m_dictionary
					integer attrVal = attrValueItem
					string _value = .getMdictStrVal( prgCtx, attrDef, attrVal )
					if i == 1
						formatedValue = _value
					else
						formatedValue += ", " + _value
					end
				end
				
				case 614  //m_dictionary
					if( !attrValueItem )
						formatedValue = ""
					else
						dynamic ugData = UAPI.GetUserByID(prgCtx.Usession().fSession, attrValueItem )
						if IsError( ugData )
							formatedValue = ""
						else
							formatedValue = ( (ugData[1].LastName)?ugData[1].LastName:"" ) + " " + \
											( (ugData[1].FirstName)?ugData[1].FirstName:"" ) + " " + \
											( (ugData[1].MiddleName)?ugData[1].MiddleName:"" ) + " ( " + \
											( (ugData[1].Name)?ugData[1].Name:"" ) + " )" 
						end
					end
				end
				
				case 600 //dictionary
				
					//Object rh = OS.NewTemp( KPODICTIONARIES::NoAdminLLRequestHandler::Get::GetAttrDisplayValue )
					Record newRequest = Assoc.ToRecord(Assoc{	"currentDictionaryID":attrDef.DictionaryID,
																"DictionaryTableName":attrDef.DictionaryTableName,
																"CurrentPrimaryKey":attrDef.CurrentPrimaryKey,
																"RecordID":attrValueItem})
					res = rh.Execute(Undefined, Undefined, newRequest)
					res = Web.FromJSON(res.JSONStr)
					//OS.Delete(rh)
					if !res.ok
						retVal.ok = false
						retVal.errMsg = res.errMsg
					end
					if i == 1
						formatedValue = res.value
					else
						formatedValue += ", " + res.value
					end
				end			
				case 10058, 630, 13, -7 // Date Attribute
					//retVal.value = Date.DateToString( attrValue, "%d/%m/%Y" )
					//we render correct format on client
					if i == 1
						formatedValue = Date.DateToString( attrValueItem, "%d/%m/%Y" )
					else
						formatedValue += ", " + Date.DateToString( attrValueItem, "%d/%m/%Y" )
					end
				end
				case 641 //Linked documents
					
					stmt = "select Name, SubType from DTreeCore where DataID =" + Str.String(attrValueItem)
					res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
															
					if !res.ok
						retVal.ok = false
						retVal.errMsg = res.errMsg
						return RetVal
					end	
					if Length(res.data) == 0
						retVal.ok = false
						retVal.errMsg = "Cant find Name of document link"
						return RetVal
					end
					String href
					if res.data[1].subType == 749 //email
							href = "/otcs/cs.exe?func=ll&objaction=viewheader&objid=" + Str.String(attrValueItem)
					else //144
							href = "/otcs/cs.exe?func=ll&objaction=overview&objid=" + Str.String(attrValueItem)
					end
					
					if i == 1
						formatedValue = "<a target='_blank' href='" + href + "'>(" + Str.String(attrValueItem) + ") " + res.data[1].Name + "</a>"
					else
						formatedValue += ", <br/><a target='_blank' href='" + href + "'>(" + Str.String(attrValueItem) + ") " + res.data[1].Name + "</a>"
					end
					/*
					
					*/
				end
				default
					if i == 1
						formatedValue = Str.String(attrValueItem)
					else
						formatedValue += ", " + Str.String(attrValueItem)
					end
				end
			end
			i += 1
		end
		retVal.value = formatedValue
		return retVal
	end
	function Assoc TestMove()
		
		Dynamic res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		DAPINODE node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, 3620534)
		DAPINODE parent  = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, 3680566)
		res = DAPI.MoveNode(node, parent)
		return res
	end
	
	function Assoc getDictInfoForSqlQuery(r)
		
		Dynamic dbResults, dictAtributes, row, A1, A2
		Integer	i = 1
		Assoc res = Assoc{"ok":true, "errMsg":Undefined, "value":""}
		Assoc dictInfo = Assoc.CreateAssoc()
		
		Object	prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		String	actualLocale = $KPODICTIONARIES.Utils.GetUserLocale( prgCtx )
		String 	sqlGetGridAttrs	=	"select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
									"left join PMEDocs_AttrNames as an on da.ID = an.ID " + \
									"where da.DictId = :A1 AND da.IsAPrimaryKey = 0 and IsShowInAttribute = 1 and an.languageCode = N'" + actualLocale + "' order by da.DisplayOrder asc"
							
		dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetGridAttrs, false, {r.DictionaryID} )
		if (!dbResults.ok || Length(dbResults.data) <= 0)
			
			return assoc{"OK":false, "errMsg": [KPODICTIONARIES.NotVisibleValueForAttrXLATEMsg]}
		end
		
		dictAtributes = dbResults.data
		for row in dictAtributes
			
			if (i == 1 && Length(DictAtributes)>0)
				
				A1 = row.internalAttrName
				i= i+1
			elseif (i == 2 && Length(DictAtributes)>1)
				
				A2 = row.internalAttrName
				i= i+1
			end
		end
		String visName
		if(i==2)
			
			 visName = A1
		else
			
			 visName = "CONCAT( " + A1 +", ' ', " + A2 +")"
		end
			
		
		dictInfo.ID = r.ID
		dictInfo.DictionaryID = r.DictionaryID
		dictInfo.DictionaryTableName = r.DictionaryTableName
		dictInfo.Type = r.Type
		dictInfo.visname = visName
		//dictInfo.
		res.value = dictInfo
		
		return res
	end
	
	function Assoc createLeftInnerBlock(r)
		
		Assoc res = Assoc{"ok":true, "errMsg":Undefined, "value":""}
		String join
		if (r.Type == 600) 
			join = " left join ( " + \
				"select ID, "+ r.visname +" as A_" +Str.ValueToString(r.ID)+ ", VerNum, DefVerN, DefID from LLAttrData " + \
					"inner join " +r.DictionaryTableName+ " ON ValInt = Attr_RecordID and AttrID =" +Str.ValueToString(r.ID)+ " " + \
				")ll"+Str.ValueToString(r.ID)+"  on ll" +Str.ValueToString(r.ID)+ ".ID = dt.DataID and ll" +Str.ValueToString(r.ID)+ ".VerNum = dt.VerNum and ll" +Str.ValueToString(r.ID)+ ".DefVerN = dt.DefVerN and ll" +Str.ValueToString(r.ID)+ ".DefID = dt.DefID "
		elseif (r.Type == 614)
			join =" left join ( " + \
					"select ll_" +Str.ValueToString(r.ID)+ ".ID, CONCAT(k.LastName, ' ', k.FirstName, ' ( ', k.Name, ' )') as A_" +Str.ValueToString(r.ID)+ ", ll_" +Str.ValueToString(r.ID)+ ".VerNum, ll_" +Str.ValueToString(r.ID)+ ".DefVerN from LLAttrData ll_" +Str.ValueToString(r.ID)+ " " + \
					"inner join KUAF k ON ll_" +Str.ValueToString(r.ID)+ ".ValInt = k.ID and ll_" +Str.ValueToString(r.ID)+ ".AttrID = " +Str.ValueToString(r.ID)+ " " + \
				")ll" +Str.ValueToString(r.ID)+ "  on ll" +Str.ValueToString(r.ID)+ ".ID = dt.DataID and ll" +Str.ValueToString(r.ID)+ ".VerNum = dt.VerNum and ll" +Str.ValueToString(r.ID)+ ".DefVerN = dt.DefVerN"
		elseif (r.Type == -200 ||r.Type == -100)
			join = ""
		else
			//join = " left join LLAttrData ll_" +Str.ValueToString(r.ID)+ " on ll_" +Str.ValueToString(r.ID)+ ".ID = dt.DataID and ll_" +Str.ValueToString(r.ID)+ ".AttrID = " +Str.ValueToString(r.ID)+ "  and ll_" +Str.ValueToString(r.ID)+ ".VerNum = dt.VerNum "
			join = str.format( " left join LLAttrData ll_%1 on ll_%1.ID = dt.DataID and ll_%1.AttrID = %1 and ll_%1.VerNum = dt.VerNum and ll_%1.DefVerN = dt.DefVerN ", r.ID )
		end
		
		res.value = join
		return res
	end
	
	function Assoc createSelectAttrForSql(r)
		
		Assoc res = Assoc{"ok":true, "errMsg":Undefined, "value":""}
		String select
		
			switch r.Type
				case 600, 614
					select = ",ll"+Str.ValueToString(r.ID)+".A_"+Str.ValueToString(r.ID)+" "
				end
				case  12, 642, 620, 5, 640, 2, 641, 621, 615, 14, 10890 //ValInt
					select = ",ll_" +Str.ValueToString(r.ID)+ ".ValInt as A_"+ Str.ValueToString(r.ID)+" "
				end
				case 610, 616, 650, 690, 10887, 691, 10131, 10, 631, 660, -18, 632, -1, 10888 //ValStr
					select = ",ll_" +Str.ValueToString(r.ID)+ ".ValStr as A_"+ Str.ValueToString(r.ID)+" "
				end
				case 630, 10058, -7 //ValDate
					select = ",ll_" +Str.ValueToString(r.ID)+ ".ValDate as A_"+ Str.ValueToString(r.ID)+" "
						//",ll_" +Str.ValueToString(r.ID)+ ".ValDate as A_"+ Str.ValueToString(r.ID)+" "
				end
				case 651, 680, 11 //ValLong
					select = ",ll_" +Str.ValueToString(r.ID)+ ".ValLong as A_"+ Str.ValueToString(r.ID)+" "
				end
				case 670 //boolean
					select = ",case when ll_" +Str.ValueToString(r.ID)+ ".ValInt = 0 then 'false' else 'true' end as A_"+ Str.ValueToString(r.ID)+" "
				end
				case -200, -100 //modifed and created dates
					
				end
			end
		
		res.value = select
		return res
	end
	
	function assoc SetAuditExternalApproval(Object prgCtx, String sys_id, Integer wf_id, Integer step_id, Integer event_id, List recipients, List cc,
				String subject, String body, String sender = '', Assoc additional_info = Undefined, String errMsg = Undefined, List attachments = Undefined, Integer answer = Undefined)
		
		Assoc res = assoc{"ok":true, "errMsg":Undefined}
		
		String 	stmt	= 	"INSERT KPO_ExternalApprovalAudit(sys_id, wf_id, step_id, event_id, recipients, cc, subject, body, additional_info, errMsg, attachments, answer, sender)" +\
							" OUTPUT inserted.ID" + \
							" VALUES (:A1, :A2, :A3, :A4, :A5, :A6, :A7, :A8, :A9, :A10, :A11, :A12, :A13)"
		
		
		Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false, 
							{sys_id, wf_id, step_id, event_id, Str.String(recipients), 
							IsDefined(cc) ? Str.String(cc) : Undefined, 
							subject, body, 
							IsDefined(additional_info) ? Str.String(additional_info):Undefined, 
							errMsg, 
							(IsDefined(attachments) && length(attachments) > 0) ? Str.String(attachments):Undefined,
							answer,
							sender} )
		
		if( !dbResults.ok  )
			res.ok = false
			res.errMsg = dbResults.errMsg
		elseif Length( dbResults.data ) == 0
			res.ok = false
			res.errMsg = "0 rows inserted to audit"
		end
									 
		return res
	end
			
	function assoc GetExternalApprovalAudit(Object	prgCtx, String sys_id, Integer wf_id, Integer step_id, Integer event_id = undefined)
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data": Undefined}
		
		String 	stmt	= 	"SELECT * from KPO_ExternalApprovalAudit a" + \
							" WHERE a.sys_id = N'%1' AND a.wf_id = %2 AND a.step_id = %3 " 
							
		if IsDefined(event_id)	
			stmt += " AND a.event_id = " + Str.String(event_id)
		end
		
		stmt +=	" ORDER BY a.ID DESC"
		
		stmt = Str.Format(stmt, sys_id, Str.String(wf_id), Str.String(step_id))
		Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false )
		
		if( !dbResults.ok  )
			retVal.ok = false
			retVal.errMsg = dbResults.errMsg
			return retVal
		end
		retVal.data = dbResults.data	 
		return retVal
	end
	

	
	function void _testSendAnswerToSAP()
		object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		RecArray attachments = RecArray.Create({"ID", "NAME"})
		//RecArray.AddRecord(attachments, {555, "Test.pdf"})
		.SendAnswerToSAP(prgCtx, "KD1", 21, 1, true, "", 1, "voropm@kpo.kz", "Test comment", attachments)
	end
	function Assoc SendAnswerToSAP(Object prgCtx, String sys_id, Integer wf_id, Integer step_id, Boolean ok,
									String errMsg, Integer answer, String responder, String comment = '', RecArray attachments = Undefined)
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined}
		

		String fm = 'ZFM_WF_EXTAPPR_ACTION'	
			
		assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams(
			prgCtx, sys_id,
			"", fm,
			assoc{	"SYS_ID": 	assoc{"name" : "SYS_ID", 	"value":sys_id},
					"WF_ID":	assoc{"name" : "WF_ID", 	"value":wf_id},
					"STEP_ID":	assoc{"name" : "STEP_ID", 	"value":step_id},
					
					"OK":	assoc{"name" : "OK", 	"value": (ok ? 1 : 0)},
					"ERROR":	assoc{"name" : "ERROR", 	"value":errMsg},
					"ANSWER":	assoc{"name" : "ANSWER", 	"value":answer},
					"RESPONDER":	assoc{"name" : "RESPONDER", 	"value":responder},
					"COMMENT":	assoc{"name" : "COMMENT", 	"value":comment},
					"ATTACHMENTS":	assoc{"name" : "ATTACHMENTS", 	"value":attachments}
					},
					"RESULT" )
		
		
		
		echo (Str.Format("%1 : %2", fm, SAPData.SAPreturn))
		if !SAPData.ok
			return SAPData
		end
		
		if SAPData.SAPreturn.CODE != 0
			retVal.ok = false
			retVal.errMsg = Str.Format("%1 - %2", SAPData.SAPreturn.CODE, SAPData.SAPreturn.ERROR)
		end
		
		return retVal
	end
	
	
	function assoc CreateAttachFolder( object prgCtx, integer parentID, string childName )
		
		string	sqlStr = str.format( "select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'",
									parentID, childName )
		assoc	res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if ( !res.ok )
			return res
		end
		
		if( length( res.data ) > 0 )
			return assoc{ "ok" : false, "errMsg" : Str.Format("Folder '%1' already exists", childName) }
		end
		
		dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), parentID )
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem( 0 )
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc( parentNode, childName, allocInfo, undefined )
		
		if ( !res.ok )
			return assoc{ "ok" : false, "errMsg" : str.format( "[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String( res.errMsg ) ) }
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			return assoc{ "ok" : false, "errMsg" : str.format( "[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String( res.errMsg ) ) }
		end
		
		return assoc{ "ok" : true, "errMsg" : "", "node" : newNode }
	end
	
	
	function assoc fetchNodeToFile(Object prgCtx, Integer nodeID, Integer verNum = DAPI.VERSION_GET_CURRENT, String tmpPrefix = "eds")
		Assoc retVal =  assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		
		dapinode node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
		if( isError( node ) )
			retVal.ok = false
			retVal.errMsg = Str.Format("Can't get node ID = %1 : %2", nodeID, Str.String(node))
			return retVal
		end
		
		DAPIVERSION docVer = DAPI.GetVersion(node, DAPI.VERSION_GET_CURRENT)
			
		if IsError(docVer)
			retVal.ok = false
			retVal.errMsg = Str.String(docVer)
			return retVal
		end
		
		String suffix = IsDefined(docVer.pFILETYPE) ? ("." + docVer.pFILETYPE) : ("_" + docVer.pFILENAME)
		String filePath =  $FileUtils.GetTempDirWithName( tmpPrefix ) + "tmp_" + str.string( Date.Systime() ) + "_" + str.string( node.pID ) + suffix
		Dynamic status = DAPI.FetchVersion(docVer, filepath)
		if isError(status)
			retVal.ok = false
			retVal.errMsg = Str.String(status)
			return retVal
		end
		
		retVal.data = filePath
		
		
		// if filename "Test" - we make "Test.pdf"
		// if filename "Test.pdf" - we keep the same "Test.pdf"
		retVal.fileName = Str.ReplaceAll(node.pName, "." + docVer.pFILETYPE, '') + "." + docVer.pFILETYPE
		
		return retVal
	end
	
	function assoc checkPermission( object prgCtx, integer nodeID )
		//$LLIApi.NodeUtil.CheckPermissions( node, { $PModify } )
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( isAdmin )
			return assoc{ "ok" : true }
		end
		integer userID = prgCtx.fUserID
		assoc groupsData = $PAWDATTRIBUTES.Utils.getUserGroups( prgCtx, userID )
		integer		i, len = Length( groupsData )
		list ugList
		for( i = 1; i<=len; i+=1 )
			ugList = list.setAdd( ugList, groupsData[i].id )
		end
		
		dynamic node = DAPI.GetNodeByID(prgCtx.dApiSess(), DAPI.BY_DATAID, nodeID )
		if( isError( node ) )
			return assoc{"ok":false, "errMsg":error.errorToString( node ) }
		end
		string queryRoles = "SELECT kuaf.* " + \
			"FROM DTreeACL acl, KUAF kuaf " + \
			"WHERE acl.DataID=%1 AND acl.RightID = kuaf.ID AND acl.RightID in ( %2 ) AND acl.Permissions >=103299"
		queryRoles = str.format( queryRoles, nodeID, Str.Join( ugList, ", " ) ) 
		assoc	res = $SSCOMMON.Utils.execSQL( prgCtx, this, queryRoles, true )
		if( !res.ok )
			return res
		end
		if( length( res.data ) > 0 )
			return assoc{ "ok" : true }
		end
		
		return assoc{ "ok" : false, "errMsg" : "Sorry. You don't have permission for this document." }
	end
	
	function assoc getNodeBytes( dapinode node )
		DAPIVERSION dVers = DAPI.GetVersion(node, 0)
		object llNode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
		dynamic res = llNode.CheckFetchVersion(node, dVers)
		node = res.Node
		dVers = res.Version
		DAPISTREAM dStream = DAPI.OpenReadVerStream(dVers)
		integer size = dVers.pFileDataSize
		Bytes nodeData = DAPI.VerStreamRead(dStream, size)
		DAPI.VerStreamClose( dVers, dStream )
		return assoc{"ok":true,"data":assoc{"size":size, "bytes":nodeData, "version":dVers.pNumber}}
	end
end
