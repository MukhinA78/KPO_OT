package PAWDPATCHES::PatchedObjects::RECMAN

public object XReference inherits RECMAN::RecManWebNodeAction::XReference
	
	override function Assoc _SubclassExecute( Object webNode, Record request )
	
		Assoc		result
		String		sqlSelect
		String		refCodeSelect
		String		holdSelect
		String		refCode
		RecArray	dbResults
		RecArray	refCodeResults
		RecArray	holdResults
		RecArray	results
		DAPINODE	xRefNode
		Record 		tempNodeRec
		Record		item
		Integer 	i
		Boolean 	bCreated
		Assoc		functionAccess
		DAPINODE 	parentNode
		Dynamic 	dbTemp
		Dynamic 	strTemp
		Boolean 	IsRecordManager
		Boolean 	IsRecordManagerWithoutCheck
			
		Assoc		response = ._NewResponse()
		Object		prgCtx = request.prgCtx
		Object		dbConnect = prgCtx.fDbConnect
		CAPICONNECT	LLConnect = dbConnect.fConnection
		CAPILOGIN	login = prgCtx.fDbConnect.fLogin
		DAPINODE	node = request.node
		Boolean		ok = TRUE
		Boolean		bCheck = TRUE
		Integer		origID = Undefined
		Integer		settingsMask3 = $RecMan.RMSettings.GetCachedSettingsMask( prgCtx, "3" )
		String		versionCode = CAPI.IniGet( login, 'RecMan', 'versionCode' )
		Integer		RMGroupSettings = CAPI.IniGet( login, 'RecMan', 'RMGroupSettings', 0 )
		List		listSpecialFunc = $RecMan.RMSettings.GetSpecialFunctionsList( prgCtx )
		Integer		maxNumToDisplay = CAPI.IniGet( login, 'RecMan', 'maxXRefToDisplay', 100 )
		Record		nodeRec = $WebNode.WebNodeUtils.NodeToWebNode( node )
		List        subTypes = $Classification.ClassificationUtils.GetSubTypes( prgCtx )
			
		// Protection against direct URL call
		result = RECMAN::RimsUtils.IsValidLicense( prgCtx, "RecMan" )
			
		if ( result.ok != TRUE )
				
			ok = FALSE
			response.error.message = result.errMsg
			
		end
			
		if ( ok )
				
			ok = ( node.pSubType in subTypes ) >  0
				
			if ( !ok )
					
				response.error.message = [RECMAN_ERRORS.InvalidActionSpecified]	
					
			end
				
		end
			
		if ( ok )
			
			// Call the info script for this object to the location, nodeRec, GUI components with header icons and strings
			webNode._InfoSuperclass( prgCtx, request, response )
			webNode._InfoGuiComponents( prgCtx, request, response )
				
			// Location popup.
			result = webNode._Location( prgCtx, request, response )
				
			ok = ._IsNotError( dbConnect, result, response )
				
			if ( ok )
				
				webNode._BrowseDates( prgCtx, request, response )
					
				ok = ( IsUndefined( response.error.message ) )
				
			end
				
			// this is main node
			response.data.nodeRec = nodeRec
				
			response.data.useRecordVersion = FALSE
				
			if ( settingsMask3 & $RM_USE_RECORD_VERSION )
				
				response.data.useRecordVersion = TRUE
					
				sqlSelect = dbConnect.SelectExists( 1, "OrigID", " FROM RM_DocXRef WHERE DataID = :A1 AND OrigID IS NOT NULL " )
				dbResults = CAPI.Exec( LLConnect, sqlSelect, node.pID )
					
				if ( !IsError( dbResults ) && Length( dbResults ) > 0 )
					
					response.data.useRecordVersion = FALSE
					origID = dbResults[ 1 ].OrigID
					
				end
				
			end
				
			refCodeSelect = "SELECT RelatedCode as Code FROM DocXRefTyp WHERE DocXRefTyp = :A1"
			
			holdSelect = "SELECT HoldID FROM DocXRefTyp WHERE DocXRefTyp = :A1 and RelatedCode = :A2"
				
			/* Before override
			sqlSelect = "RM_DocXRef.DocXRefTyp, RM_DocXRef.DocXRefComment, RM_DocXRef.OrigID, RM_DocXRef.VerNum, DTree.DataID, DTree.ParentID, RM_DocXRef.DataID As XDataID "
			sqlSelect += "FROM DTree, RM_DocXRef WHERE DTree.DataID = RM_DocXRef.XDataID AND RM_DocXRef.DataID = :A1"
			sqlSelect = dbConnect.SelectTop( maxNumToDisplay, sqlSelect )
			*/
			
			// Override start
			sqlSelect = "RM_DocXRef.DocXRefTyp, RM_DocXRef.DocXRefComment, RM_DocXRef.OrigID, RM_DocXRef.VerNum, DTree.DataID, DTree.ParentID, RM_DocXRef.DataID As XDataID "
			//Override begin
			sqlSelect += ", daudit.PerformerID, daudit.AuditDate "
			//override end
			sqlSelect += "FROM DTree, RM_DocXRef " 
			//Override begin
			sqlSelect += "left join DAuditNew daudit on daudit.DataID = RM_DocXRef.DataID "
			sqlSelect += "and daudit.AuditStr=N'AssignCrossReferenceCode' "
			sqlSelect += "and CONVERT( bigint, daudit.Value2 ) = (select t.DataID from DTree t where t.DataID = RM_DocXRef.XDataID ) "
			sqlSelect += "and daudit.EventID = ( select max(EventID) from DAuditNew a "
			sqlSelect += "                       where a.DataID = RM_DocXRef.DataID "
			sqlSelect += "                       and a.AuditStr=N'AssignCrossReferenceCode' "
			sqlSelect += "                       and CONVERT(bigint,a.Value2) = (select t.DataID from DTree t where t.DataID = RM_DocXRef.XDataID ) "
			sqlSelect += "                     ) "
			//override end
			sqlSelect += "WHERE DTree.DataID=RM_DocXRef.XDataID AND RM_DocXRef.DataID=:A1"
			sqlSelect = dbConnect.SelectTop( maxNumToDisplay, sqlSelect )
			// Override end
				
			dbResults = CAPI.Exec( LLConnect, sqlSelect, node.pID )
				
			if ( IsNotError( dbResults ) )
				
				if ( settingsMask3 & $RM_USE_RECORD_VERSION )
					
					// if this is special version Xref we need to add all versions by OrigID
						
					if ( IsDefined( origID ) && origID != 0 )
						
						// that means that this is a record which is already in "Record version" Xref so we can not add
						// more version from that record, we need to go to new record and from there find original or any other versions
						// so we disable the new menu
							
						sqlSelect = "SELECT RM_DocXRef.DocXRefTyp,RM_DocXRef.DocXRefComment,RM_DocXRef.OrigID, RM_DocXRef.VerNum,"
						sqlSelect += "RM_DocXRef.DataID,DTree.ParentID, RM_DocXRef.XDataID "
						sqlSelect += "FROM DTree,RM_DocXRef "
						sqlSelect += "WHERE DTree.DataID = RM_DocXRef.DataID AND RM_DocXRef.OrigID =:A1 "
							
						dbTemp = CAPI.Exec( LLConnect, sqlSelect, origID ) 
							
						if ( !IsError( dbTemp ) && Length( dbTemp ) > 0 )
							
							for  tempNodeRec in dbTemp
								
								if ( tempNodeRec.DataID != node.pID )
									
									RecArray.AddRecord( dbResults, RecArray.GetRecord( tempNodeRec ) )
									
								end
								
							end
							
						end
						
					end
					
				end
					
				for i = Length( dbResults ) downto 1  
					
					refCode = ""
						
					if ( !IsDefined( dbResults[i].OrigID ) )
						
						refCodeResults = CAPI.Exec( LLConnect, refCodeSelect, dbResults[i].DocXRefTyp )
							
						if ( !IsError( refCodeResults ) && Length( refCodeResults ) > 0 )
							
							refCode = refCodeResults[1].Code
							
						end
						
					end
						
					xRefNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, dbResults[i].DataID )
						
					if ( !IsError( xRefNode ) )
						
						tempNodeRec = $WebNode.WebNodeUtils.NodeToWebNode( xRefNode )
						item = tempNodeRec
						// before override
						//item = $LLIAPI.RecArrayPkg.AddFieldsToRecord ( item, { 'Location', 'DocXRefTyp', 'DocXRefComment', 'VerNum', 'XDataID', 'RefCode', 'HoldID'} )
						item = $LLIAPI.RecArrayPkg.AddFieldsToRecord ( item, { 'Location', 'DocXRefTyp', 'DocXRefComment', 'VerNum' ,'XDataID', 'RefCode', 'HoldID', 'PerformerID', 'AuditDate'})
						
						item.refCode = refCode
							
						holdResults = CAPI.Exec( LLConnect, holdSelect, dbResults[i].DocXRefTyp, refCode )
							
						item.HoldID = Undefined
							
						if ( !IsError( holdResults ) && Length( holdResults ) > 0 )
							item.HoldID = holdResults[1].HoldID
						end
							
						if ( !bCreated )
							
							results = RecArray.Create( RecArray.FieldNames(item))
							bCreated = TRUE
							
						end
							
						parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, dbResults[i].ParentID )
							
						if ( IsNotError( parentNode ) )
							
							item.Location = parentNode.pName
							
						else
							
							item.Location = ""
							
						end
							
						if ( dbResults[i].DocXRefTyp == versionCode && IsDefined( dbResults[i].VerNum ) )
							
							item.VerNum = dbResults[i].VerNum
							
						end	
							
						item.DocXRefTyp = dbResults[i].DocXRefTyp
						item.DocXRefComment = dbResults[i].DocXRefComment
						item.XDataID = dbResults[i].XDataID
						
						//override begin
						item.PerformerID = dbResults[i].PerformerID 
						item.AuditDate = dbResults[i].AuditDate
						//override end
						
						RecArray.AddRecord( results, RecArray.GetRecord( item ) )
						
					end
					
				end
					
				if ( Length( results ) > 0 )
					
					strTemp = -RecArray.IsColumn( results, 'VerNum' )
					RecArray.Sort( results, { 'DocXRefTyp', strTemp, 'Location', 'Name' } )
					
				end
			
				response.data.xreference = results
				
			end
				
			// user can add Xreference when he has Modify Permissions AND function "Assign X Reference" 809
			// to remove user need "Remove X Reference" 810
			// or SeeContents Permissions, function 809 and that function is listed as special one
				
			if ( RMGroupSettings == 2 )
				
				// records managers by RM CLassification
					
				dbResults = CAPI.Exec( LLConnect, "SELECT ClassID FROM rimsNodeClassification WHERE nodeID = :A1", node.pID )
					
				if ( !IsError( dbResults ) && Length( dbResults ) > 0 )
					
					IsRecordManager = $RecMan.RIMSUtils.IsGroupOkByOwner( prgCtx, node, dbResults[1].ClassID )
					IsRecordManagerWithoutCheck = $RecMan.RIMSUtils.IsGroupOkByOwner( prgCtx, node, dbResults[1].ClassID, TRUE )
					
				end
				
			else
				
				IsRecordManager	= $RecMan.RIMSUtils.IsGroupOkByOwner( prgCtx, node, Undefined )
				IsRecordManagerWithoutCheck	= $RecMan.RIMSUtils.IsGroupOkByOwner( prgCtx, node, Undefined, TRUE )
				
			end
				
			if ( $RecMan.RIMSUtils.RMHasByPassPerm( prgCtx ) || IsRecordManager )
					
				bCheck = FALSE
				
			end
				
			functionAccess = $RecMan.RIMSUtils.GetFunctionAccess( prgCtx, '809,810,816', bCheck, IsRecordManagerWithoutCheck )
				
			// if user does not have View - XReference - we stop here
			if ( functionAccess.( 816 ) != TRUE )
				
				ok = FALSE
				response.error.message = [RECMAN_ERRORS.DoNotHaveAccessToThatFunction]
				
			end
		end
			
		if ( ok )
			
			if ( $LLIAPI.NodeUtil.CheckPermissions( node, { $PModify } ) )
				
				response.data.ModifyOK = functionAccess.( 809 )
				response.data.RemoveOK = functionAccess.( 810 ) 
				
			elseif ( $LLIAPI.NodeUtil.CheckPermissions( node, { $PSeeContents } ) )
				
				if ( IsRecordManager )
					
					response.data.ModifyOK = functionAccess.( 809 )
					response.data.RemoveOK = functionAccess.( 810 )
					
				else
					
					response.data.ModifyOK = ( functionAccess.( 809 ) && ( '809' in listSpecialFunc) != 0 )
					response.data.RemoveOK = ( functionAccess.( 810 ) && ( '810' in listSpecialFunc) != 0 )
					
				end
				
			else
				
				response.data.ModifyOK = FALSE
				response.data.RemoveOK = FALSE
				
			end
			
		end
			
		if ( ok )
			
			// special redirecting if called from Share Point
			response.data.Source = ''
				
			if ( IsFeature( request, 'Source' ) && request.Source == 'SP' )
				
				response.data.Source = 'SP'
				response.data.SPnextURL = request.nexturl
				
			end
			
		end
			
		return response
		
	end
end
