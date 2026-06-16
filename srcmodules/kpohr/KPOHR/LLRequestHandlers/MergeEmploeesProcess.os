package KPOHR::LLRequestHandlers

public object MergeEmploeesProcess inherits KPOHR::#'KPOHR LLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	public 		String	fLogFile = "C:\OPENTEXT\logs\MergeEmployees\"
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		
		Assoc retVal = Assoc{"ok":true, "value":Undefined, "errMsg":Undefined}
		Dynamic res
		
		//logging
		String logFile = .fLogFile + 'UserID_' + Str.String(prgCtx.GetUserID()) + '.txt'
		Assoc logInfo = Assoc{}
		$KPOHR.Utils.LogToFile("****** Start ******", logFile)
		
		// settings
		res = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx )
		
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings 'kpohr'"
			$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end			
					
		Assoc settings = Assoc.Copy(res)
		//Source
		Integer source_bw_id =  Str.StringToInteger(request.source_bw_id)
		Integer target_bw_id =  Str.StringToInteger(request.target_bw_id)
		
		Dynamic llNode
		
		DAPINODE source_bw = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, source_bw_id)
		if IsError( source_bw )
			retVal.ok = false
			retVal.errMsg = [LLAPI_LLNodeErr.CouldNotRetrieveTheParentItem] + " " + Str.String(source_bw_id)
			$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		//logging
		logInfo.source_bw_id = source_bw_id
		logInfo.source_bw_name = source_bw.pName
		$KPOHR.Utils.LogToFile(logInfo,logFile)
		logInfo = Assoc{}
		
		DAPINODE target_bw = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, target_bw_id)
		if IsError( target_bw )
			retVal.ok = false
			retVal.errMsg = [LLAPI_LLNodeErr.CouldNotRetrieveTheParentItem] + " " + Str.String(target_bw_id)
			$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end	
		//logging
		logInfo.target_bw_id = target_bw_id
		logInfo.target_bw_name = target_bw.pName
		$KPOHR.Utils.LogToFile(Str.ValueToString(logInfo),logFile)
		logInfo = Assoc{}
		//
		
		//Get documents
		List documents = $SSCOMMON.Utils.GetListAllSubNodes(prgCtx, source_bw_id)
		List targetExistsDocuments = $SSCOMMON.Utils.GetListAllSubNodes(prgCtx, target_bw_id )
		Dynamic document, tDocument
		
		Integer docCount = 0
		// move documents
		$KPOHR.Utils.LogToFile('Documents:',logFile)
		for document in  documents
			string moveName = document.pNAME
			for tDocument in  targetExistsDocuments
				if( document.pName == tDocument.pName )
					moveName = .changeMoveName( prgCtx, document.pName, targetExistsDocuments )
				end
			end
			//
			$KPOHR.Utils.LogToFile(Str.String(document.pID) + " " + document.pName,logFile)	
			// move node
			llNode = $LLIAPI.LLNodeSubsystem.GetItem(document.pSUBTYPE)
			if isDefined( llNode ) && isNotError( llNode )
				res = llNode.NodeMove(document, target_bw, moveName)
				if ( IsError( res ) )
					retVal.ok = FALSE
					retVal.errMsg = Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], document.pName, target_bw.pName )
					$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
					return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
				end
			else
				retVal.ok = FALSE
				retVal.errMsg = "Can't get llnode object"
				$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
			// remove classifications
			res = $Classification.ClassificationUtils.RemoveClassifications(prgCtx,	document.pID, TRUE)
			if ( !res.ok )
				retVal.ok = FALSE
				retVal.errMsg = res.errMsg
				$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
			
			docCount += 1;
		end
		$KPOHR.Utils.LogToFile('Documents have been moved. Count: ' + Str.String(docCount),logFile)
		
		//Apply Classifications Down
		res = $KPOHR.Utils.GetClassifications(prgCtx, target_bw_id)
		if ( !res.ok )
			retVal.ok = FALSE
			retVal.errMsg = res.errMsg
			$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		List classIdList = RecArray.ColumnToList(res.value, "CID")
		
		Assoc classifyInfo = Assoc{'classification_applied_inheritance':TRUE}
		
		Assoc cacheData = Assoc{'classIdList':classIdList,
								'classifiableSubtypes':$Classification.ClassificationUtils.GetSubTypes( prgCtx ),
								'processedCount':0,
								'skippedCount':0,
								'completed':Undefined,
								'containerNode':target_bw,
								'classifyInfo':classifyInfo}
		
		Object nodeCrawler = $LLIApi.NodeCrawler.New( prgCtx, \
			 							target_bw.pID, \
										5, \
										FALSE, \
										TRUE, \
										UNDEFINED, \
										FALSE )
		if IsDefined( nodeCrawler )
			
			res = $Classification.ClassificationUtils.ApplyClassificationsDown( prgCtx, \
																				nodeCrawler, \
																				cacheData )
			if !res.ok 
				// NodeCrawl failed
				nodeCrawler.Delete()	
				retVal.ok = false
				retVal.errMsg = res.errMsg
				$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
				return	$SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
		else
			retVal.ok = false
			retVal.errMsg = [LLIAPI_ErrMsg.UnableToCreateANodecrawlerObjectToRetrieveNodes]
			$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		nodeCrawler.Delete()
		$KPOHR.Utils.LogToFile('Classifications have been updated.',logFile)
		
		// Update attrs of documents
		res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, target_bw, TRUE )
		if !res.OK
			retVal.ok = false
			retVal.errMsg = [KPOHR_ERRORS.CannotGetNewnodeCategories] + " " + Str.String(res.errMsg)
			$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		Object targetAttrData = res.AttrData
		Assoc targetAttrValues = $SSCOMMON.Utils.GetAttrValues(targetAttrData, settings.categoryID)
		List attrNames = {	"AttrCategoryID",
							"AttrEmployeeNumberID",
							"AttrFirstNameID",
							"AttrPatronymicID",
							"AttrLastNameID",
							"AttrJobID",
							"AttrDepartmentID",
							"AttrDivisionID",
							"AttrContractTypeID",
							"AttrCompanyID",
							"AttrDateOfBirthID",
							"AttrClassificationID"
							}
		for document in  documents
			// Get AttrData
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, document, TRUE )
			if !res.OK
				retVal.ok = false
				retVal.errMsg = [KPOHR_ERRORS.CannotGetNewnodeCategories] + " " + Str.String(res.errMsg)
				$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
			Object docAttrData = res.AttrData
			
			//set values
			String attrName
			for attrName in attrNames
				if IsFeature(settings, attrName)
					Integer attrID = settings.(attrName)
					$SSCOMMON.Utils.SetAttrValue(docAttrData, settings.categoryID, attrID, targetAttrValues.(attrID)[1])//now not work for multiline attrs
				else
					$KPOHR.Utils.LogToFile(Str.Format('Cant find key <%1> in kpohr employees settings', attrName), logFile)
				end
			end							
			//update category
			Object newllNode = $LLIAPI.LLNodeSubSystem.getItem( document.pSubType )
			res = newllnode.NodeCategoriesUpdate( document, docAttrData)
					
			if !res.OK
				retVal.ok = false
				retVal.errMsg = [KPOHR_ERRORS.UpdateCategory] + " NodeID=" + Str.String(document.pID) + Str.String(res.errMsg)
				$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end 
		end
		//Delete source bw
		llNode = $LLIAPI.LLNodeSubsystem.GetItem( source_bw.pSubType )
		logInfo.source_bw_id = source_bw.pID
		logInfo.source_bw_name = source_bw.pName
		if isDefined( llNode ) && isNotError( llNode )
			res = llNode.NodeDelete( source_bw )
			if ( !res.ok )
				retVal.ok = FALSE
				retVal.errMsg = res.errMsg
				$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
		else
			retVal.ok = False
			retVal.errMsg = Str.Format([KPOHR_ERR.CantGetLLNodeByID], source_bw.pID )
			$KPOHR.Utils.LogToFile(retVal.errMsg, logFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		$KPOHR.Utils.LogToFile('Employee ' + Str.ValueToString(logInfo) + " has been deleted",logFile)
		logInfo = Assoc{}
		
		retVal.ok = true
		retVal.value = "Success! Documents have been moved"
		retVal.errMsg = ""
		$KPOHR.Utils.LogToFile(Str.ValueToString(retVal), logFile)
		$KPOHR.Utils.LogToFile("****** Finish ******", logFile)
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
	end
	
	function string changeMoveName( Object prgCtx, 
									string name, 
									list targetExistsDocuments )
		string resname = name
		Dynamic node
		for node in targetExistsDocuments
			if( node.pName == name )
				return .changeMoveName( prgCtx,name + "_(" + str.string( node.pID ) + ")" ,targetExistsDocuments )
			end
		end
		return resname
	end
	
end
