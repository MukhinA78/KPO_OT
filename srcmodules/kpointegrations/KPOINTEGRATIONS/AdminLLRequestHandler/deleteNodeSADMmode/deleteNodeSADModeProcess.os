package KPOINTEGRATIONS::AdminLLRequestHandler::deleteNodeSADMmode

public object deleteNodeSADModeProcess inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = true
	override	List	fPrototype = { \
							{ 'objID', IntegerType, 'objID', false }
						}
	string		fMessage
	override script Execute
		function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
			
			Object		prgCtx	 = .PrgSession()
			.fError = ""
			.fMessage = "Node has been deleted." 
			if ( !IsDefined( prgCtx ) || !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
				.fError = "You have not permission for this content. Please request to administrator CS."
				return undefined
			end
			
			assoc delRes
			Dynamic node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.objId, FALSE )
			if ( IsError( node ) ) 
				node = DAPI.GetRecycledNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.objId ) 
				if ( IsError( node ) )
					.fError = str.format( "Error. Incorrect nodeID='%1'  error. API return ( %2 )", r.objID, Error.ErrorToString( node ) )
					return undefined
				else
					delRes = purgeNode( prgCtx, node )
					if( delRes.ok )
						.fMessage = "Node successully deleded."
					else
						.fError = str.format( "Error. Incorrect nodeID='%1'  error. API return ( %2 )", r.objID, delRes.errMsg )
						return undefined
					end
				end
			end
			
			
			integer subtype = node.pSubType
			
			switch( subtype )
				case 144, 749					
					delRes = deleteNode( prgCtx, node )
				end
				case (31066)
					RecArray nodesForDelete 		
					string sqlStr = str.format( "select DataID from DTreeAncestors where AncestorID = %1", r.objId )
					assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
					if( res.ok && Length( res.data ) > 0 )
						nodesForDelete = res.data
						integer id, i = 0
						for( i = 1; i <= Length( nodesForDelete ); i+=1 )
							id = nodesForDelete[i].DataID
							clearRegisterData( prgCtx, id ) 
						end
						delRes = deleteNode( prgCtx, node )
						if( delRes.ok )
							.fMessage = "Node successully deleded."
						else
							.fError = str.format( "Error. Incorrect nodeID='%1'  error. API return ( %2 )", r.objID, delRes.errMsg )
							return undefined
						end
					else
						.fError = str.format( "Error get child nodes: API return( %1 )", res.errMsg )
					end
				end
			end			
			boolean ok = true			
			if( .fError )
				ok = false
			end
			
			
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( Assoc{"ok":ok, "message": .fMessage, "errMsg": .fError } ) )
		end
		
		function boolean existInRecycled( object prgCtx, integer nodeId )
			string sqlStr = str.format("select * from DTreeDeleted where DataID=%1", nodeId )
			assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( res.ok && Length( res.data ) > 0 )
				return true
			else
				return false
			end
		end
		
		function assoc deleteNode( object prgCtx, dynamic node )
			integer nodeId = node.pID
			Object 	llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			Assoc	ret = llnode.NodeDelete( node )
			if( ret.ok )
				node = DAPI.GetRecycledNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeId )
				if ( IsError( node ) )
					ret = Assoc{"ok":false,"errMsg": Error.ErrorToString( node ) }
				else
					ret = purgeNode( prgCtx, node )					
				end
			end 
			if( ret.ok  )
				ret = clearRegisterData( prgCtx, nodeId )
			end
			return  ret 
		end
		
		function assoc purgeNode( object prgCtx, dynamic node )
			Object 	llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			Assoc	ret = llnode.NodePurge( node )
			return  ret
		end
		
		function assoc clearRegisterData( object prgCtx, integer nodeId )
		
			string sqlStr = ""
			sqlStr = "delete from CN_Attributes where SequenceId = ( select top 1 Id from CN_Sequences where DataId=%1 )"
			sqlStr = str.format( sqlStr, nodeId )
			assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
			sqlStr = "delete from CN_Sequences where DataId=%1"
			sqlStr = str.format( sqlStr, nodeId ) 
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
			
			return res 
		end
	endscript
end
