package KPOHR::LLRequestHandlers

public object AssociatePersonsProcess inherits KPOHR::#'KPOHR LLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	public 		String	fLogFile = "C:\OPENTEXT\logs\AssociatePersons\"
	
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
		res = $KPOHR.Utils.GetPersonnelRegisterSettings( prgCtx )
			
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings 'kpohr'"
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end			
					
		Assoc settings = Assoc.Copy(res)
		//Source
		Integer person_source =  Str.StringToInteger(request.person_source)
		Integer binder_id_source = Str.StringToInteger(request.binder_id_source)
		// Target
		Integer person_target =  Str.StringToInteger(request.person_target)
		Integer binder_id_target = Str.StringToInteger(request.binder_id_target)
		DAPINODE binder_source
		Dynamic llNode
		
		if !IsDefined( binder_id_target ) || !IsDefined( binder_id_source )
			//Mark showInAttr = 0 and showInSearch = 0 in KPO_HR_Persons_Main table
			res = $KPOHR.Utils.HidePersonInSearch(prgCtx, person_source)
			if ( !res.ok )
				retVal.ok = FALSE
				retVal.errMsg = res.errMsg
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
			
			if IsDefined( binder_id_source ) 
				binder_source = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, binder_id_source)
				if( IsNotError( binder_source ) )
					.changePerson( binder_source, settings, person_target )
				end 
			end
			
			// Rename, change permissions for content
			if( IsDefined( binder_source ) )
				string childSql = str.format("select * from DTreeAncestors where AncestorID = %1 and ( AncestorID <> DataID and -AncestorID <> DataID )", binder_source.pID )
				res = $SSCommon.Utils.execSQL( prgCtx, this, childSql )
				Dynamic rec
				if( res.ok && Length( res.data ) > 0 )
					for rec in res.data
						Dynamic chNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, rec.DataID )
						if !IsError( chNode )
							.changePerson( chNode, settings, person_target )
						end
					end
				end
			end
			$KPOHR.Utils.LogToFile('For Attr_RecordID = ' + Str.String(person_source) + ' marked showInAttr = 0 and showInSearch = 0 in KPO_HR_Persons_Main table',logFile)			
			retVal.ok = true
			retVal.value = "Success! Documents have been moved"
			retVal.errMsg = ""			
			$KPOHR.Utils.LogToFile("****** Finish ******",logFile)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end		
		
		binder_source = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, binder_id_source)
		if IsError( binder_source )
			retVal.ok = false
			retVal.errMsg = [LLAPI_LLNodeErr.CouldNotRetrieveTheParentItem] + " " + Str.String(binder_id_source)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		//logging
		logInfo.person_source = person_source
		logInfo.binder_id_source = binder_id_source
		logInfo.binder_name = binder_source.pName
		$KPOHR.Utils.LogToFile(Str.ValueToString(logInfo),logFile)
		logInfo = Assoc{}
		
		DAPINODE binder_target = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, binder_id_target)
		if IsError( binder_target )
			retVal.ok = false
			retVal.errMsg = [LLAPI_LLNodeErr.CouldNotRetrieveTheParentItem] + " " + Str.String(binder_id_target)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end	
		//logging
		logInfo.person_target = person_target
		logInfo.binder_id_target = binder_id_target
		logInfo.binder_name = binder_target.pName
		$KPOHR.Utils.LogToFile(Str.ValueToString(logInfo),logFile)
		logInfo = Assoc{}
		//
		
		//Get documents
		List documents = $SSCOMMON.Utils.GetListAllSubNodes(prgCtx, binder_id_source)
		List targetExistsDocuments = $SSCOMMON.Utils.GetListAllSubNodes(prgCtx, binder_id_target )
		Dynamic document, tDocument
		
		Integer docCount = 0
		//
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
				res = llNode.NodeMove(document, binder_target, moveName)
				if ( IsError( res ) )
					retVal.ok = FALSE
					retVal.errMsg = Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], document.pName, binder_target.pName )
					return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
				end
			else
				retVal.ok = FALSE
				retVal.errMsg = "Can't get llnode object"
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
			// remove classifications
			res = $Classification.ClassificationUtils.RemoveClassifications(prgCtx,	document.pID, TRUE)
			if ( !res.ok )
				retVal.ok = FALSE
				retVal.errMsg = res.errMsg
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
			
			docCount += 1;
		end
		$KPOHR.Utils.LogToFile('Documents have been moved. Count: ' + Str.String(docCount),logFile)
		
		//Apply Classifications Down
		res = $KPOHR.Utils.GetClassifications(prgCtx, binder_id_target)
		if ( !res.ok )
			retVal.ok = FALSE
			retVal.errMsg = res.errMsg
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		List classIdList = RecArray.ColumnToList(res.value, "CID")
		
		Assoc classifyInfo = Assoc{'classification_applied_inheritance':TRUE}
		
		Assoc cacheData = Assoc{'classIdList':classIdList,
								'classifiableSubtypes':$Classification.ClassificationUtils.GetSubTypes( prgCtx ),
								'processedCount':0,
								'skippedCount':0,
								'completed':Undefined,
								'containerNode':binder_target,
								'classifyInfo':classifyInfo}	
		
		Object nodeCrawler = $LLIApi.NodeCrawler.New( prgCtx, \
			 							binder_target.pID, \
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
					
				echo( Str.Format( '%1.Execute: Error applying classifications to nodes', \
									  ( .OSParent ).OSName ) )
				retVal.ok = false
				retVal.errMsg = res.errMsg	
				return	$SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
		else
			retVal.ok = false
			retVal.errMsg = [LLIAPI_ErrMsg.UnableToCreateANodecrawlerObjectToRetrieveNodes]
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		nodeCrawler.Delete()
		$KPOHR.Utils.LogToFile('Classifications have been updated.',logFile)
		
		//Update personID
		for document in  documents
			// Get AttrData
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, document, TRUE )
			if !res.OK
				retVal.ok = false
				retVal.errMsg = [KPOHR_ERRORS.CannotGetNewnodeCategories] + " " + Str.String(res.errMsg)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
			Object AttrData = res.AttrData
			
			//set value
			$SSCOMMON.Utils.SetAttrValue(AttrData, settings.categoryID, settings.AttrPersonID, person_target)//now not work for multiline attrs
			
			//update category
			Object newllNode = $LLIAPI.LLNodeSubSystem.getItem( document.pSubType )
			res = newllnode.NodeCategoriesUpdate( document, AttrData)
					
			if !res.OK
				retVal.ok = false
				retVal.errMsg = [KPOHR_ERRORS.UpdateCategory] + " NodeID=" + Str.String(document.pID) + Str.String(res.errMsg)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
		end
		//Delete souce binder
		llNode = $LLIAPI.LLNodeSubsystem.GetItem( binder_source.pSubType )
		logInfo.binder_source_id = binder_source.pID
		logInfo.binder_source_id = binder_source.pName
		if isDefined( llNode ) && isNotError( llNode )
			res = llNode.NodeDelete( binder_source )
			if ( !res.ok )
				retVal.ok = FALSE
				retVal.errMsg = res.errMsg
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
		else
			retVal.ok = False
			retVal.errMsg = Str.Format([KPOHR_ERR.CantGetLLNodeByID], binder_source.pID )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		$KPOHR.Utils.LogToFile('Binder ' + Str.ValueToString(logInfo) + " has been deleted",logFile)
		logInfo = Assoc{}
		
		//Mark showInAttr = 0 and showInSearch = 0 in KPO_HR_Persons_Main table
		res = $KPOHR.Utils.HidePersonInSearch(prgCtx, person_source)
		if ( !res.ok )
			retVal.ok = FALSE
			retVal.errMsg = res.errMsg
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		$KPOHR.Utils.LogToFile('For Attr_RecordID = ' + Str.String(person_source) + ' marked showInAttr = 0 and showInSearch = 0 in KPO_HR_Persons_Main table',logFile)
		
		retVal.ok = true
		retVal.value = "Success! Documents have been moved"
		retVal.errMsg = ""
		
		$KPOHR.Utils.LogToFile("****** Finish ******",logFile)
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
	end
	
	function Assoc changePerson( DAPINODE node, Assoc settings, Integer person_target )
		Object llNode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSUBTYPE)
		Assoc nodeData = llnode.NodeCategoriesGet( node )
		List  catkeys = Assoc.Keys( nodeData.AttrData.fData )
		Dynamic cat
		for cat in catkeys
			if( cat[1] == settings.CategoryID)
				break
			end
			cat = undefined
		end
		if( cat )
			Dynamic v
			for v in nodeData.AttrData.fData.( cat ).Values[1]
				if( v.ID == settings.AttrPersonID )
					nodeData.AttrData.fData.( cat ).Values[1].( v.ID ).Values = {person_target}
					llnode.NodeCategoriesUpdate ( node, nodeData.AttrData )
					break
				end
			end
		end	
		return Assoc{"ok":true}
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
