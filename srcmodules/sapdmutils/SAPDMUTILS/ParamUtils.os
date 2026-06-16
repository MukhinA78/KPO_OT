package SAPDMUTILS

public object ParamUtils inherits SAPDMUTILS::SapdmutilsRoot

	public		Dynamic	fSettingsObj


	/*
	Author: Alexey Goncharov; Edited by Oleg Khripko
	Purpose: ????????? ????????? ???? ???????????? (RM-?????????????) ?? ???? ?? ???????? ???????
	*/
	
	public function List GetClfcNodeByComplexPath(Object prgCtx, String clfcTreeName, List nodePathList)
		//**Class References Declaration
		Object		LOG = $SAPDMUTILS.LogUtils
		//**???????????? ????????
		List		result = List.Allocate(0)
		List 		classNodeList
		List 		nodePath
		
		if length(nodePathList) < 1
			return undefined
		end
		
		for nodePath in nodePathList
			classNodeList = .GetClfcNodeByPath(prgCtx, clfcTreeName, nodePath)
			if IsDefined(classNodeList)
				 result = List.SetUnion( result, classNodeList )
			end
		end
		LOG.logMessage("sapdmutils", Str.Format("GetClfcNodeByComplexPath. [%1] items found in [%2]: [%3].", length(result), clfcTreeName, result), 4) //debug message
	
		return result
	end

	/*
	Author: Alexey Goncharov; Edited by Oleg Khripko
	Purpose: ????????? ????????? ???? ???????????? ??? ?? ???? ?? ?????????
	*/
	
	public function List GetClfcNodeByPath( Object prgCtx, String clfcTreeName, List nodePath )
		//**Class References Declaration
		Object		LOG = $SAPDMUTILS.LogUtils
		Object		UTILS = $SAPDMUTILS.Utils
		
		//**1. ???????? ???????? ???? ???????? ???????????? ?????????????
		Assoc 		clfcVolumeInfo = .getClassificationVolumeID(prgCtx)
		if !clfcVolumeInfo.ok
			LOG.logMessage("sapdmutils", Str.Format("GetClfcNodeByPath. Classification volume not found. Error: %1.", clfcVolumeInfo.errMsg), 1) //error message
			return undefined
		end
		Integer 	clfcVolumeID = clfcVolumeInfo.classVolume
		DAPINODE 	clfcVol = DAPI.GetNodeByID( prgCtx.DSession().fSession, clfcVolumeID )
		if isError(clfcVol) || !IsDefined(clfcVol)
			LOG.logMessage("sapdmutils", Str.Format("GetClfcNodeByPath. Cannot get classification volume node by id=[%1]", clfcVolumeID), 1) //error message
			return undefined
		end
		
		//**2. ???????? ???????? ???? ???????????? ??? (?? ????????? ???????? ????????? ????, ??????????? ?? ????)
		Assoc		checkVal = UTILS.searchChildObjectByName(prgCtx, clfcVol, clfcTreeName, false, {196, 551} )
		DAPINODE 	clfcTree = checkVal.ok ?checkVal.Node :undefined
		if !IsDefined(clfcTree)
			LOG.logMessage("sapdmutils", Str.Format("GetClfcNodeByPath. Classification [%1] not found: [%2].", clfcTreeName, checkVal.errMsg), 1) //error message
			return undefined
		end
		
		//**3. ???????? ?????? ?? ????? ?? ?????? nodePath, ? ??????? ????????? ???????.
		Integer 	i
		DAPINODE 	classNode
		DAPINODE 	classNodeChild
		List 		classNodeList = List.Allocate(1)
					classNodeList[1] = clfcTree
		List 		nextClassNodeList = List.Allocate(0)
		for i=1 to length(nodePath)
			//****?????? ?????????? nodeSet ? ???????? ?? ??????? ??? ????????? ???????? ???? "%[YYYY]%|%[YYYY-1]%"
			List 	nodeSet = UTILS.splitStringToArray(nodePath[i], "|")
			String 	oneNodeName
			for classNode in classNodeList
				for oneNodeName in nodeSet
					LOG.logMessage("sapdmutils" ,"GetClfcNodeByPath. Looking for "+oneNodeName+" in " + classNode.pName, 4) //debug message
					checkVal = UTILS.searchChildObjectByName(prgCtx, classNode, oneNodeName)
					classNodeChild = checkVal.ok ?checkVal.Node :undefined
					if IsDefined(classNodeChild)
						LOG.logMessage("sapdmutils", "GetClfcNodeByPath."+oneNodeName+" found in " + classNode.pName, 4) //debug message
						nextClassNodeList = List.SetAdd(nextClassNodeList, classNodeChild)
					else
						LOG.logMessage("sapdmutils", Str.Format("GetClfcNodeByPath. Item not found. Error: [%1].", checkVal.errMsg), 4) //debug message
					end
				end
			end
			if length(nextClassNodeList) < 1
				return undefined
			end
			//****?????????? ????, ???? ?? ???????? ?????????? ???????? ? ?????? nodePath
			if i == length(nodePath)
				return nextClassNodeList
			end
			
			classNodeList = nextClassNodeList
			nextClassNodeList = List.Allocate(0)
		end
		LOG.logMessage("sapdmutils" ,"GetClfcNodeByPath. Nothing found in classification tree " + clfcTreeName, 4) //debug message
		
		return undefined
	end

	/*
	Author: Oleg Khripko
	Purpose: ????????? ?????????? ???????? ?? ??????? ????????????
	*/
	
	public function Dynamic GetItemInHashTable( List items, String key )
		List item
		for item in items
			if Str.CmpI(item[1],key)==0
				return item[2]
			end
		end
		
		return undefined
	end

	/*
	Purpose: Returns parameter value from setting tables or from ini file
	*/
	
	public function String GetParam(Object prgCtx, String parameterName, Integer unit=-1, Integer docSubtype=-1, Boolean noCache=false)
		//**Class References Declaration
		Object		LOG = $SAPDMUTILS.LogUtils
		Object 		UTILS = $SAPDMUTILS.Utils
		 
		String 		parameterSQL
		String 		parameterSQLTemplate
		Record 		rec
		RecArray 	recs
		RecArray 	units
		Record 		unitrec
		String 		result
		
		LOG.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+" unit = "+Str.ValueToString(unit)+" docSubtype = "+Str.ValueToString(docSubtype), 5) //debug message
		//testCache
		String osuffix = ""
		 
		osuffix = "_"+(unit<0?"U_NONE":"U_"+Str.ValueToString(unit))
		osuffix = osuffix+"_"+(docSubtype<0?"DT_NONE":"DT_"+Str.ValueToString(docSubtype))
		 
		Dynamic cachedValue = UTILS.getCachedValue(prgCtx,"SAPDMSESSION"+osuffix,"PARAM_"+parameterName)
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
				parameterSQL = Str.Format(parameterSQLTemplate,parameterName, Str.ValueToString( unit), Str.ValueToString( docSubtype))
				//Search...
	
				recs = UTILS.doSQLQuery(prgCtx,parameterSQL)
				if (!IsDefined(recs) || Length(recs)<=0)
					//looking for parent unit
					if (unit<0)
						LOG.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+" not found. Trying to get it from ini", 5) //debug message
						//tried to find general parameter indeed, but it has'not been found
						doSearch = false
						result = UTILS.processTemplateWithReplacers(prgCtx,$Kernel.SystemPreferences.GetPref('sapdmparams', parameterName, undefined),unit )
						UTILS.setCachedValue(prgCtx,"SAPDMSESSION"+osuffix,"PARAM_"+parameterName,result)
						return result
					else
						//looking for parent unit
						LOG.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+" not found. Trying to get it from settings for parent unit", 5) //debug message
						parentUnitSQL = Str.Format(parentUnitSQLTemplate, Str.ValueToString( unit))
						units = UTILS.doSQLQuery(prgCtx,parentUnitSQL)
						if (!IsDefined(units) || Length(units)<=0 )
							LOG.logMessage("sapdmutils" ,"getParam. Parent for unit = "+Str.ValueToString(unit)+" not found. Trying to check global parameter", 5) //debug message
							parameterSQLTemplate = $Kernel.SystemPreferences.GetPref('sapdmutils', 'sql_general_parameter',undefined)
							unit = -1
							//try to fing general parameter at the next turn
							 
						else
							unitrec = units[1]
							if (IsFeature(unitrec,"parent_unit_id") && (IsDefined(unitrec.parent_unit_id)))
								unit = unitrec.parent_unit_id
							else
								LOG.logMessage("sapdmutils" ,"getParam. Parent for unit = "+Str.ValueToString(unit)+" not found. Trying to check global parameter", 5) //debug message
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
						LOG.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+"  found! Value = "+rec.value, 5) //debug message
						result = UTILS.processTemplateWithReplacers(prgCtx,rec.value,unit)
						LOG.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+"  found! Value after repplacers processing  = "+result, 5) //debug message
						UTILS.setCachedValue(prgCtx,"SAPDMSESSION"+osuffix,"PARAM_"+parameterName,result)
						return result
					else
						//something wrong in sql
						LOG.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+" not found.Something wrong in sql. Trying to get it from ini", 5) //debug message
						result = UTILS.processTemplateWithReplacers(prgCtx,$Kernel.SystemPreferences.GetPref('sapdmparams', parameterName, undefined),unit )
						UTILS.setCachedValue(prgCtx,"SAPDMSESSION"+osuffix,"PARAM_"+parameterName,result)
						return result
					end
				end
			end		
		else	
			LOG.logMessage("sapdmutils" ,"getParam.parameterName = "+parameterName+" not found.Something wrong in parameterSQLTemplate. Trying to get it from ini", 5) //debug message
			result = UTILS.processTemplateWithReplacers(prgCtx,$Kernel.SystemPreferences.GetPref('sapdmparams', parameterName, undefined),unit )
			UTILS.setCachedValue(prgCtx,"SAPDMSESSION"+osuffix,"PARAM_"+parameterName,result)
			return result
		end
		return undefined 
	end

	/*
	Purpose: Returns parameter value from setting tables or from ini file for unit or general
	*/
	
	public function String getParamForCurrentUnit(Object prgCtx,String parameterName,String userName = undefined)
		//**Class References Declaration
		Object		UTILS = $SAPDMUTILS.Utils
		String 		result 
		Assoc 		currentUnit = UTILS.getCurrentUnit(prgCtx,userName)
		
		if (IsDefined(currentUnit))
			result = .getParam (prgCtx, parameterName, currentUnit.id)
			if (!IsDefined(result))
				result = .getParam(prgCtx, parameterName)
			end
		end
		
		return result
	end

	/*
	Author: Oleg Khripko
	Purpose: ????????? ???????? ???????????? ????????? ??????????????? ?? ??, ??? ????????????? ????
	*/
	
	public function String GetParamWithoutCache( Object prgCtx, String paramname, Integer UnitId=-1 )
		//**???????????? ????????
		String		paramvalue = ""
	
		String  dbFunction = Str.Format( 'sapdm_osutils.get_param_value(%1, %2)', Str.Quote(paramname), UnitId )
		String  dbRequest = Str.Format( 'select (%1) as paramvalue from dual', dbFunction )
	
		Dynamic	dbResults = CAPI.Exec( prgCtx.fDBConnect.fConnection, dbRequest )
		if ( !IsError( dbResults ) )
			List StringList = RecArray.ColumnToList(dbResults, 'paramvalue')
			paramvalue = StringList[1]
		end
	
		return paramvalue
	end

	/*
	Author: Oleg Khripko
	Purpose: ???????? ???????? ??????????? ????????? ? ????????? ??? ? ?????? .fSettingsObj
			 ?????? .fSettingsObj ????????? ??? ??????????? ?????? CS.
	*/
	
	public function String GetSetting( String paramName )
		String		paramvalue =''
		Assoc		settingsObj = .fSettingsObj
		
		if !isDefined(settingsObj)
			settingsObj = Assoc.CreateAssoc()
		end
		
		if isDefined( settingsObj.(paramName) )
			return settingsObj.(paramName)
		else
			Object prgCtx = $RecMan.RIMSUtils._GetPrgCtx()
			
			if !isDefined(prgCtx)
				return paramvalue
			end
		
			paramvalue = .GetParam(prgCtx, paramName, -1, -1, TRUE )
			if isDefined(paramvalue) && length(paramvalue) >0
				settingsObj.(paramname) =paramvalue
				.fSettingsObj =settingsObj
			end
		end
		
		return paramvalue
	end

	/*
	Author: Oleg Khripko
	Purpose: ?????????, ?????? ?? ????????? ???????? ? ?????? ???????? ?? ????????? ?????????
	*/
	
	public function Boolean IsValueInParamList( Object prgCtx, String paramName, Dynamic value )
		//**Class References Declaration 
		Object		PARAM = $SAPDMUTILS.ParamUtils
		//**???????????? ????????
		Boolean		result = false
		//**??????????? ??????????? ???????? ? ??????
		String		checkVal = Type(value) == StringType ?value :Str.ValueToString(value)
		//**????????? ???????? ?????????, ? ??????????? ??? ? ?????? ????????? ????????
		String	paramListStr = PARAM.GetParam( prgCtx, paramName )
		List	paramList = isDefined(paramListStr) ?Str.Elements(paramListStr, ";") :List.Allocate(0)
		//**????????? ????????
		if checkVal in paramList
			result = true
		end
		
		return result
	end

	/*
	Author: Alexey Goncharov
	Purpose: ????????? ?????????????? ????????? ???????? ???????????? ?????????????
	*/
	
	public function Assoc getClassificationVolumeID( Object prgCtx )
		Dynamic 	cachedValue = $SAPDMUTILS.Utils.getCachedValue(prgCtx,"SAPDMSESSION","CLASSVOLID")
		if IsDefined(cachedValue)
			return cachedValue
		end
		Assoc		rtnval
	
		Dynamic		dbResult = CAPI.Exec( prgCtx.fDbConnect.fConnection, 'select DataID from DTree where SubType=:A1', $TypeVolClassification )
		if IsNotError( dbResult ) && isDefined( dbResult ) && Length( dbResult ) == 1
			rtnval.OK = TRUE
			rtnVal.classVolume = dbResult[1].DataID
		else
			rtnval.OK = FALSE
			if Length( dbResult ) == 0
				rtnval.errMsg = [WEBSBROKER_ERRMSG.NoClassificationsVolumeFound]
			else
				rtnval.errMsg = [WEBSBROKER_ERRMSG.ErrorGettingTheClassificationsVolume]
			end
		end
		$SAPDMUTILS.Utils.setCachedValue(prgCtx,"SAPDMSESSION","CLASSVOLID",rtnval)
		
		return rtnval
	end

end
