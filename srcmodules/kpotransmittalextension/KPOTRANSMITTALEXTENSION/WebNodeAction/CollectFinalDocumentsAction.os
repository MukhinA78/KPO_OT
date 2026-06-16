package KPOTRANSMITTALEXTENSION::WebNodeAction

public object CollectFinalDocumentsAction inherits KPOTRANSMITTALEXTENSION::WebNodeAction::WebNodeAction

	override	Boolean	fEnabled = TRUE
	override 	String fWebScript = "TestHTML.html"
	/*override	List	fPrototype = {\
		{ 'DataID', IntegerType, 'DataID', FALSE }
		}*/
	override function list _Nodetypes()
		
		return {136}
	end
	
	override function assoc _SubclassExecute(object webNode, record request)
		
		Object		prgCtxAdm	 = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic     res, doc, child
		String		query
		Integer		OrigWPNodeID
		Assoc 		localResult
		DAPINODE    WPBooK, singleNode, singleRevision, OrigWPNode
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtxAdm )
		Assoc 		response = ._NewResponse()
		response.errMsg = ''
		response.ok = TRUE
		
		if !isFeature(settings, 'EDPM_KPONumberingID') || !isFeature(settings, 'EDPMSupplierNumberingID') ||
			!isFeature(settings, 'KPOSupplierDocumentNumberID') || !isFeature(settings, 'BookNID') ||
			!isFeature(settings, 'SupplierDocumentNumberID')|| !isFeature(settings, 'BookNKPOID')||
			!isDefined(settings.EDPM_KPONumberingID) || !isDefined(settings.BookNKPOID) || 
			!isDefined(settings.EDPMSupplierNumberingID)|| !isDefined(settings.KPOSupplierDocumentNumberID) || 
			!isDefined(settings.BookNID) || !isDefined(settings.SupplierDocumentNumberID)
			
			response.errMsg = 'ERROR: not all settings are specified'
			echo('CollectDocsInBook 34 row ' + response.errMsg)
			response.ok = FALSE
			return response
		end
		
		query = Str.Format(" select * from DTree d " + \ 
						" INNER JOIN LLAttrData ll ON ll.ID = d.DataID " + \
						" where d.Name = '%1' " + \ 
						" and d.SubType = 136 " + \
						" and d.ExAtt1 is null " + \
						" and ll.AttrID = %2 "
						, request.node.pNAME
						, settings.KPOSupplierDocumentNumberID)
		res = Capi.exec(prgCtxAdm.fDBConnect.fConnection, query)
		
		if Length(res) > 0
			OrigWPNodeID = res[1].DataID
			OrigWPNode = DAPI.getNodeByID(prgCtxAdm.DSession().fSession, OrigWPNodeID)
			WPBooK = DAPI.getNodeByID(prgCtxAdm.DSession().fSession, request.node.pID)
		end
		
		query = Str.Format(" Select * from LLAttrData ll2 " + \
				" INNER JOIN DTree d2 ON d2.DataID = ll2.ID " + \
				" where ll2.DefID = %1 " + \
				" and ll2.AttrID = %2 " + \
				" and d2.ExAtt1 is null " + \
				" and ll2.ValStr = ( " + \
						" select ll.ValStr from DTree d " + \ 
						" INNER JOIN LLAttrData ll ON ll.ID = d.DataID " + \
						" where d.Name = '%3' " + \ 
						" and d.SubType = 136 " + \
						" and d.ExAtt1 is null " + \
						" and ll.AttrID = %4) " + \
				" Union all " + \
				 " Select * from LLAttrData ll2 " + \
				 " INNER JOIN DTree d2 ON d2.DataID = ll2.ID " + \
				 " where ll2.DefID = %5 " + \  
				 " and ll2.AttrID = %6 " + \  
				 " and d2.ExAtt1 is null " + \  
				 " and ll2.ValStr = ( " + \  
					" select ll.ValStr from DTree d " + \  
					" INNER JOIN LLAttrData ll ON ll.ID = d.DataID " + \  
					" where d.Name = '%7' " + \  
					" and d.SubType = 136 " + \ 
					" and d.ExAtt1 is null " + \  
					" and ll.AttrID = 14) " 
						, settings.EDPMSupplierNumberingID
						, settings.BookNID
						, request.node.pNAME
						, settings.KPOSupplierDocumentNumberID
						, settings.EDPM_KPONumberingID
						, settings.BookNKPOID
						, request.node.pNAME)
		res = Capi.exec(prgCtxAdm.fDBConnect.fConnection, query)
		
		if Length(res) == 0
			response.errMsg = 'WARNING: no documents was found to create links'
			echo('CollectDocsInBook 59 row ' +response.errMsg)
			response.ok = FALSE
		end
		
		List childs = DAPI.ListSubNodes(WPBooK)
		
		For child in childs
			Object llnode = $LLIAPI.LLNodeSubsystem.GetItem(child.pSubType)
			Dynamic status = llnode.NodeDelete( child )
		end
		
		localResult = .CreateLink(prgCtxAdm, OrigWPNode, WPBooK)
		
		For doc in res
			singleNode = DAPI.getNodeByID(prgCtxAdm.DSession().fSession, doc.ID)
			localResult = .CreateLink(prgCtxAdm, singleNode, WPBooK)
		end
		
		if isFeature(request,'NextURL')
			response.location = request.NextURL
		else
			response.location = Str.format("%1?func=ll&objId=%2&objAction=browse", request.SCRIPT_NAME, request.objID)
		end
		return response

	end
	
	function Assoc CreateLink( Object prgCtx, DAPINODE originalNode, Dynamic parentNode )
			
		Integer		result
		Assoc		retval
		DAPINODE	aliasNode
		
		if Isdefined( originalNode ) && Isdefined( parentNode )
			aliasNode = DAPI.AllocNode( prgCtx.DapiSess() )
			
			aliasNode.pName = originalNode.pName
			result = DAPI.AliasNode( originalNode, parentNode, aliasNode )
			if IsError( result )
				retval.ok = FALSE
				retval.errMsg = result
			else
				retval.ok = TRUE
				List childs = DAPI.ListSubNodes(parentNode)
				$LLIAPI.LLNodeSubsystem.GetItem(aliasNode.pSubType).NodeReposition(aliasNode, Length(childs))
				
				
			end
		end
			
		return( retval )
	end
		

end
