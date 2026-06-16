package SAPDMUTILS

public object Utils inherits SAPDMUTILS::SapdmutilsRoot
	
	//Adds notification to NTFC queue
	public function void AddNotification(Object prgCtx, String template, Integer unitID, Integer objectID, String paramsXML)
		Dynamic		transResult
		transResult = CAPI.COMMIT
		Dynamic sqlResult
		CAPICONNECT	LLConnect = prgCtx.fDBConnect.fConnection
		
		String sqlStr = "declare a_out number; begin SAPDM_NTFC.queue_add(%1, %2, null, null, null, %3, a_out); end;"
		sqlStr = Str.Format(sqlStr, Str.Quote(template), unitID, Str.Quote(paramsXML))
		
		sqlResult = CAPI.Exec(LLConnect, sqlStr)
		if (IsError(sqlResult))
			transResult = CAPI.ROLLBACK	
		end
		
		CAPI.EndTransaction(LLConnect, transResult)
	end
	
	//Returns TRUE if  lists are the same
	public function Boolean CompareLists(List lst1, List lst2)
		if (IsUndefined(lst1) || IsUndefined(lst2) || Core.Type(lst1) != ListType || Core.Type(lst2) != ListType)
			return false
		end
		
		if (Length(lst1) != Length(lst2))
			return false
		else
			lst1 = List.Sort(lst1, List.Ascending)
			lst2 = List.Sort(lst2, List.Ascending)
			
			Integer i
			for i = 1 to Length(lst2)
				if (lst1[i] != lst2[i])
					return false
				end
			end
		end
		
		return true
	end
	
	public function String DecodeError(String errCode)
		
		String		retVal = errCode
		if length(errCode) <= 0 || errCode == "SAPDM_E0000000"
			retVal = "Undefined error"
		elseif errCode == "SAPDM_E0000001"
			retVal = "Error getting node by id"
		end
		
		if Str.Locate(errCode, "SAPDM_E05") > 0
			
			if Str.Locate(errCode, "SAPDM_E0503") > 0
				
				if errCode == "SAPDM_E0503001"
					retVal = [SAPDMFINARCHIVE_MSG.CanNotCloseThisTypeOfObject]
				elseif errCode == "SAPDM_E0503002"
					retVal = [SAPDMFINARCHIVE_MSG.CanNotCloseFilePartInCurrentStatus]
				end
			end
		end
		
		if Str.Locate(errCode, "SAPDM_E02") > 0
			
			if Str.Locate(errCode, "SAPDM_E0201") > 0
				
				if errCode == "SAPDM_E0201001"
					retVal = [SAPDMSCREENPOTABS_ERROR.NoFilePartForPrintLabels]
				elseif errCode == "SAPDM_E0201002"
					retVal = [SAPDMSCREENPOTABS_ERROR.NoTermForFilePart]
				elseif errCode == "SAPDM_E0201003"
					retVal = [SAPDMSCREENPOTABS_ERROR.FilePartIndexContainsBadSymbols]
				elseif errCode == "SAPDM_E0201004"
					retVal = [SAPDMSCREENPOTABS_ERROR.BoxNameContainsBadSymbols]
				elseif errCode == "SAPDM_E0201005"
					retVal = [SAPDMSCREENPOTABS_ERROR.CanNotPrintReportForOject]
				elseif errCode == "SAPDM_E0201006"
					retVal = [SAPDMSCREENPOTABS_ERROR.CanNotGetTermType]
				elseif errCode == "SAPDM_E0201007"
					retVal = [SAPDMSCREENPOTABS_ERROR.CanNotGetNomenclatureDepartment]
				elseif errCode == "SAPDM_E0201008"
					retVal = [SAPDMSCREENPOTABS_ERROR.CanNotGetNomenclatureYear]
				end
			end
		end
		
		return retVal
	end
	
	public function Object GetAdminSession()
		Object		prgCtx = Undefined
		Dynamic		databaseName = $Kernel.SystemPreferences.GetPrefGeneral( 'DftConnection' )
		
		Assoc		loginInfo = Assoc.CreateAssoc()
					loginInfo.DBConnection = databaseName
					loginInfo.User = 'Admin'
					loginInfo.Password = Undefined
		
		Assoc	prgAssoc = $LLIApi.PrgSession.CreateNewNamed( loginInfo.DBConnection, { loginInfo.User, loginInfo.Password } )
		if( prgAssoc.ok ) 
			prgCtx = prgAssoc.pSession
		end
		
		return prgCtx
	end
	
	//Gets user ID by login. Any user, even deleted users
	public function Integer GetAnyUserIDByName(String userName, Object prgCtx, Integer domainID = 0)
		Integer userID = 0
		
		if ( IsDefined(userName) && Length(userName) > 0 )
			SqlConnection sqlCnct = SQL.AllocFromConnect( prgCtx.fDBConnect.fConnection )
			
			Dynamic result = Sql.Exec( sqlCnct, SQL.NoCache, \
					"select k.* from KUAF k where k.Type = 0 and k.SpaceID = :A1 and ((lower(k.Name) = :A2) or (lower(k.Name) = :A3 || ' (delete) ' || to_char(k.id)) "\
					+ "or (lower(k.Name) = :A4 || ' (удалить) ' || to_char(k.id)))", \
					Str.ValueToString( domainID ), Str.Lower( userName ), Str.Lower( userName ), Str.Lower( userName ) )
			
			if !IsError(result)
				if (Length(result) > 0)
					userID = result[1].ID
				end
			end
		end
		
		return userID
	end
	
	// Get value of XLated string
	public function String GetResourceString(Dynamic resourceName)
		String result = Undefined
		
		if (IsDefined(resourceName))
			String name = resourceName
			
			Dynamic val = $kernel.XlateUtils.LocalizeString(name, name)
			if (IsDefined(val) && Length(val) >= 2)
				result = val[2]
			end
		end
		
		return result
	end
	
	public function Assoc GetRetVal( Boolean includeResults = false )
		
		Assoc		retVal = Assoc.CreateAssoc()
					retVal.ok = false
					retVal.errMsg = ""
		
		if includeResults
			retVal.Results = Assoc.CreateAssoc()
			retVal.Results.errorList = List.Allocate(0)
			retVal.Results.successList = List.Allocate(0)
		end
		
		return retVal
	end
	
	//Gets user ID by login
	public function Integer GetUserIDByName(String userName, Object prgCtx, Integer domainID = 0)
		Integer userID = 0
		
		if (IsDefined(userName) && Length(userName) > 0)
			SqlConnection sqlCnct = SQL.AllocFromConnect(prgCtx.fDBConnect.fConnection)
			
			Dynamic result = Sql.Exec(sqlCnct, SQL.NoCache, \
				"select * from KUAF where Type=0 and SpaceID=:A1 and lower(Name)=:A2 and Deleted=0", Str.ValueToString(domainID), Str.Lower(userName))
			
			if !IsError(result)
				if (Length(result) > 0)
					userID = result[1].ID
				end
			end
		end
		
		return userID
	end
	
	public function Boolean isNumber( String InputString )
		
		if !isDefined(InputString) || length(InputString) == 0
			return false
		end
		
		String clearnumbers = Str.Strip( InputString, '0123456789' )
		Boolean yes = true, no = false
		return (length(clearnumbers) == 0) ?yes :no
	end
	
	script RenameObject
		
		function Assoc RenameObject(Object prgCtx, DAPINODE node, String newName, Boolean bCaseOrBinder = false)
			Assoc 	retVal  = Assoc.CreateAssoc()
					retVal.ok = true
			
			retVal = Rename(prgCtx, node, newName)
			if !retVal.ok
				return retVal
			end
			
			Assoc res =  $LLIAPI.LanguagePkg.GetMetadataLanguagesEnabled( prgCtx )
			if res.ok
				Dynamic enabledLanguages = res.metadataLanguages
				Dynamic rec
				Assoc 	names
				for rec in enabledLanguages
					names.( rec.LanguageCode ) = newName
				end
				if length( names ) > 0
					
					retVal = Rename(prgCtx, node, names)
					if !retVal.ok
						return retVal
					end
					if (bCaseOrBinder)
						DAPINODE parent = DAPI.GetNodeById(prgCtx.DSession().fSession, node.pParentId)
						if (!IsError(parent))
							Assoc checkAssoc = $sscommon.NodeUtils.GetNameAssoc(prgCtx, names, node.pParentId, node.pSubType, parent, undefined)
							if checkAssoc.ok
								Assoc test = Assoc.CreateAssoc()
								test = node.pExtendedData
								test.name = checkAssoc.name
								node.pExtendedData = test
								DAPI.UpdateNode(node)
								node = DAPI.GetNodeById(prgCtx.DSession().fSession, node.pId)
								if (IsError(node))
									retVal.Ok = false
									retVal.errMsg = [SAPDMDOCIMPORT_ERROR.GETNODE_ERROR]+ "  "+ Str.ValueToString(node.pId)
									return retVal
								end
							end
						end
					end
				end
			end
			
			return retVal
		end
		
		function Assoc Rename(Object prgCtx, DAPINODE node, Dynamic newName)
			
			Assoc 		retVal = Assoc.CreateAssoc()
						retVal.ok = false
						retVal.errMsg = ""
			Integer		checkVal = DAPI.RenameNode( node, newName )
			if checkVal == DAPI.OK
				checkVal =  DAPI.UpdateNode(node)
				if checkVal != DAPI.OK
					retVal.errMsg = [SAPDMDOCIMPORT_ERROR.CANNOTUPDATENODE]
					return retVal
				end
				
				node = DAPI.GetNodeById(prgCtx.DSession().fSession, node.pId)
				if !isError(node) && isDefined(node)
					retVal.ok = true
				else
					retVal.errMsg =[SAPDMDOCIMPORT_ERROR.GETNODE_ERROR]+ "  "+ Str.ValueToString(node.pId)
				end
			else
				retVal.errMsg=[SAPDMDOCIMPORT_ERROR.CANNOTRENAME]
			end
		
			return retVal
		end
	endscript
	
	script SetSysNumber
		
		function boolean SetSysNumber( Object prgCtx, DAPINODE node, Integer unitId = -1 )
			
			if (!IsDefined(node))
				return false
			end
			
			String SysNumber
			Dynamic  dbResults
			CAPICONNECT LLConnect = prgCtx.fDBConnect.fConnection
			
			String  subtype = Str.ValueToString( node.pSubType )
			List  subtypes = Str.Elements ( $Kernel.SystemPreferences.GetPref('sapdmutils', 'SapdmSysNumberGenerateSubtypes', undefined), ',' )
			if subtype in subtypes
				//first - get the sysnumber value
				String Request = $Kernel.SystemPreferences.GetPref('sapdmutils', 'GenerateSapdmSysNumberRequest', undefined)
				Request = Str.Format( Request, 'SYS_NUMBER' )
				dbResults = CAPI.Exec(LLConnect, Request )
				
				if ( !IsError( dbResults ) && Length( dbResults ) > 0 )
					//Set the generated value
					SysNumber = Str.String( dbResults[1].SYS_NUMBER ) + '_'
					
					//Concate with current unit_id
					if (unitId<0)
						Assoc Unit = .GetCurrentUnit(prgCtx)
						if IsDefined(Unit)
							unitId = Unit.id
						end	
					end
					SysNumber = SysNumber + Str.ValueToString(unitId)
					
					if !IsError(node) && !IsError(node.pID)
						SetNickname( prgCtx, node, SysNumber )
					end
					return true
					
				else
					return false
				end
			else
				return false
			end
		end
		
		function Assoc GetNickname( Object prgCtx, DAPINODE node )
			
			Assoc		retVal
			Dynamic		apiError
			Dynamic		result
			String		errMsg
			
			Boolean		ok = TRUE
			String		nickname = undefined
			
			if ( IsDefined( $Kernel.ModuleSubsystem.GetItem( 'nickname' ) ) )
				
				result = $Nickname.NicknameUtils.FindNickname( prgCtx, node.pID )
				
				if ( result.ok )
					// Success means there is a nickname
					nickname = result.Nickname
				end
			end
			
			if ( IsUndefined( retVal.ok ) )
				retVal.ok = ok
				retVal.errMsg = errMsg
				retVal.apiError = apiError
				retVal.nickname = nickname
			end
			
			return retVal
		end
		
		function Assoc SetNickname( Object prgCtx, DAPINODE node, String nickname )
			
			Assoc		retVal
			Dynamic		apiError
			Dynamic		result
			String		errMsg
			String		oldNickname
			
			Boolean		ok = TRUE
			
			if ( IsUndefined( $Kernel.ModuleSubsystem.GetItem( 'nickname' ) ) )
			
				// Module not installed - is a nickname being specified?
				
				if ( IsDefined( nickname ) )
					ok = FALSE
					errMsg = [DOCMANSERVICE_ERRMSG.NicknameModuleNotInstalled]
				end
			else
				// Get current nickname, determine whether no-op, remove or update 
				
				result = GetNickname( prgCtx, node )
				
				if ( !result.ok )
					ok = FALSE
					errMsg = result
				else
					oldNickname = result.Nickname
					
					if ( oldNickname != nickname )
						
						if ( IsUndefined( nickName ) )
							
							// Remove nickname
							
							result = $Nickname.NicknameUtils.RemoveNickname( prgCtx, node.pID )
							
							if ( !result.ok )
								ok = FALSE
								retVal = result	
							end
						else
							// Set a new nickname
							
							result = CheckNickname( nickname )
							
							if ( !result.ok )
							
								ok = FALSE
								retVal = result	
							else
								result = $Nickname.NicknameUtils.UpdateNickname( prgCtx, node.pID, nickname )
								
								if ( !result.ok )
									ok = FALSE
									retVal = result	
								end
							end
						end
					end
				end
			end
			
			if ( IsUndefined( retVal.ok ) )
				retVal.ok = ok
				retVal.errMsg = errMsg
				retVal.apiError = apiError
			end
			
			return retVal
		end
		
		function Assoc CheckNickname( String nickname )
			
			Assoc	retval
			String	ch
			Boolean	isNumber
			
			String	invalidChars = "!%()-{}[] ;""'<>?,./\"
			
			retval.ok = TRUE
			
			if ( Length( nickname ) > 40 )
				
				retval.ok = FALSE
				retval.errMsg = Str.Format( [DOCMANSERVICE_ERRMSG.TheNicknameMustBe1CharactersOrLess], 40 )
				
			elseif ( Length( nickname ) == 0 )
				
				retval.ok = FALSE
				retval.errMsg = [DOCMANSERVICE_ERRMSG.TheNicknameCannotBeEmpty]
			else
			
				isNumber = TRUE
				
				for ch in nickname
				
					if ( IsDefined( Str.Locate( invalidChars, ch ) ) )
						
						retval.ok = FALSE
						retval.errMsg = Str.Format( [DOCMANSERVICE_ERRMSG.TheNicknameCannotContainTheFollowingCharacters1], invalidChars )
						break
					end
					
					if ( ch < '0' || ch > '9' )
						
						isNumber = FALSE
					end
				end
				
				if ( retval.ok && isNumber )
					
					retval.ok = FALSE
					retval.errMsg = [DOCMANSERVICE_ERRMSG.TheNicknameCannotBeANumber]
				end		
			end	
			
			if ( !retval.ok )
				
				retval.errorCode = "InvalidNickname"
			end
			
			return retval
		end
	endscript
	
	// Check if string is Undefined or Empty
	public function Boolean StringIsNullOrEmpty(String s)
		if (IsUndefined(s) || IsError(s) || Str.Trim(s) == "")
			return true
		end
		
		return false
	end
	
	script _test
		
		echo('SAPDMUtils test')
		Object prgCtx
		Assoc	checkVal = $UNITTEST.Utils.GetProgramSession( 'Admin', 'livelink' )
		if ( checkVal.ok == TRUE )
			
				prgCtx = checkVal.prgCtx
		else
				 
				return undefined
		end
		Integer docId = 40618
		DAPINODE target = DAPI.GetNodeById(prgCtx.DSession().fSession,docId)
		
		Assoc attrDataTarget = $sapdmutils.utils.getNodeAttrData(prgCtx,target)
		String attrFullName
		attrFullName = $sapdmutils.utils.getParam(prgCtx,'test001') 
		
		if (IsDefined(attrFullName))
			
			$sapdmutils.utils.setAttrValue(prgCtx,attrDataTarget,attrFullName ,"C")
			$sapdmutils.utils.setNodeAttrData(prgCtx,target,attrDataTarget)
		end
	
	endscript
	
	/*
	Description: Function performs SQL query in Content Server database
	*/
	
	public function RecArray doSQLQuery(Object prgCtx, String query)
		RecArray sqlResult
		CAPICONNECT		LLConnect = prgCtx.fDBConnect.fConnection
		.logMessage("sapdmutils" ,"doSQLQuery. Query: "+query, 5) //debug message
		sqlResult = CAPI.Exec(LLConnect,query)
		if (IsDefined(sqlResult))
			.logMessage("sapdmutils" ,"doSQLQuery. Query  returned records: "+Str.ValueToSTring(Length(sqlResult)), 5) //debug message
		end
		return sqlResult
	end

	//Generates XML - parameters for invoking AddNotification
	
	public function String generateNTFCParamsList(Object prgCtx, String serviceName, String errorCode, String errorMessage, List additionalRecepients, Date errorDateTime, Integer dataID)
		String result
		
		Object obj = $XML.XmlUtil.GetWriter(Undefined)
		if (IsDefined(obj) && IsNotError(obj) && IsDefined(obj.Writer) && IsNotError(obj.Writer))
			Object writer = obj.Writer
			
			Assoc enptyAttrs = Assoc.CreateAssoc() 
			writer.StartElement("rows", enptyAttrs) 
			
			writer.fIndentLevel = writer.fIndentLevel + 1
			writer.SetIndentSpace(writer.fIndentSpace) 
			
			Assoc attrs = Assoc.CreateAssoc()
			attrs.name = "ServiceName"
			writer.WriteElement("row", serviceName, attrs) 
			
			attrs = Assoc.CreateAssoc()
			attrs.name = "ErrorCode"
			writer.WriteElement("row", errorCode, attrs)
			
			attrs = Assoc.CreateAssoc()
			attrs.name = "ErrorMessage"
			writer.WriteElement("row", errorMessage, attrs)
				
			attrs = Assoc.CreateAssoc()
			attrs.name = "ErrorDateTime"
			writer.WriteElement("row", Date.DateToString(errorDateTime, "%d %B %Y %H:%M"), attrs)
			
			attrs = Assoc.CreateAssoc()
			attrs.name = "DataID"
			writer.WriteElement("row", Str.ValueToString(dataID), attrs)
			
			String recepientsStr = ''
			//get recepients IDs:
			if (IsDefined(additionalRecepients) && Length(additionalRecepients) > 0)
				Dynamic item
				for item in additionalRecepients
					if (IsDefined(item) && IsNotError(item))
						if (Type(item) == IntegerType)
							recepientsStr += Str.ValueToString(item) + ';'
						end
						if (Type(item) == StringType)
							Integer id = .GetUserIDByName(item, prgCtx)
							recepientsStr += Str.ValueToString(id) + ';'
						end
					end
				end
				if (Length(recepientsStr) > 1)
					Integer len = Length(recepientsStr) - 1
					recepientsStr = recepientsStr[1:len]
				end
			end
			
			if (IsDefined(recepientsStr))
				attrs = Assoc.CreateAssoc()
				attrs.name = "Recepients"
				writer.WriteElement("row", recepientsStr, attrs)
			end
			writer.EndElement() // root-node 
			result = writer.GetBuffer() 
		end
		
		return result
	end
	
	/*
	Author: Alexey Goncharov
	Type: Function
	Name: getAttrValues
	Description: Returns cetrtain category values from attrdata. Attrdata is a structure from API
				
	Parameters:
		attrData
		catName  
		attrName  
		unit  
	
		
	Returns: (String) attribute  value 
	*/
	
	public function List getAttrValues(Object prgCtx,Assoc attrData,String attrFullName)
		if IsDefined(attrData) && IsFeature(attrData,"AttrOrder" ) && (Length( attrData.AttrOrder ) > 0)
			Assoc attrNameDetails = .getAttributeNameDetails(prgCtx,attrFullName)
			if (IsDefined(attrNameDetails))
			String catName = attrNameDetails.categoryName
			String attrName = attrNameDetails.attributeName
			Assoc rootSet = AttrData
			List categoryItem
			for categoryItem in rootSet.AttrOrder
				//String ss =rootSet.attrDefinition.( categoryItem ).DisplayName
				if Str.Cmp(rootSet.attrDefinition.( categoryItem ).DisplayName , catName) == 0
					Assoc		setDefTree = rootSet.AttrDefinition.( categoryItem )
					Assoc		valueTree = rootSet.AttrData.( categoryItem )
					
					if Length( setDefTree.Children ) != 0
						Assoc childAttr
						for childAttr in setDefTree.Children
							String sss = childAttr.DisplayName
							if Str.Cmp(sss,attrName)==0
								if (Length(valueTree.Values)>0)
									Dynamic childValAssoc = valueTree.Values[ 1 ].( childAttr.ID )
									return childValAssoc.values
								end
								break
							end
							
						end
					end
					break
				end
			end
			end
		end
		return List.Allocate(0)
	end
	
	public function Assoc getAttributeNameDetails(Object prgCtx,String attrFullName,String profileTypeName = undefined)
	
		String separator = "$$$"
		String signOfList = "{'"
		Integer separatorIndex = Str.Locate(attrFullName,separator)
		Integer signOfListIndex = Str.Locate(attrFullName,signOfList)
		
		
		String suffix = "_UNKNOWN"
		if IsDefined(profileTypeName)
			suffix = "_"+profileTypeName
		end
		Dynamic cachedValue = .getCachedValue(prgCtx,"SAPDMSESSION","ATTRDETAILS"+suffix+"_"+attrFullName)
		if (IsDefined(cachedValue))
			return cachedValue
		end
		
		if (IsDefined(separatorIndex) || (IsDefined(signOfListIndex) && (signOfListIndex == 1)))
			Assoc result1 = Assoc.CreateAssoc()
			Assoc splittingResult = .splitString(attrFullName, separator)
			if (! IsDefined(splittingResult))
				return undefined
			end
			result1.categoryName = splittingResult.first
			result1.attributeName = splittingResult.second
			return result1
		end
		Integer firtsDollarIndex = Str.Locate(attrFullName,"$")
		if (IsDefined(firtsDollarIndex) && (firtsDollarIndex == 1))
			attrFullName = attrFullName[2:Length(attrFullName)]
		end
		String sql1 = "select c.attrcode, a.categoryname, a.attrname from sapdm_csattributes a " + \
		"inner join sapdm_csattributecodes c on a.attrcode=c.system_id " + \
		"inner join sapdm_documenttypesubtypes d on d.system_id=c.card_type "  + \
		"where UPPER(d.name) = UPPER('%profileTypeName%') and UPPER(c.attrcode)=UPPER('%attrCode%')"
		String sql2 = "select c.attrcode, a.categoryname, a.attrname from sapdm_csattributes a " + \
		"inner join sapdm_csattributecodes c on a.attrcode=c.system_id " + \
		"where UPPER(c.attrcode)=UPPER('%attrCode%')"
		String sqlStr = sql2
		if (IsDefined(profileTypeName))
			sqlStr = sql1
			sqlStr = Str.ReplaceAll(sqlStr,"%profileTypeName%",profileTypeName)
		end
		sqlStr = Str.ReplaceAll(sqlStr,"%attrCode%",attrFullName)
		Dynamic		recs
		
		Dynamic rec
		recs = .doSQLQuery(prgCtx,sqlStr)
		
		
		if (!IsError(recs))
			for rec in recs
				Assoc result = Assoc.CreateAssoc()
				result.categoryName = rec.categoryname
				result.attributeName = rec.attrname
				.setCachedValue(prgCtx,"SAPDMSESSION","ATTRDETAILS"+suffix+"_"+attrFullName,result)
				return result
			end	
		end
		return undefined
	end
	
	/*
	Author: Alexey Goncharov
	Type: Function
	Name: getAttributeProperties
	Description: Function returns category id and attribute id for  attribute .
					Attribute description is in the following format <Category Name>$$$<Attribute Name> or it contains attribute code
				Only categories from category volume are considered
	Parameters:
		prgCtx (Object) - session context object  PrgSession 
		attributeFullName (String) -  Attribute description is in the following format <Category Name>$$$<Attribute Name>
		
	Returns: (Assoc) - Assoc contains fields
						categoryid - category id
						attributeid - attribute id
	*/
	
	public function Assoc getAttributeProperties(Object prgCtx,String attributeFullName)
		
		DAPIVERSION	version
		Assoc versionInfo
		Assoc attribute
		List attributes
		
		//Take categoryName and attributeName from attributeFullName
		.logMessage("sapdmutils" ,"getAttributeProperties. attributeFullName = "+attributeFullName, 4) //debug message
		String categoryName
		String attributeName
		
		Dynamic cachedValue = .getCachedValue(prgCtx,"SAPDMSESSION","ATTRPROPS_"+attributeFullName)
		if (IsDefined(cachedValue))
			return cachedValue
		end
		
		Assoc attrAssoc = .getAttributeNameDetails(prgCtx,attributeFullName)
		categoryName = attrAssoc.categoryName
		attributeName = attrAssoc.attributeName
		
		.logMessage("sapdmutils" ,"getAttributeProperties. categoryName = "+categoryName, 4) //debug message
		.logMessage("sapdmutils" ,"getAttributeProperties. attributeName = "+attributeName, 4) //debug message
		DAPINODE category = .searchCategory(prgCtx,categoryName)
		
		if !IsDefined(category )
				.logMessage("sapdmutils" ,"getAttributeProperties. Category not found", 4) //debug message
			return undefined
		end
		
		Integer ii
		Integer ll
		//look for attribute name
		Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( category.pSubType )
		if category.pVersionNum > 0
			version = DAPI.GetVersion( category, category.pVersionNum )
			
			if !IsError( version )
				versionInfo = llnode.NodeFetchVersion( category, version )
				
				if IsDefined(versionInfo)
					
					if IsDefined(versionInfo.Content.children)
						attributes = versionInfo.Content.children
						//	for attribute in attributes
						ll = Length(attributes)
						for ii = 1 to ll
						attribute = attributes[ii]
							if (Str.Cmp(attribute.DisplayName,attributeName)==0)
								.logMessage("sapdmutils" ,"getAttributeProperties. Attribute info found", 4) //debug message
								Assoc result = Assoc.CreateAssoc()
								result.categoryid = category.pID
								result.attributeid = attribute.ID
								result.attributeorder = ii
								.setCachedValue(prgCtx,"SAPDMSESSION","ATTRPROPS_"+attributeFullName,result)
								return result
							end
						end
					end
				end
			end
		end
		.logMessage("sapdmutils" ,"getAttributeProperties. Attribute info not found", 4) //debug message
		return undefined
	end
	
	//Gets specified attribute value
	//Author: Alexey Ovchinnikov
	public function Dynamic getAttributeValue(Assoc attrData, String attributeName, Integer categoryID)
		Dynamic result = Undefined
		Dynamic category = Undefined
		
		if (!IsUndefined(attrData) && IsFeature(attrData, "AttrDefinition") && Length(attrData.AttrDefinition) > 0)
			if (IsFeature(attrData, "AttrData") && Length(attrData.AttrData) > 0)
				if (IsFeature(attrData, "AttrGroupNames") && Length(attrData.AttrGroupNames) > 0)
					List catItem
					for catItem in attrData.AttrGroupNames
						if (!IsUndefined(catItem) && Length(catItem) > 0 && !IsUndefined(catItem[1]) && Length(catItem[1]) > 0\
							&& !IsUndefined(catItem[1][1]))
							if (catItem[1][1] == categoryID)
								//Category found
								category = catItem[ 1 ]
								break
							end
						end
						
					end
					Integer id = Undefined
					if (!IsUndefined(category))
						//Now try to find attribute name
						Assoc attribute
						if (IsDefined(attrData.AttrDefinition) && IsDefined(attrData.AttrDefinition.(category)) && IsDefined(attrData.AttrDefinition.(category).Children))
							for attribute in attrData.AttrDefinition.(category).Children
								if (IsDefined(attribute) && attribute.DisplayName == attributeName)
									id = attribute.ID
									break
								end
							end
						end
					end
					
					if (!IsUndefined(id))
						//ID found
						if (IsDefined(attrData.AttrData) && IsDefined(attrData.AttrData.(category)) && IsDefined(attrData.AttrData.(category).Values)\
							&& Length(attrData.AttrData.(category).Values[1]) > 0 && IsDefined(attrData.AttrData.(category).Values[1].(id)) &&\
							IsDefined(attrData.AttrData.(category).Values[1].(id).Values && Length(attrData.AttrData.(category).Values[1].(id).Values[1]) > 0))
							
							result = attrData.AttrData.(category).Values[1].(id).Values[1]
						end
					end
				end
			end
		end
		return result
	end
	
	public function Dynamic getCachedValue(Object prgCtx,String namespace,String cacheKey)
		if (!IsDefined(prgCtx.fUSession) || IsError(prgCtx.fUSession))
			return undefined
		end
		if (!IsDefined(prgCtx.fUSession.fUserId) || IsError(prgCtx.fUSession.fUserId))
			return undefined
		end
		String ns = namespace + "_" + Str.ValueToString(prgCtx.fUSession.fUserId)
		Assoc checkVal = $LLIAPI.MemcachedUtil.GetValue( prgCtx, ns, cacheKey )
		
		if IsFeature(checkVal,"ok") && ( checkVal.ok == TRUE )
		
			boolean found = IsFeature(checkVal,"found")?checkVal.found:false
			
			if ( found )
			
				return checkVal.value
			else
				return undefined
			end
		end
		return undefined
	end
	
	// Gets all categories of specified node
	// Returns list of Assoc with attributes: CategoryID, CategoryName
	public function List getCategoryList(Object prgCtx, Assoc attrData)
		List items = {}
		
		List catItem
		if (!IsUndefined(attrData) && !IsUndefined(attrData.AttrGroupNames) && Length(attrData.AttrGroupNames) > 0)
			for catItem in attrData.AttrGroupNames
				if (Length(catItem) > 0)
					Assoc ac = Assoc.CreateAssoc()
					ac.CategoryID = catItem[1][1]
					ac.CategoryName = catItem[2]
					items += {ac}
				end
			end
		end
		
		return items
	end
	
	public function Assoc getContainerItemList(Object prgCtx, Integer containerId,List subTypes, List items = undefined)
		
		DAPINODE container = DAPI.GetNodeByID( prgCtx.DSession().fSession, containerId )
		List containerItems = DAPI.ListSubNodes(container)
		
		Assoc result = Assoc.CreateAssoc()
		result.ok = true
		result.items =   List.Allocate(0)
		if (IsDefined(items))
			result.items = items
		end
		DAPINODE item
		Integer subType
		for item in containerItems
			for subType in subTypes
				if (item.pSubType == subType)
					result.items = List.SetAdd(result.items,item)
				end	
			end	
		end
		
		for item in containerItems
			
			result = .getContainerItemList(prgCtx,item.pId,subTypes,result.items)
		end
		
		return result
	end
	
	/*
	Author: Alexey Goncharov
	Type: Function
	Name: getCurrentUnit
	Description: Returns users current unit
				Uses sql_current_unit setting in ini-file. sql_current_unit is a SQL query
	Parameters:
		prgCtx (Object) - session context object  PrgSession 
	 
	Returns: (Assoc) unit info 
					id (Integer) system id
					department (String) unit department id
					name(String) unit name
	
	*/
	
	public function Assoc getCurrentUnit( Object prgCtx, String userName = undefined )
		
		String unitSQL 
		RecArray recs
		Record rec
		Assoc result
		
		//Define current user
		if (!IsDefined(userName))
			userName = .getCurrentUserAccountName(prgCtx)
		end
		//testCache
		String suffix = "_ALL"
		if IsDefined(userName)
			suffix = userName
		end
		Dynamic cachedValue = .getCachedValue(prgCtx,"SAPDMSESSION","UNIT_"+suffix)
		if (IsDefined(cachedValue))
			return cachedValue
		end
		
		.logMessage("sapdmutils" ,"getCurrentUnit. userName = "+userName, 5) //debug message
		//Read criteria from ini
		unitSQL = $Kernel.SystemPreferences.GetPref('sapdmutils', 'sql_current_unit',undefined) 
		if (IsDefined(unitSQL))
			//Prepare criteria
			unitSQL =Str.Format(unitSQL,userName)
			//Search...
			recs = .doSQLQuery(prgCtx,unitSQL)
			for rec in recs
				if (IsDefined(rec.unit_id))
					result = Assoc.CreateAssoc()
					Integer unitId = rec.unit_id
					result.id = unitId
					Integer depId = rec.department_id
					result.department = depId
					result.name = rec.unit_name
				.logMessage("sapdmutils" ,"getCurrentUnit. unitId = "+Str.ValueToString(unitId), 5) //debug message
					.setCachedValue(prgCtx,"SAPDMSESSION","UNIT_"+userName,result)
					return result
				end
			end	
		end
		.logMessage("sapdmutils" ,"getCurrentUnit. Found nothing", 5) //debug message
		return undefined
		
	end
	
	public function getCurrentUserAccountName(Object prgCtx)
		Dynamic cachedValue = .getCachedValue(prgCtx,"SAPDMSESSION","CURRENT_USER_NAME")
			if (IsDefined(cachedValue))
				return cachedValue
			end
		
		Object		uapiCtx = prgCtx.USession()
		RecArray userRecords = UAPI.GetByID(uapiCtx.fSession, uapiCtx.fUserID )
		 .setCachedValue(prgCtx,"SAPDMSESSION","CURRENT_USER_NAME",userRecords[1].Name)
		return  userRecords[1].Name
	end
	
	public function String getDocNumber(Object prgCtx, DAPINODE node)
		Object serviceNode = $DocManService.ServiceNodeRegistry.GetServiceNode( node.pSubType, "GenericNode" )
		String DocNumberStr = Str.ValueToString(node.pId)
		if isdefined(serviceNode)
			Assoc nick = serviceNode.GetNickname( prgCtx, node )
			if (nick.ok && IsDefined(nick.nickName))
				DocNumberStr = nick.nickName
				if (Str.Chr( DocNumberStr, '_')>0)
					DocNumberStr = DocNumberStr[1:Str.Chr( DocNumberStr, '_')-1]
				end
			end
		end
		return DocNumberStr
	end
	
	public function String getDocNumberById(Object prgCtx, integer nodeId)
		DAPINODE node  = DAPI.GetNodeById( prgCtx.DSession().fSession,nodeId)
		if (!IsDefined(node) || IsError(node))
			return ""
		end
		return .getDocNumber(prgCtx,node)
	
	end
	
	public function Dynamic getFirstAttrValue(Object prgCtx,DAPINODE	node, String attrFullName)
		
		Assoc attrData = .getNodeAttrData( prgCtx, 	node)
		if (IsDefined(attrData))
			List values = .getAttrValues(prgCtx,attrData,attrFullName)
			if (IsDefined(values) && Length(values)>0)
				return values[1]
			end
		end	
		
		return undefined
	end
	
	public function List getGroupsByCode(Object prgCtx, String groupNameOrCode, Integer userId ,Integer unitId = -1 )
		
		List groups = List.Allocate(1)
		groups[1] = groupNameOrCode
		
		Object		uapiCtx = prgCtx.USession()
		
		Dynamic rec
		if (unitId<0)
			RecArray userRecords = UAPI.GetByID(uapiCtx.fSession, userId )
			if (IsDefined(userRecords) && Length(userRecords)>0)
				String userName = userRecords[1].Name
				Assoc unitAssoc
				unitAssoc = .getCurrentUnit(prgCtx,userName)
				if (IsDefined(unitAssoc))
					unitId = unitAssoc.id
				end
			end
		end	
		if ( unitId>0 )
			CAPICONNECT		LLConnect = prgCtx.fDBConnect.fConnection
			String sqlGetCroupByCode = "select k.name groupName from sapdm_group_ext t inner join KUAF k on k.id = t.group_id where UPPER(t.type_group) = UPPER('"+groupNameOrCode+"') and t.unit_id="+Str.ValueToString(unitId)
			Dynamic sqlRes  = CAPI.Exec(LLConnect,sqlGetCroupByCode)
			
			if (!IsError(sqlRes))
				Integer len = Length(sqlRes)
				if (len>0)
					groups = List.Allocate(len)
					Integer ii=1
					for rec in sqlRes
						groups[ii] = rec.groupName
						ii += 1
					end
				end
			end	
		
		end	
		return groups
	end
	
	public function Assoc getNodeAttrData(Object prgCtx, DAPINODE	node)
		Boolean		removeNonInherit = FALSE,
					srcRemoveNonInherit = TRUE
		
		Integer		cacheID = 0,
					secSourceID = 0,
					secSourceVNum = 0,
					version = -1,
					sourceType
		
		version = node.pVersionNum
		
		Assoc attrData = Assoc.CreateAssoc()
		Object		lliApi = $LLIApi
		sourceType = lliApi.AttrSourceOriginal
		
		Dynamic attrInfo = $LLIApi.AttrUtil.GetAttrDataWithSourceOption( \
									prgCtx, \
									cacheID, \
									node.pID, \
									version, \
									removeNonInherit, \
									sourceType, \
									secSourceID, \
									secSourceVNum, \
									srcRemoveNonInherit )
		if (attrInfo.ok)
			
			attrData.AttrDefinition = attrInfo.AttrData.fDefinitions
			attrData.AttrData = attrInfo.AttrData.fData
			attrData.AttrOrder = attrInfo.AttrData.AttrGroupList()
			attrData.AttrGroupNames = attrInfo.AttrData.AttrGroupNameList()
			attrData.AttrAssoc = attrInfo.AttrData
		else	
			attrData = undefined
		end	
		return attrData
	end
	
	public function String getNodeMimeType(DAPINODE node)
		if isError(node) || !isDefined(node)
			return ""
		end
		Integer verNum =  DAPI.NumVersions(node)
		DAPIVERSION lastVer = DAPI.getVersion(node,verNum)
		if (IsDefined(lastVer) )
			return lastVer.pMIMEType 
		else
			return ""
		end
	end
	
	/*
	Author: Alexey Goncharov
	Type: Function
	Name: getParameter
	Description: Returns parameter value from setting tables or from ini file
				
	Parameters:
		prgCtx (Object) - session context object  PrgSession 
		documentId - document id
		parameterName -parameter name
		unit - unit code
		docSubtype - document subtypecode
		
	Returns: (String) parameter value 
	*/
	public function String getParam(Object prgCtx,String parameterName, integer unit = -1, integer docSubtype = -1, boolean noCache = false)
		String parameterSQL
		String parameterSQLTemplate
		Record rec
		RecArray recs
		RecArray units
		Record unitrec
		String result
		
		.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+" unit = "+Str.ValueToString(unit)+" docSubtype = "+  Str.ValueToString(docSubtype), 5) //debug message
		//testCache
		String osuffix = ""
		
		osuffix = "_"+(unit<0?"U_NONE":"U_"+Str.ValueToString(unit))
		osuffix = osuffix+"_"+(docSubtype<0?"DT_NONE":"DT_"+Str.ValueToString(docSubtype))
		 
		Dynamic cachedValue = .getCachedValue(prgCtx,"SAPDMSESSION"+osuffix,"PARAM_"+parameterName)
		if (!noCache and IsDefined(cachedValue))
			return cachedValue
		end
		String parentUnitSQLTemplate =  $Kernel.SystemPreferences.GetPref('sapdmutils', 'sql_unit_parent',undefined) 
		String parentUnitSQL
		if (!IsDefined(parameterName))
			return undefined
		end
		if ( docSubtype>0 && unit>0)
			parameterSQLTemplate = $Kernel.SystemPreferences.GetPref('sapdmutils', 'sql_docsubtype_parameter',undefined) 
		elseif	( unit>0)
			parameterSQLTemplate = $Kernel.SystemPreferences.GetPref('sapdmutils', 'sql_unit_parameter',undefined)
		else 	
			parameterSQLTemplate = $Kernel.SystemPreferences.GetPref('sapdmutils', 'sql_general_parameter',undefined)
		end
		boolean doSearch = true
		integer limit=1
		if (IsDefined(parameterSQLTemplate))
		
			while (doSearch && limit<100)
				limit +=1
				//Prepare criteria
				parameterSQL =Str.Format(parameterSQLTemplate,parameterName, Str.ValueToString( unit), Str.ValueToString( docSubtype))
				//Search...
				
				recs = .doSQLQuery(prgCtx,parameterSQL)
				if (!IsDefined(recs) || Length(recs)<=0)
					//looking for parent unit
					if (unit<0)
						.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+" not found. Trying to get it from ini", 5) //debug message
						//tried to find general parameter indeed, but it has'not been found
						doSearch = false
						result =  .processTemplateWithReplacers(prgCtx,$Kernel.SystemPreferences.GetPref('sapdmparams', parameterName, undefined),unit )
						.setCachedValue(prgCtx,"SAPDMSESSION"+osuffix,"PARAM_"+parameterName,result)
						return result
					else
						//looking for parent unit
						.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+" not found. Trying to get it from settings for parent unit", 5) //debug message
						parentUnitSQL =Str.Format(parentUnitSQLTemplate, Str.ValueToString( unit))
						units = .doSQLQuery(prgCtx,parentUnitSQL)
						if (!IsDefined(units) || Length(units)<=0 )
							.logMessage("sapdmutils" ,"getParam. Parent for unit = "+Str.ValueToString(unit)+" not found. Trying to check global parameter", 5) //debug message
							parameterSQLTemplate = $Kernel.SystemPreferences.GetPref('sapdmutils', 'sql_general_parameter',undefined)
							unit = -1
							//try to fing general parameter at the next turn
						else
							unitrec = units[1]
							if (IsFeature(unitrec,"parent_unit_id") && (IsDefined(unitrec.parent_unit_id)))
								
								unit = unitrec.parent_unit_id
							else
								.logMessage("sapdmutils" ,"getParam. Parent for unit = "+Str.ValueToString(unit)+" not found. Trying to check global parameter", 5) //debug message
								parameterSQLTemplate = $Kernel.SystemPreferences.GetPref('sapdmutils', 'sql_general_parameter',undefined)
								unit = -1
								//try to fing general parameter at the next turn
							end
						end
						doSearch = true
					end
				else
					rec = recs[1]
					doSearch = false
					if (IsFeature(rec,"value"))
						//value found
						.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+"  found! Value = "+rec.value, 5) //debug message
						result =  .processTemplateWithReplacers(prgCtx,rec.value,unit)
						.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+"  found! Value after repplacers processing  = "+result, 5) //debug message
						.setCachedValue(prgCtx,"SAPDMSESSION"+osuffix,"PARAM_"+parameterName,result)
						return result
					else
						//something wrong in sql
						.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+" not found.Something wrong in sql. Trying to get it from ini", 5) //debug message
						result =  .processTemplateWithReplacers(prgCtx,$Kernel.SystemPreferences.GetPref('sapdmparams', parameterName, undefined),unit )
						.setCachedValue(prgCtx,"SAPDMSESSION"+osuffix,"PARAM_"+parameterName,result)
						return result
					end
				end
			end
		else
			.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+" not found.Something wrong in parameterSQLTemplate. Trying to get it from ini", 5) //debug message
			result =  .processTemplateWithReplacers(prgCtx,$Kernel.SystemPreferences.GetPref('sapdmparams', parameterName, undefined),unit )
			.setCachedValue(prgCtx,"SAPDMSESSION"+osuffix,"PARAM_"+parameterName,result)
			return result
		end
		return undefined 
	end

	/*
	Author: Alexey Goncharov
	Type: Function
	Name: getParameter
	Description: Returns parameter value from setting tables or from ini file for unit or general
				
	Parameters:
		prgCtx (Object) - session context object  PrgSession 	
		parameterName -parameter name
	
		
	Returns: (String) parameter value 
	*/
	public function String getParamForCurrentUnit(Object prgCtx,String parameterName,String userName = undefined)
		
		String result 
		Assoc currentUnit
		currentUnit = .getCurrentUnit(prgCtx,userName)
		if (IsDefined(currentUnit))
			result = .getParam (prgCtx, parameterName, currentUnit.id)
			if (!IsDefined(result))
				result = .getParam(prgCtx, parameterName)
			end
		end
		return result
	end
	
	/*
	Author: Alexey Goncharov
	Type: Function
	Name: getUnitInfo
	Description: Returns users current unit
				Uses sql_current_unit setting in ini-file. sql_current_unit is a SQL query
	Parameters:
		prgCtx (Object) - session context object  PrgSession 
	 
	Returns: (Assoc) unit info 
					id (Integer) system id
					department (String) unit department id
					name(String) unit name
	
	*/
	
	public function Assoc getUnitInfo(Object prgCtx, Integer unitId)
		
		String suffix = ""
		
		suffix = suffix+(unitId<0?"_U_NONE":"_U_"+Str.ValueToString(unitId))
		
		Dynamic cachedValue = .getCachedValue(prgCtx,"SAPDMSESSION","UNIT_INFO"+suffix)
		if (IsDefined(cachedValue))
			return cachedValue
		end 
		
		String unitSQL 
		RecArray recs
		Record rec
		Assoc result
		
		//Define current user
		
		.logMessage("sapdmutils" ,"getUnitInfo. unitId = "+Str.ValueToString(unitId), 5) //debug message
		//Read criteria from ini
		unitSQL = "select u.system_id unit_id,department_id,unit_name  from  sapdm_units u where  u.system_id = "+Str.ValueToString(unitId)
		if (IsDefined(unitSQL))
			 
			//Search...
			recs = .doSQLQuery(prgCtx,unitSQL)
			for rec in recs
				if (IsDefined(rec.unit_id))
					result = Assoc.CreateAssoc()
					unitId = rec.unit_id
					result.id = unitId
					Integer depId = rec.department_id
					result.department = depId
					result.name = rec.unit_name
				.logMessage("sapdmutils" ,"getUnitInfo. unitId = "+Str.ValueToString(unitId), 5) //debug message
					 .setCachedValue(prgCtx,"SAPDMSESSION","UNIT_INFO"+suffix,result)
					return result
				end
			end	
		end
		.logMessage("sapdmutils" ,"getUnitInfo. Found nothing", 1) //error message
		return undefined
		
	end

	/*
	Author: Alexey Goncharov
	Type: Function
	Name: getXRefs
	Description: Returns xreferences for documentId which have type  referenceCode 
				
	Parameters:
		prgCtx (Object) - session context object  PrgSession 
		documentId - document id
		referenceCode - reference type code
		
	Returns: (RecArray) xrefs
	*/
	public function RecArray getXRefs(Object prgCtx,Integer documentId, String referenceCode)
		
		Dynamic		recs
		//String sqlXRefs = "SELECT a.* FROM DTree a, RM_DocXRef b WHERE a.DataID=b.XDataID and b.XDataID = %1 and UPPER(b.DocXRefTyp) = UPPER(%2)"
		//Read criteria from ini
		String xrefSQL = $Kernel.SystemPreferences.GetPref('sapdmutils', 'sql_xref_search',undefined) 
		if (IsDefined(xrefSQL))
			//Prepare criteria
			xrefSQL =Str.Format(xrefSQL,Str.ValueToString(documentId),referenceCode)
			//Search...
			
			recs = .doSQLQuery(prgCtx,xrefSQL)
			return recs
		end
		return undefined
	end
	
	// Checks if specified DAPINODE has category and returns its ID
	// Returns undefined if DAPINODE does not have category specified
	public function Boolean hasCategory(Object prgCtx, DAPINODE node, Integer categoryID)
		Object dapiSes = prgCtx.DSession().fSession
		DAPINODE updatedNode = Dapi.GetNodeByID(dapiSes, node.pId)
		if (IsNotError(updatedNode) && IsDefined(updatedNode))
			Assoc reslt = .getNodeAttrData(prgCtx, updatedNode)
			
			List catItem
			if (!IsUndefined(reslt) && !IsUndefined(reslt.AttrOrder) && Length(reslt.AttrOrder) > 0)
				for catItem in reslt.AttrOrder
					if (Length(catItem) > 0)
						if (catItem[1] == categoryID)
							return true
						end
					end
				end
			end
		end
		return false
	end
	
	public function boolean isExistNodeOfSubType(Object prgCtx, Integer containerId,List subTypes)
		DAPINODE container = DAPI.GetNodeByID( prgCtx.DSession().fSession, containerId )
		if (IsError(container))
			return false
		end
		
		if (container.pSubType==31066)
			containerId = -containerId
			container = DAPI.GetNodeByID( prgCtx.DSession().fSession, containerId )
			if (IsError(container))
				containerId = -containerId
				container = DAPI.GetNodeByID( prgCtx.DSession().fSession, containerId )
				if (IsError(container))	
					return false
				end	
			end
		end
		String subTypesString = Str.ValueToString(subTypes)
		subTypesString = Str.ReplaceAll(subTypesString,"{","(")
		subTypesString = Str.ReplaceAll(subTypesString,"}",")")
		
		String sqlTemlate = "select distinct 1 ok from dtree d where d.subtype in %subtypes% and parentid=%parentid%"
		String sqlStr = sqlTemlate
		sqlStr = Str.ReplaceAll(sqlStr,"%subtypes%",subTypesString)
		sqlStr = Str.ReplaceAll(sqlStr,"%parentid%",Str.ValueToString(containerId))
		
		CAPICONNECT		LLConnect = prgCtx.fDBConnect.fConnection
		Dynamic sqlRes  = CAPI.Exec(LLConnect,sqlStr)
		if (!IsError(sqlRes) && Length(sqlRes)>0)
			return true
		end
		
		return false
		
	end
	
	public function boolean isUserInGroup(Object prgCtx,String groupNameOrCode, Integer userId = 0)
		
		String suffix = ""
		suffix = "_"+groupNameOrCode
		suffix = suffix+(userId<=0?"_U_NONE":"_U_"+Str.ValueToString(userId))
		
		Dynamic cachedValue = .getCachedValue(prgCtx,"SAPDMSESSION","ISUSERINGROUP"+suffix)
		if (IsDefined(cachedValue))
			return cachedValue
		end
		
		Object		uapiCtx = prgCtx.USession()
		if (!IsDefined(uapiCtx))
			return false
		end
		
		if (userId==0)
			userId =  uapiCtx.fUserID
		end
		
		List groups = .getGroupsByCode(prgCtx,groupNameOrCode, userId)
		Dynamic userInfo = UAPI.GetUserByID( uapiCtx.fSession, uapiCtx.fUserID )
		String group
		RecArray recs
		Dynamic rec
		recs = UAPI.RightsListByID( uapiCtx.fSession, userId )
		if !IsError( recs ) && IsDefined(groups)
			for rec in recs
				if rec.Type in { UAPI.GROUP, UAPI.EXTERNALGROUP }
					for group in groups
						if Str.CmpI(rec.name, group)==0
							.setCachedValue(prgCtx,"SAPDMSESSION","ISUSERINGROUP"+suffix,true,600)
							return true
						end	
					end
				end
			end
		end	
		
		if !IsError( userInfo )
			if (( userInfo[ 1 ].UserPrivileges & UAPI.PRIV_PERM_BYPASS ) ==  UAPI.PRIV_PERM_BYPASS)
				.setCachedValue(prgCtx,"SAPDMSESSION","ISUSERINGROUP"+suffix,true,600)
				return true
			end
		end
		.setCachedValue(prgCtx,"SAPDMSESSION","ISUSERINGROUP"+suffix,false,600)
		return false
	end
	
	/*
	Author: Alexey Goncharov
	Type: Function
	Name: listContains
	Description: Function checks if list of strings contains certain value
	Parameters:
		listToCheck (List) - list To Check
	 	value(String) - value to check
		 
		 
	Returns: (boolean) - true if list contains value
	*/
	public function boolean listContains(List listToCheck,String value)
		String item
		if(!IsDefined(value))
				return FALSE
		end
		for item in listToCheck
			if(!IsDefined(item))
				continue
			end
			
			if (Str.CmpI(item,value)==0)
				return TRUE
			end
		end
		return FALSE
	end
	
	public function logCustomMessage(String moduleName, String message)
		Frame single;
		Integer maxLogSize = 100000000 //100 Mb
		String fileFullPath
		Boolean criticalFreeSpace = FALSE
		
		//Wait for 30 seconds
		single = $sapdmutils.BlockingMutex.TryLockTimeout("sapdmutils::logCustomMessage", 30)
		if (single)
			//Check disk space
			if (File.FreeSpace() < maxLogSize)
				//Free space is critical
				criticalFreeSpace = TRUE
			end
			
			fileFullPath = Str.Format("%1logs\%2.log", File.StartupDir(), moduleName)
			
			File f = File.Open(fileFullPath, File.AppendMode)
			if (!IsError(f))
				String messageText = Date.DateToString(Date.Now(), "[%Y/%m/%d %H:%M:%S]") + " - " + message
				Boolean result = File.Write(f, messageText)
				
				//If failed to log
				if (!result)
					$sapdmutils.utils.logMessage("sapdmutils" ,"Error writing to log file " + fileFullPath + " Error message failed to write: " + messageText, 1)
				end
				
				//No free space on disk!
				if (criticalFreeSpace)
					result = File.Write(f, Date.DateToString(Date.Now(), "[%Y/%m/%d %H:%M:%S]") + " - " + "WARNING! Disk drive free space is depleating!" )
				end
				
				File.Close(f)
			else
				$sapdmutils.utils.logMessage("sapdmutils" ,"Error opening log file: " + fileFullPath, 1)
			end
					
			//Check if file size exeeded all limits
			Assoc stat = File.Stat(fileFullPath)
			if (stat.st_size > maxLogSize)
				String newFileName = Str.Format("%1logs\%2_%3.log", File.StartupDir(), moduleName, Date.DateToString(Date.Now(), "%Y_%m_%d"))
				Boolean result = File.Rename(fileFullPath, newFileName)
				if (!result)
					$sapdmutils.utils.logMessage("sapdmutils", "Error renaming log file " + fileFullPath + "to " + newFileName, 1)
				end
			end
		end
	end

	/*
	Author: Alexey Goncharov
	Type: Function
	Name: logMessage
	Description: Function save message to the thread log 
	Parameters:
		moduleName (String) - module name
	 	message(String) - message to save
		messageLevel(Integer) = 0 - very bad error
								1 - error
								2 - warning
								3 - info
								4 - debug
								5 - debug
		 
	Returns: nothing
	*/
	public function logMessage(String moduleName, String message, Integer messageLevel = 1)
		Date nowDate = Date.Now()
		String  debugLevelString = $Kernel.SystemPreferences.GetPref('sapdmutils', 'loglevel','0') 
		if (!IsDefined(debugLevelString))
			debugLevelString = "0"
		end
		Integer debugLevel = Str.StringToValue(debugLevelString)
		
		if (!IsDefined(debugLevel))
			debugLevel = 0
		end	
		
		if (debuglevel>=messageLevel)
			String messageText = Date.DateToString(nowDate,"[%Y%m%d %H:%M:%S]") +" - Level " + Str.ValueToString(messageLevel) +" - "  +moduleName +": "+ message
			if (messageLevel == 1)
				echoError(messageText )
			elseif (messageLevel == 2)
				echoWarn(messageText )
			elseif (messageLevel == 3)
				echoInfo( messageText)
			elseif (messageLevel == 4)
				echoInfo( messageText)
			elseif (messageLevel >= 5)
				echoInfo( messageText)
			end
		end
	end
	
	/*
	Author: Alexey Goncharov
	Type: Function
	Name: performSocketAction
	Description: Function performs http query 
	Parameters:
		host (String) - host name
	 	url(String)
		port(Integer)
		user(String) - user for basic authentication
		password(String) - password
		protocol(String) - http or https
	Returns: (String ) - query response...
	*/
	public function String performSocketAction(String host,String url,integer port,String user = undefined, String password = undefined, String protocol="http")
	echo("performSocketAction start")
		
		Socket	sock = Socket.Create()
		sock.pStreaming = true
		
		//sock.pBlocking = false
		List lines 
		String result
		if (Socket.Connect( sock, host, port ))
				Socket.Write( sock, "GET "+url+" HTTP/1.1" )
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "Host: "+host )
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "User-Agent: Mozilla/5.0 (Windows NT 6.1; WOW64; rv:12.0) Gecko/20100101 Firefox/12.0" )
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "Connection: close" )
				if (IsDefined(user) && IsDefined(password))
					String userpassword = user+":"+password
					userpassword = Str.ToBase64(userpassword)
					Socket.Write( sock, Web.CRLF )
					Socket.Write( sock, "Authorization: Basic "+ userpassword)
					
				end
				Socket.Write( sock, Web.CRLF )
	 			Socket.Write( sock, Web.CRLF ) 
				Socket.Flush( sock )
				
				Integer limit = 100
				
				while TRUE && limit>0
					lines = Socket.StreamUntil(sock)
					if IsError(lines )
						if (lines == Socket.E_EndOfFile )
							result += lines[ 2 ]
							break
						end
						break
					end
					if IsError(lines[ 1 ] )
						if (lines[ 1 ] == Socket.E_EndOfFile )
							result += lines[ 2 ]
							break
						end
						break
					end
					result += lines[ 2 ]
					limit = limit - 1
				end
		end
		Socket.Close( sock )
		echo("performSocketAction end")
		return result
	end

	/*
	Author: Alexey Goncharov
	Type: Function
	Name: processTemplateWithReplacers
	Description: Function replaces replacers in the string
	%[YYYY]% - 4 digits current year 
	%[YYYY-1]% - 4 digits  last year
	%[YYYY-2]% - 4 digits current year - 2
	%[YYYY-3]% - 4 digits current year - 3
	%[YYYY-4]% - 4 digits current year - 4
	%[YYYY-5]% - 4 digits current year - 5
	%[YY]% - 2 digits current year 
	%[YY-1]% - 2 digits current year - 1
	%[YY-2]% - 2 digits current year - 2
	%[YY-3]% - 2 digits current year - 3
	%[YY-4]% - 2 digits current year - 4
	%[YY-5]% - 2 digits current year - 5
	%[MM]% - 2 digits month
	%[UnitID]% - unit id
	%[UnitName]% - unit name
	%[UnitDepartment]%  department id
	%[UserName]% - current  user name
	%[UserId]% - current user name
	
	Parameters:
		prgCtx (Object) - session context object  PrgSession 
		
		source	 (string) - source string
			
	Returns: processed string
	*/
	
	public function String processTemplateWithReplacers(Object prgCtx, String source, Integer unitId = -1)
		String result = source
		 
		Object		uapiCtx = prgCtx.USession()
		RecArray userRecords = UAPI.GetByID(uapiCtx.fSession, uapiCtx.fUserID )
		String userName  = (!IsError(userRecords))&& (Length(userRecords)>0)?userRecords[1].Name:""
		String userId =IsFeature(uapiCtx,"fUserID") && IsDefined(uapiCtx.fUserID)?Str.ValueToString(uapiCtx.fUserID ):""
		
		Date nowDate = Date.Now()
		Assoc unitInfo
		if (unitId<0)
			unitInfo = .getCurrentUnit(prgCtx)
			if (IsDefined(unitInfo))
				unitId = unitInfo.id
			end
		else
			unitInfo = .getUnitInfo(prgCtx,unitId)
		end	
		Integer currentYear = Date.Year(nowDate)
		Integer twoDigitYear =   Str.StringToValue((Str.ValueToString(currentYear))[3:4])
		 
		List substitutions1 = { \
			{ "[YYYY]", Str.ValueToString(currentYear) }, \
			{ "[YYYY-1]", Str.ValueToString(currentYear-1) }, \
			{ "[YYYY-2]", Str.ValueToString(currentYear-2) }, \
			{ "[YYYY-3]", Str.ValueToString(currentYear-3) }, \
			{ "[YYYY-4]", Str.ValueToString(currentYear-4) }, \
			{ "[YYYY-5]", Str.ValueToString(currentYear-5) }, \
			{ "[YY]",Str.ValueToString(twoDigitYear)}, \
			{ "[YY-1]",Str.ValueToString(twoDigitYear-1)}, \
			{ "[YY-2]",Str.ValueToString(twoDigitYear-2)}, \
			{ "[YY-3]",Str.ValueToString(twoDigitYear-3)}, \
			{ "[YY-4]",Str.ValueToString(twoDigitYear-4)}, \
			{ "[YY-5]",Str.ValueToString(twoDigitYear-5)}, \
			{ "[MM]", Date.DateToString(nowDate,"%m") }, \
			{ "[UserId]",userId }, \
			{ "[UserName]", userName} \
		}
		List substitutions2
		if (IsDefined(unitInfo))
			
			substitutions2 = { \
				{ "[UnitID]", Str.ValueToString(unitInfo.id) }, \
				{ "[UnitDepartment]",  Str.ValueToString(unitInfo.department) }, \
				{ "[UnitName]", unitInfo.name } \
			}
		else
			substitutions2 = {
				{ "[UnitID]", Str.ValueToString(unitId)}, \
				{ "[UnitDepartment]", "" }, \
				{ "[UnitName]", "" } \
			}
		end
		result = .substituteReplacers(result, substitutions1)
		result = .substituteReplacers(result, substitutions2)
		return result
	end

	/*
	Author: Alexey Goncharov
	Description: Function searches certain category object in category volume by  category name
	*/
	
	public function DAPINODE searchCategory(Object prgCtx, String categoryName)
		Dynamic cachedValue = .getCachedValue(prgCtx,"SAPDMSESSION","CATEGORYNODE_"+categoryName)
		if (IsDefined(cachedValue))
			return cachedValue
		end
		 .logMessage("sapdmutils" ,"searchCategory. Looking for category" + categoryName, 5) //debug message
		Integer CategoriesVolDataID =  Str.StringToValue($Kernel.SystemPreferences.GetPref('sapdmutils', 'CategoriesVolDataID','2004')) 
		DAPINODE categoriesVol = DAPI.GetNodeByID( prgCtx.DSession().fSession, CategoriesVolDataID )
		
		if IsError( categoriesVol )
			.logMessage("sapdmutils" ,"searchCategory. Category volume" + categoryName+" not found", 1) //debug message
			return undefined
		end
		
		Assoc		checkVal = .searchChildObjectByName(prgCtx, categoriesVol, categoryName, true, { 131 } ) 
		DAPINODE 	category = checkVal.ok ?checkVal.Node :undefined
		
		if (IsDefined(category))
			.logMessage("sapdmutils" ,"searchCategory. Category" + categoryName+ " found", 5) //debug message
		else
			.logMessage("sapdmutils" ,"searchCategory. Category" + categoryName+ " not found", 1) //debug message
		end
		.setCachedValue(prgCtx,"SAPDMSESSION","CATEGORYNODE_"+categoryName,category)
		
		return category
	end

	public function Assoc SearchChildObjectByName( Object prgCtx, DAPINODE rootNode, String name, Boolean isGoIn = FALSE, List subTypeList = undefined )
		Assoc		retVal = $SAPDMUTILS.Utils.GetRetVal()
		String		sqlStr = "SELECT DataId FROM DTree WHERE ParentId=:A1 AND Name=:A2"
		String		subTypeStr = ""
		Dynamic		i
		if isDefined(subTypeList)
			for i=1 to length(subTypeList)
				subTypeStr += Str.Format( "%1", subTypeList[i] )
				subTypeStr += i != length(subTypeList) ?"," :""
			end
			if length(subTypeStr) > 0
				sqlStr = Str.Format("%1 AND subtype in (%2)", sqlStr, subTypeStr)
			end
		end
		Dynamic		dbResults = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, rootNode.pId, name)
		if isError(dbResults) || !isDefined(dbResults)
			retVal.errMsg = Str.Format("Can not execute sql query [%1] with parameters [%2]; [%3].", sqlStr, rootNode.pId, name)
			return retVal
		elseif length(dbResults) == 0 && isGoIn
			sqlStr = "SELECT DataId FROM DTree WHERE ParentId=:A1"
			Dynamic children = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, rootNode.pId)
			if isError(children) || !isDefined(children)
				retVal.errMsg = Str.Format("Can not execute sql query [%1] with parameter [%2].", sqlStr, rootNode.pId)
				return retVal
			end
			Dynamic	item
			Assoc	checkVal
			for item in children
				rootNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, item.DataId )
				if !isError(rootNode) && isDefined(rootNode)
					checkVal = SearchChildObjectByName(prgCtx, rootNode, name, isGoIn, subTypeList)
				end
				if checkVal.ok
					return checkVal
				end
			end
		end
		
		Integer		childNodeId = dbResults[1].DataId
		if isDefined(childNodeId) && childNodeId > 0	
			DAPINODE 	childNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, childNodeId )
			if isError(childNode) || !isDefined(childNode)
				retVal.errMsg = Str.Format("Can not get node by nodeId [%1].", childNodeId)
				return retVal
			else
				retVal.ok = TRUE
				retVal.Node = childNode
				return retVal
			end
		else
			retVal.errMsg = Str.Format("Can not find node by name [%1] inside object [%2].", name, rootNode.pId)
			return retVal
		end
		
		return retVal
	end

	public function List searchForSettingInPool(List settingsPool, String settingsPoolName,String defaultPoolName)
		List settings
		List defaultSettings = List.Allocate(0)
		List pair
		 
		for pair in settingsPool
			if (Str.CmpI(pair[1],settingsPoolName)==0)
				settings = pair[2]
				return settings
			end
			if (Str.CmpI(pair[1],defaultPoolName)==0)
				defaultSettings = pair[2]
			end
		end
		return defaultSettings
	end
	
	public function boolean setAttrValue(Object prgCtx,Assoc attrData,String attrFullName,Dynamic value, String typ = "string", Boolean add = false)
		if Length( attrData.AttrOrder ) > 0
			Assoc attrNameDetails = .getAttributeNameDetails(prgCtx,attrFullName)
			if (IsDefined(attrNameDetails))
			String catName = attrNameDetails.categoryName
			String attrName = attrNameDetails.attributeName
			Assoc rootSet = AttrData
			List categoryItem
			for categoryItem in rootSet.AttrOrder
				
				if Str.Cmp(rootSet.attrDefinition.( categoryItem ).DisplayName , catName) == 0
					Assoc		setDefTree = rootSet.AttrDefinition.( categoryItem )
					Assoc		valueTree = rootSet.AttrData.( categoryItem )
					
					if Length( setDefTree.Children ) != 0
						Assoc childAttr
						for childAttr in setDefTree.Children
							String sss = childAttr.DisplayName
							if Str.Cmp(sss,attrName)==0
								if (Length(valueTree.Values)>0)
									Dynamic childValAssoc = valueTree.Values[ 1 ].(childAttr.ID)
									if (add)
										if (typ == "string")
											String oldValue
											boolean oldItemFound = false
											for oldValue in childValAssoc.values
												if (Str.CmpI(oldValue,value) ==0)
													oldItemFound = true
												end	
											end
											if (!oldItemFound)
												childValAssoc.values = List.SetAdd(childValAssoc.values,value)
											end
										else
											childValAssoc.values = List.SetAdd(childValAssoc.values,value)
										end
									else
										childValAssoc.values = List.Allocate(1)
										childValAssoc.values[1] = value
									end
									 
									return true
								end
								break
							end
						end
					end
					break
				end
			end
			end
		end
		return false 
	end
	
	//Sets value for one attribute
	public function boolean setAttributeValue(Object prgCtx, String categoryName, Assoc attrData, String attrFullName,Dynamic value, String typ = "string", Boolean add = false)
	if Length( attrData.AttrOrder ) > 0
		Assoc attrNameDetails = Assoc.CreateAssoc()
		attrNameDetails.categoryName = categoryName
		attrNameDetails.attributeName = attrFullName
		if (IsDefined(attrNameDetails))
			String catName = attrNameDetails.categoryName
			String attrName = attrNameDetails.attributeName
			Assoc rootSet = AttrData
			List categoryItem
			for categoryItem in rootSet.AttrOrder
				
				if Str.Cmp(rootSet.attrDefinition.( categoryItem ).DisplayName , catName) == 0
					Assoc		setDefTree = rootSet.AttrDefinition.( categoryItem )
					Assoc		valueTree = rootSet.AttrData.( categoryItem )
					
					if Length( setDefTree.Children ) != 0
						Assoc childAttr
						for childAttr in setDefTree.Children
							String sss = childAttr.DisplayName
							if Str.Cmp(sss,attrName)==0
								if (Length(valueTree.Values)>0)
									Dynamic childValAssoc = valueTree.Values[ 1 ].(childAttr.ID)
									if (add)
										if (typ == "string")
											String oldValue
											boolean oldItemFound = false
											for oldValue in childValAssoc.values
												if (Str.CmpI(oldValue,value) ==0)
													oldItemFound = true
												end	
											end
											if (!oldItemFound)
												childValAssoc.values = List.SetAdd(childValAssoc.values,value)
											end
										else
											childValAssoc.values = List.SetAdd(childValAssoc.values,value)
										end
									else
										childValAssoc.values = List.Allocate(1)
										childValAssoc.values[1] = value
									end
									 
									return true
								end
								break
							end
						end
					end
					break
				end
			end
			end
		end
		return false
	end
	
	public function boolean setCachedValue(Object prgCtx,String namespace,String cacheKey,Dynamic value,Integer		timeout	= 300)
		String ns = namespace + "_" + Str.ValueToString(prgCtx.fUSession.fUserId)
		$LLIAPI.MemcachedUtil.SetValue( prgCtx, ns, cacheKey, value, timeout)
		return true
	end
	
	//Sets value for multiple attributes
	public function boolean setMultipleAttributeValue(Object prgCtx, String categoryName, Assoc attrData, RecArray keyValueList, String typ = "string", Boolean add = false)
		boolean result = TRUE
		if Length( attrData.AttrOrder ) > 0
			
			String catName = categoryName
			Record item
			for item in keyValueList
				//result = FALSE
				String attrName = item.Name
					
				Assoc rootSet = AttrData
				List categoryItem
				for categoryItem in rootSet.AttrOrder
				
					if Str.Cmp(rootSet.attrDefinition.( categoryItem ).DisplayName , catName) == 0
						Assoc setDefTree = rootSet.AttrDefinition.( categoryItem )
						Assoc valueTree = rootSet.AttrData.( categoryItem )
						if Length( setDefTree.Children ) != 0
							Assoc childAttr
							for childAttr in setDefTree.Children
								String sss = childAttr.DisplayName
								if Str.Cmp(sss,attrName)==0
									if (Length(valueTree.Values)>0)
										Dynamic childValAssoc = valueTree.Values[ 1 ].(childAttr.ID)
										if (add)
											if (typ == "string")
												String oldValue
												boolean oldItemFound = false
												for oldValue in childValAssoc.values
													if (Str.CmpI(oldValue,item.Value) ==0)
														oldItemFound = true
													end	
												end
												if (!oldItemFound)
													childValAssoc.values = List.SetAdd(childValAssoc.values,item.Value)
												end
											else
												childValAssoc.values = List.SetAdd(childValAssoc.values,item.Value)
											end
										else
											childValAssoc.values = List.Allocate(1)
											childValAssoc.values[1] = item.Value
										end
									end
									break
								end
							end
						end
						break
					end
				end
			end
		end
		return result
	end

	public function boolean setNodeAttrData(Object prgCtx, DAPINODE node, Assoc attrData)
		Assoc		result
		Object		llnode
		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		if (IsDefined(llnode))
			if (IsFeature(attrData,"AttrAssoc") && IsDefined(attrData.AttrAssoc))
				result = llnode.NodeCategoriesUpdate( node, attrData.AttrAssoc )
				if Isdefined( result.OK ) && (result.OK)
					.logMessage("sapdmutils" ,"setNodeAttrData. Categories data saved for node ID="+Str.ValueToString(node.pId)+", Name="+node.pName, 4) //debug message
					return result.OK
				else
					.logMessage("sapdmutils" ,"setNodeAttrData. Attributes saving error:"+result.ErrMsg+". Saving attempt was for node ID="+Str.ValueToString(node.pId)+", Name="+node.pName, 1) //error message
				end
			end
		end
		return false
	end
	
	/*
	Author: Alexey Goncharov
	Type: Function
	Name: splitString
	Description: Function splits string to two parts 
					
	Parameters:
		source (String) - source string
		separator (String) -  separator
		
	Returns: (Assoc) - Assoc contains fields
						first - first part
						second - second part
	*/
	public function Assoc splitString(String source,String separator)
		//Take first and second from source
		Assoc result
		result = Assoc.CreateAssoc()
		result.first = ""
		result.second = ""
		if (!IsDefined(source))
			return result
		end
		Integer listSignIndex = Str.Locate(source,"{'")
		if (IsDefined(listSignIndex) && listSignIndex==1)
			List elements  =Str.StringToValue(source)
			if (Length(elements)==2)
				result.first = elements[1]
				result.second = elements[2]
				return result
			end	
		end
		if (!IsDefined(separator))
			separator = "$$$"
		end
		String first = source
		String second = ""
		Integer len = Length(source)
		Integer separatorIndex = Str.Locate(source,separator)
		if (isDefined(separatorIndex))
			
			if (separatorIndex<2 || ((separatorIndex+Length(separator)>len)))
				return undefined
			end
			separatorIndex = separatorIndex -1
			first = source[1:separatorIndex]
			separatorIndex = separatorIndex +Length(separator)+1
			second = source[separatorIndex:len]
			if (!IsDefined(first) || !IsDefined(second))
				return undefined
			end
		end
		 
		result.first = first
		result.second = second
		return result
	end

	/*
	Author: Alexey Goncharov
	Type: Function
	Name: splitStringToArray
	Description: Function splits string to arraty by separator
	Parameters:
		source (String) - string to  be processed
		Separator (String) - separator string
			
	Returns: (List ) - of separated strings.
	*/
	
	public function List splitStringToArray(String source,String Separator)
		
		String first 
		String second = source
		Integer len = Length(second)
		Integer separatorIndex = Str.Locate(second,separator)
		List result = List.Allocate(0)
		Integer ii = 0
		Integer limit = 1000
		if (!IsDefined(separatorIndex))
			result = List.SetAdd( result, Str.trim(source) )
			return result
		end
		while (IsDefined(separatorIndex) && (ii<limit))
			ii = ii + 1
			if (separatorIndex<2)
				first = ""
				separatorIndex = separatorIndex +Length(separator)
			else
				separatorIndex = separatorIndex -1
				first = second[1:separatorIndex]
				separatorIndex = separatorIndex +Length(separator)+1
			end	
			result = List.SetAdd( result, Str.trim(first) )
			if (separatorIndex>len)
				break
			end
			second = second[separatorIndex:len]
			len = Length(second)
			separatorIndex = Str.Locate(second,separator)
			
		end
		if (IsDefined(second) && (second != ""))
			result = List.SetAdd( result, Str.trim(second) )
		end
		
		return result
	end

	/*
	Author: Alexey Goncharov
	Type: Function
	Name: substituteReplacers
	Description: Function replaces replacers in string
	Parameters:
		source (String) - string to  be processed
		values (List) - list of pairs(Lists of 2 items). Each item contains name as a firts element and value as second
			
	Returns: (String ) - string with replaced  %replacer1%, %replacer2% ...
	*/
	public function String substituteReplacers(String source, List values)
		String result = source
		List item
		for item in values
			result = Str.ReplaceAll(result,"%"+item[1]+"%",item[2])
		end
		return result
	end
end