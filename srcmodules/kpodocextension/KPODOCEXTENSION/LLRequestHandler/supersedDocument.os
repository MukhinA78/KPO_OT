package KPODOCEXTENSION::LLRequestHandler

public object supersedDocument inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
	override boolean fEnabled = True
	
	override function Dynamic Execute( \
			dynamic		ctxIn, \
			dynamic		ctxOut, \
			record		request )
			
		Object prgCtx = .PrgSession() 
		Boolean ok = true
		Integer nodeID
		String currentDocName, supersedingDocName 
		
		Dynamic status
		string strr = ""
		CAPICONNECT cconn = prgCtx.fDbConnect.fConnection
		
		if Assoc.IsKey( Assoc.FromRecord( request ), "objID") && IsDefined( request.OBJ_ID ) 
			nodeID = Str.StringToInteger( request.objID )
			if IsError( nodeID ) || IsUndefined( nodeID )
				ok = False
				strr = "error: " + "You should correctly define parameter 'OBJ_ID'"
			end	
		else
			ok = False
			strr = "error: " + "You should define parameter 'objID'"
		end			
						
		if ok && Assoc.IsKey( Assoc.FromRecord( request ), "currentDocName") && IsDefined( request.currentDocName )
			currentDocName = request.currentDocName
		else
			ok = False
			strr = "error: " +  "You should define parameter 'currentDocName'"
		end
		
		if ok && Assoc.IsKey( Assoc.FromRecord( request ), "supersedingDocName") && IsDefined( request.currentDocName )
			supersedingDocName = request.supersedingDocName
		else
			ok = False
			strr = "error: " +  "You should define parameter 'supersedingDocName'"
		end
					
		if ok && !Assoc.IsKey( Assoc.FromRecord( request ), "NextURL") || !IsDefined( request.NextURL )
			ok = False
			strr = "error: " + "You should define parameter 'NextURL'"
		end

		Dynamic node, attrData, attrDataChildren, key
		Assoc attrDefinition
		Object llNode
		Boolean updateCategories
		Dynamic nodeCatData
		Dynamic result
		Dynamic revisionNode
		
		
		//--------------------------------------------------------------------------------------------------------------------------------
		// START UPDATE Superseding
		//--------------------------------------------------------------------------------------------------------------------------------
		String sqlStr = "select D.* from LLAttrData L inner join DTreeCore D on D.DataID = L.ID where ValStr = :A1 and D.SubType = 136 and D.OwnerID = -2000"
		status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, supersedingDocName)
		if IsError(status) || Length(status) == 0
			ok = False
			strr = Str.Format("error: Could not find document (%1) for Supersiding", supersedingDocName)
		end
		
		if ok
			node = DAPI.GetNodeByID( prgCtx.DapiSess(), status[1].DataID )
			if IsError( node )
				ok = False
				strr = "error: " +  Error.ErrorToString( node )
			else
				llNode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubtype) 
				nodeCatData = llnode.NodeCategoriesGet( node )
				attrData = nodeCatData.AttrData  
			end
		end
		
		//--------------------------------------------------------------------------------------------------------------------------------
		// Start transaction
		//--------------------------------------------------------------------------------------------------------------------------------
		CAPI.StartTransaction( cconn )
		
		//1.Update node attributes
		if ok
			updateCategories = false
			for key in Assoc.Keys( attrData.fDefinitions )
				attrDataChildren = attrData.fDefinitions.( key ).Children
				for attrDefinition in attrDataChildren
					if attrDefinition.DisplayName == 'Superseding'
						attrData.fData.( key ).Values[ 1 ].( attrDefinition.ID ).Values = { currentDocName }
						updateCategories = True
					end
				end
			end
			
			if updateCategories
				result = llnode.NodeCategoriesUpdate(node, attrData)
				if !result.ok
					ok = false
					strr = "error: " + Str.Format( "Error updating categories for document %1(%2)", node.pName, node.pID )
				end
			else
				ok = false
				strr = "error: " + Str.Format( "Error setting Superseding (%1) for document %2(%3)", currentDocName, node.pName, node.pID )
			end
		end	
		
		//2.Update revision attributes
		if ok
			status = KPODOCEXTENSION::Utils::DocUtils.getCompoundRevisions(prgCtx, node.pID)
			if status.ok && Length(status.value) > 0
				revisionNode = DAPI.getNodeByID( prgCtx.DapiSess(), status.value[1].DocID)
				if IsError( revisionNode )
					ok = False
					strr = "error: " +  Error.ErrorToString( revisionNode )
				else
					llNode = $LLIAPI.LLNodeSubsystem.GetItem(revisionNode.pSubtype) 
					nodeCatData = llnode.NodeCategoriesGet( revisionNode )
					attrData = nodeCatData.AttrData  
				
					updateCategories = false
					for key in Assoc.Keys( attrData.fDefinitions )
						attrDataChildren = attrData.fDefinitions.( key ).Children
						for attrDefinition in attrDataChildren
							if attrDefinition.DisplayName == 'Superseding'
								attrData.fData.( key ).Values[ 1 ].( attrDefinition.ID ).Values = { currentDocName }
								updateCategories = True
							end
						end
					end
					
					if updateCategories
						revisionNode.pEXATT1 = Undefined
						result = llnode.NodeCategoriesUpdate(revisionNode, attrData)
						if !result.ok
							ok = false
							strr = "error: " + Str.Format( "Error updating categories for revision %1(%2)", revisionNode.pName, revisionNode.pID )
						end
					else
						ok = false
						strr = "error: " + Str.Format( "Error setting Superseding (%1) for revision %2(%3)", currentDocName, revisionNode.pName, revisionNode.pID )
					end
				end
			end
		end
				
		if !ok
			CAPI.EndTransaction(cconn, CAPI.Rollback)
		else
			CAPI.EndTransaction(cconn, CAPI.Commit)
		end
		//--------------------------------------------------------------------------------------------------------------------------------
		// End transaction
		//--------------------------------------------------------------------------------------------------------------------------------
		//--------------------------------------------------------------------------------------------------------------------------------
		// END UPDATE Superseded By
		//--------------------------------------------------------------------------------------------------------------------------------
		
		
		
		//--------------------------------------------------------------------------------------------------------------------------------
		// START UPDATE Superseded By
		//--------------------------------------------------------------------------------------------------------------------------------
		
		if ok
			node = DAPI.GetNodeByID( prgCtx.DapiSess(), nodeID )
			if IsError( node )
				ok = False
				strr = "error: " +  Error.ErrorToString( node )
			else
				llNode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubtype) 
				nodeCatData = llnode.NodeCategoriesGet( node )
				attrData = nodeCatData.AttrData  
			end
		end
		
		//--------------------------------------------------------------------------------------------------------------------------------
		// Start transaction
		//--------------------------------------------------------------------------------------------------------------------------------
		CAPI.StartTransaction( cconn )
		
		//1.Update node attributes
		if ok
			updateCategories = false
			for key in Assoc.Keys( attrData.fDefinitions )
				attrDataChildren = attrData.fDefinitions.( key ).Children
				for attrDefinition in attrDataChildren
					if attrDefinition.DisplayName == 'ECM Status'
						attrData.fData.( key ).Values[ 1 ].( attrDefinition.ID ).Values = { 6 } //Superseded status Dict Value
						updateCategories = True
					end
					if attrDefinition.DisplayName == 'Superseded By'
						attrData.fData.( key ).Values[ 1 ].( attrDefinition.ID ).Values = { supersedingDocName }
						updateCategories = True
					end
				end
			end
			
			if updateCategories
				result = llnode.NodeCategoriesUpdate(node, attrData)
				if !result.ok
					ok = false
					strr = "error: " + Str.Format( "Error updating categories for document %1(%2)", node.pName, node.pID )
				end
			else
				ok = false
				strr = "error: " + Str.Format( "Error setting Superseded By (%1) or ECM Status for document %2(%3)", supersedingDocName, node.pName, node.pID )
			end
		end	
		
		//2.Update revision attributes
		if ok
			status = KPODOCEXTENSION::Utils::DocUtils.getCompoundRevisions(prgCtx, node.pID)
			if status.ok && Length(status.value) > 0
				revisionNode = DAPI.getNodeByID( prgCtx.DapiSess(), status.value[1].DocID)
				if IsError( revisionNode )
					ok = False
					strr = "error: " +  Error.ErrorToString( revisionNode )
				else
					llNode = $LLIAPI.LLNodeSubsystem.GetItem(revisionNode.pSubtype) 
					nodeCatData = llnode.NodeCategoriesGet( revisionNode )
					attrData = nodeCatData.AttrData  
				
					updateCategories = false
					for key in Assoc.Keys( attrData.fDefinitions )
						attrDataChildren = attrData.fDefinitions.( key ).Children
						for attrDefinition in attrDataChildren
							if attrDefinition.DisplayName == 'ECM Status'
								attrData.fData.( key ).Values[ 1 ].( attrDefinition.ID ).Values = { 6 } //Superseded status Dict Value
								updateCategories = True
							end
							if attrDefinition.DisplayName == 'Superseded By'
								attrData.fData.( key ).Values[ 1 ].( attrDefinition.ID ).Values = { supersedingDocName }
								updateCategories = True
							end
						end
					end
					
					if updateCategories
						revisionNode.pEXATT1 = Undefined
						result = llnode.NodeCategoriesUpdate(revisionNode, attrData)
						if !result.ok
							ok = false
							strr = "error: " + Str.Format( "Error updating categories for revision %1(%2)", revisionNode.pName, revisionNode.pID )
						end
					else
						ok = false
						strr = "error: " + Str.Format( "Error setting Superseded By (%1) or ECM Status for revision %2(%3)", supersedingDocName, revisionNode.pName, revisionNode.pID )
					end
				end
			end
		end
				
		if !ok
			CAPI.EndTransaction(cconn, CAPI.Rollback)
		else
			CAPI.EndTransaction(cconn, CAPI.Commit)
		end
		//--------------------------------------------------------------------------------------------------------------------------------
		// End transaction
		//--------------------------------------------------------------------------------------------------------------------------------
		//--------------------------------------------------------------------------------------------------------------------------------
		// END UPDATE Superseded By
		//--------------------------------------------------------------------------------------------------------------------------------		
		
		
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = ok
		retVal.errMsg = strr
		
		status = $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(retVal))
		
		return Undefined
	end
	
end
