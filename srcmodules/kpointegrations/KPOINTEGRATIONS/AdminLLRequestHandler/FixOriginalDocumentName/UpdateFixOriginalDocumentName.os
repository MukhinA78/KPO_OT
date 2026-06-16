package KPOINTEGRATIONS::AdminLLRequestHandler::FixOriginalDocumentName

public object UpdateFixOriginalDocumentName inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {	{ 'Data', ListType, 'Data', false },
										{ 'Type', StringType, 'Type', false } }
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		List		data = r.data
		dynamic		nodeId, nodeData, attrData
		dynamic 	requestAttrsData
		list requestCats
		if( isFeature( r, "attrsData" ) )
			requestAttrsData = Web.FromJSON( r.attrsData )
			requestCats = assoc.keys(requestAttrsData)
		end
		for nodeid in data
			
			string newValue = ""
			string sqlStr = "select top 1 audit.DataID, audit.Value1, audit.Value2 from " + 
							"DAuditNew audit where audit.DataID = %1 and audit.AuditID=5 and  audit.AuditDate = ( select min( audit1.AuditDate ) from DAuditNew audit1 where audit1.DataID = %1 and audit1.AuditID= 5 )"
			//string sqlStr = "select top 1 audit.DataID, audit.Value1, audit.Value2 from DAuditNew audit where audit.DataID = %1 and audit.AuditID=5 and  audit.AuditDate > '2021-03-21 11:29:18.593'"
			sqlStr = str.format( sqlStr, nodeid )
			assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
			if( res.ok && Length( res.data ) > 0 )
				newValue = res.data[1].Value2
			end
			if( isDefined( newValue ) && newValue != "" )
				Object llnode
				boolean uStatus
				string uError
				DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeid )
				if IsDefined ( node ) && IsNotError ( node )
					llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
					if( IsNotError( llnode ) )
						nodeData = llnode.NodeCategoriesGet( node )
						if( nodeData.OK )
							attrData = nodeData.AttrData
							if( length( requestCats) > 0 )
								list existCats = assoc.keys( attrData.fData )
								integer i, j
								for( i = 1; i<=Length(existCats); i+=1)
									integer existCat = existCats[i][1]
									for( j = 1; j<=Length(requestCats); j+=1)
										string strExistCat = str.string( existCat )
										if( requestCats[j] ==  strExistCat )
											list attrsKeys = assoc.keys( requestAttrsData.( strExistCat ) )
											integer k = 1
											for( k = 1; k<=Length(attrsKeys); k+=1 )
												if( isfeature( requestAttrsData, strExistCat ) )
													assoc nextObj = requestAttrsData.( strExistCat )
													dynamic nextObjKey = attrsKeys[k] 
													if( isfeature( nextObj, nextObjKey ) )
														if( nextObj.( nextObjKey ).type == "String")
															attrData.fData.( existCats[i] ).Values[ 1 ].( str.stringToValue( nextObjKey ) ).Values = { newValue }
														end
													end
												end
											end
										end
									end
								end
							end
							assoc updateRes = llnode.NodeCategoriesUpdate ( node, attrData )
							uStatus = updateRes.ok
							uError = updateRes.errMsg
						else
							uStatus = false	
							uError = str.format("can not get categories for node ID = %1", nodeid )
						end
					end
				else
					uStatus = false	
					uError = str.format("can not get node by ID = %1", nodeid )
				end
				.addLog( prgCtx, nodeid, r.Type, uStatus, uError )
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
