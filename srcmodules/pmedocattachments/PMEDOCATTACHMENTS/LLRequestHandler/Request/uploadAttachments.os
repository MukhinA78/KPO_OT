package PMEDOCATTACHMENTS::LLRequestHandler::Request

public object uploadAttachments inherits PMEDOCATTACHMENTS::LLRequestHandler::LLRequestHandler
	
	override	List	fPrototype = { { 'parentId', IntegerType, 0, FALSE, 0 }, { 'containerId', IntegerType, 0, FALSE, 0 } }
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 	=	$sscommon.Utils.GetAdminPrgCtx()
		Integer		i, attachmentsFolderID, containerId, createdNodeID
		Assoc		res, check
		String 		JSONstr, folderName, bufName = "", bufName1 = ""
		Dynamic		node, result, parNode, containerNode, settings	=	$PMEDOCATTACHMENTS.Utils.getSettings( prgCtx )
		Object		llnode 		= $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder )
		
		if( !isError( settings ) )
			
			parNode = DAPI.GetNodeByID( prgCtx.DapiSess(), settings.attachmentsFolderID)
			containerNode = DAPI.GetNodeByID( prgCtx.DapiSess(), r.containerId )
			if IsDefined ( parNode ) && IsNotError ( parNode ) && IsDefined ( containerNode ) && IsNotError ( containerNode )
				bufName = containerNode.pName
				if( Length( bufName ) > 20 )
					for i = 1 to 20
						bufName1 += bufName[i]
					end
					bufName = bufName1
				end
				folderName = bufName+"_"+Str.ValueToString( containerNode.pID )
				check = $PMEDOCATTACHMENTS.Utils.getNodeByName ( prgCtx, parNode, $TypeFolder, folderName )
				if( !check.OK )
					result = llnode.NodeAlloc( parNode, folderName )
					if ( result.ok == TRUE )
						node = result.Node
						//node.pWorldPerm = $PSee //| $PSeeContents
						//node.pGroupPerm = $PSee //| $PSeeContents
						result = llnode.NodeCreate( node, parNode )
						attachmentsFolderID =result.node.pID
					end
				else
					attachmentsFolderID = check.value;
				end
				
				r.parentId = attachmentsFolderID
				res = ._Execute( r, attachmentsFolderID )
				// Make Xreferences 
				if( res.OK )
					createdNodeID = res.createdNodeID
					containerId = r.containerId
					$PMEDOCATTACHMENTS.Utils.addXRef( .PrgSession(), createdNodeID, containerId )
				end
				// Copy rights
				if( settings.updateRights )
					$PMEDOCATTACHMENTS.Utils.CopyPermissions( prgCtx, attachmentsFolderID, containerId )
					$PMEDOCATTACHMENTS.Utils.CopyPermissions( prgCtx, createdNodeID, containerId )
				end
				JSONstr = $SSCOMMON.Utils.toJSON( res )
				$SSCOMMON.Utils.sendJSON(ctxOut, this, JSONstr)
			else
				$SSCOMMON.Utils.sendJSON(ctxOut, this, Web.toJSON( Assoc{ 'ok': false, 'errMsg': 'Get nodes error.' } ) )
			end
		else
			$SSCOMMON.Utils.sendJSON(ctxOut, this, Web.toJSON( Assoc{ 'ok': false, 'errMsg': 'Settings not configure' } ) )		
		end
		return undefined
	end
	
	function Assoc _Execute( Record request, Integer attachmentsFolderID )
		Assoc ret;
		Dynamic res;
		Object	prgCtx	 	=	$sscommon.Utils.GetAdminPrgCtx()
		ret.OK = false;
		ret.errMsg = Undefined;
		res = .CreateAttachment(prgCtx, Assoc.FromRecord(request), attachmentsFolderID )
		if !res.OK 
			ret.errMsg = res.errMsg
			return ret
		else
			ret.createdNodeID = res.data.node.pID
		end
		ret.OK = TRUE
		return ret
	end
	
	script CreateAttachment
		function Assoc CreateAttachment( Object prgCtx, Assoc req, attachmentsFolderID )
			
			Assoc ret
			Dynamic		res
			Object		webNode
			Record 		args
			
			ret.OK = FALSE
			ret.errMsg = Undefined
			webNode = $WebNode.WebNodes.GetValidItem( 144 ).item
			req.webNode = webNode
			args = Assoc.ToRecord( req )
			Assoc parm = SetupParmAssoc( args, prgCtx )
			res = $WebNode.ActionCallbackRegistry.ExecuteCallbacks( args, parm.response )
			if ( IsDefined( res.response.error.message ) )
				parm.response = res.response
			else
				parm.request = res.request
				// Execute the action.
				webNode.( "Action-Create2" )( parm )
			end		
			If IsDefined(parm.response.error) && IsFeature(parm.response.error,'message') && IsDefined(parm.response.error.message)
				ret.errMsg = Str.String(parm.response.error.message)
				return ret
			end		
			ret.OK = TRUE
			ret.data = parm.response.data
			return ret
		end
		
		function Assoc SetupParmAssoc( \
			Record		request, \
			Object		prgCtx )
			Assoc	parm;		
			//	Init the parameter.
			parm.prgCtx = prgCtx
			parm.response = Assoc.CreateAssoc()
			parm.request = request
			//	Init the response.
			parm.response.error = Assoc.CreateAssoc()
			parm.response.error.prefix = ""
			parm.response.error.message = Undefined
			parm.response.error.detail = Undefined
			parm.response.filename = Undefined
			//parm.response.mimeType = .fDownloadMimeType
			parm.response.location = Undefined
			parm.response.webScript = Undefined
			parm.response.data = Assoc.CreateAssoc()
			parm.response.headers = ""
			parm.response.menuSet = ""
			parm.response.menuArgs = ""
			parm.response.adminHelp = FALSE
			parm.response.styleSheetFiles = {}
			return parm
		end
	endScript
end