package KPOINTEGRATIONS::AdminLLRequestHandler::FixJobDescriptionName

public object UpdateFixJobDescriptionName inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {	{ 'Data', ListType, 'Data', false },
										{ 'Type', StringType, 'Type', false } }
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		List		data = r.data
		dynamic		nodeId//, nodeData, attrData
		//dynamic 	requestAttrsData
		//list requestCats
		if( isFeature( r, "attrsData" ) )
			//requestAttrsData = Web.FromJSON( r.attrsData )
			//requestCats = assoc.keys(requestAttrsData)
		end
		assoc result
		for nodeid in data
			
				string newNodeName = ""
				string sqlStr = "select top 1 audit.DataID, audit.Value1, audit.Value2 from DAuditNew audit where audit.DataID = %1 and audit.AuditID=5 and  audit.AuditDate < '2021-03-21 09:50:00'"
				//string sqlStr = "select top 1 audit.DataID, audit.Value1, audit.Value2 from DAuditNew audit where audit.DataID = %1 and audit.AuditID=5 and  audit.AuditDate > '2021-03-21 11:29:18.593'"
				sqlStr = str.format( sqlStr, nodeid )
				assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
				if( res.ok && Length( res.data ) > 0 )
					newNodeName = res.data[1].Value2
				end
				DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeid )
				if( isNotError( node ) && isDefined( newNodeName ) && newNodeName != "" )
					Object llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
					assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
					Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
					dynamic l
					if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
						
						Assoc newNames
						for l in Assoc.Keys( multilingualName.names )
							newNames.( l ) = newNodeName
						end
						
						result = llnode.NodeRename( node, newNames ) 
					else
						result = llnode.NodeRename( node, newNodeName )
					end
					
					if !result.OK
						.addLog( prgCtx, node.pID, 'rename', 0, 'Rename with error' )
					else
						.addLog( prgCtx, node.pID, 'rename', 1, '' )
					end
				end
		end
		Assoc	ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
	
	function addLog( Object prgCtx, nodeID, string _type, boolean status, string errMsg )
		string sqlStr = " insert into [update_categories_history_tmp] ( [DataID], [Type], [Status], [ErrMsg] ) values (%1, N'%2', %3, N'%4')"
		sqlStr = str.format( sqlStr, nodeID, _type, (status)?1:0, errMsg )
		$SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
	end
end
