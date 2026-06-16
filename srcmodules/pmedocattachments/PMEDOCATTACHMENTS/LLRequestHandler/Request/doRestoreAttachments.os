package PMEDOCATTACHMENTS::LLRequestHandler::Request

public object doRestoreAttachments inherits PMEDOCATTACHMENTS::LLRequestHandler::LLRequestHandler
	override	List	fPrototype = { { 'objID', IntegerType, 0, FALSE, 0 } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= $sscommon.utils.GetAdminPrgCtx()//PrgSession()
		Dynamic		settings, node, item
		Assoc 		res, ret = Assoc{"ok":true,"errMsg":""}
		String		summError = "", sqlGetResoreData = "select * from [PMERestoreAttachmentsHistory] where DeletedNodeID = " + Str.String( r.objID )		
		res	= 	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetResoreData )
		
		if( res.ok && Length( res.data ) > 0 )
			// Restore Attch subfolder
			settings = $PMEDOCATTACHMENTS.Utils.getSettings( prgCtx )
			if( !isError( settings ) )
				
				dynamic names, llnode = $LLIApi.LLNodeSubsystem.GetItem( 0 )
				integer id = res.data[1].AttachFolderID
				dapinode _node = DAPI.GetRecycledNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, id )
				if( isError( _node ) )
					return assoc{"ok":false,"errMsg":"Error getting recycled node."}
				end
				assoc rNamesData = $LLIAPI.DeletedItemsUtils.GetRestoreNames( prgCtx, _node )
				if ( rNamesData.ok == true )
					names = rNamesData.multiLingualNames
				else
					return assoc{"ok":false,"errMsg":"Error getting restored node names."}
				end
				assoc _res = llnode.NodeRestore( _node, undefined, undefined, names )
				
				if( !_res.ok )
					return _res
				end
				// restore files
				llnode = $LLIApi.LLNodeSubsystem.GetItem( 144 )
				for item in res.data
					
					id = item.LinkedNodeID 
					_node = DAPI.GetRecycledNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, id )
					if( IsError( node ) )
						continue
					end
					rNamesData = $LLIAPI.DeletedItemsUtils.GetRestoreNames( prgCtx, _node )
					if ( rNamesData.ok == true )
						names = rNamesData.multiLingualNames
					else
						return assoc{"ok":false,"errMsg":"Error getting restored node names."}
					end
					_res = llnode.NodeRestore( _node, undefined, undefined, names )
				end
			else
				return assoc{"ok":false,"errMsg":"No finding objects to restore"}
			end
		end
		
		if( res.ok && Length( res.data ) > 0 )
			
			Dynamic tmp
			for item in res.data
				node = DAPI.GetNodeByID( prgCtx.DapiSess(), item.LinkedNodeID )
				if( IsError( node ) )
					continue
				end		
				// Restore XRef
				tmp = $PMEDOCATTACHMENTS.Utils.addXRef( prgCtx, r.objID, node.pID )
				if( !tmp.ok )
					summError += " </br> " +  tmp.errMsg
				else
					// clear history data
					String sqlDelHistory = "delete from [PMERestoreAttachmentsHistory] where abs( LinkedNodeID ) = abs( " + Str.String( node.pID ) + ")"
					res	= 	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlDelHistory, true )
					if( !res.ok )
						summError += " </br> " +  res.errMsg
					end
				end
			end
		end
		
		if( summError != "" )
			ret = Assoc{"ok":false,"errMsg":summError}
		end
		
		$SSCOMMON.Utils.sendJSON(ctxOut, this, Web.toJSON( ret ) )
		return Undefined
	end
end
