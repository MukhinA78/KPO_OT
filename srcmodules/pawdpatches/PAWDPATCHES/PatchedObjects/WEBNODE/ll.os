package PAWDPATCHES::PatchedObjects::WEBNODE

public object LL inherits WEBNODE::NodeRequestHandler::LL

	override script Execute
		/*
		 * This is the method handles the dispatching of webnode requests and is executed when func=ll
		 * It examines the request and then calls the appropriate function requested after validating
		 * the input parameters specified by the function's prototype.
		 *
		 * @param {Dynamic} ctxIn 
		 * @param {Dynamic} ctxOut 
		 * @param {Record} request 
		 *
		 * @returnFeature {Dynamic} Undefined 
		 */
		function Dynamic Execute(
			Dynamic		ctxIn,
			Dynamic		ctxOut,
			Record		request )
				
			Assoc		result
			Assoc		callbackResponses
			Object		callback
			Object		webNode
			Object		webNodeAction
				
			String		secureRequestTokenFunctionString
			List		contentComponents
			String		tempString
			Object		pageManager
			Assoc		guiComponents
			Assoc		data
			Assoc		rtnVal
			Integer		parentID
			Assoc		qdsResponse
				
			String		actionName
			Object		prgCtx = .PrgSession()
			Object		AVAPI = $ActiveView.ActiveViewAPI
			List		ModifyRequestCallbacks = $WEBNODE.ModifyRequestSubsytem.GetItems()
		
			// OVERRIDE <<
			integer userId = prgCtx.fUsession.fUserId
			DAPINODE node
			string sortParam
			if ( isFeature( request, 'objId' ) )
				node = DAPI.GetNodeByID( prgCtx.fDSession.fSession, request.objId )
				if( isNotError( node ) && node.pSUBTYPE != 31402 )
					if( !isFeature( request, 'sort') ) 
						sortParam = $PAWDPATCHES.Utils.getSortDefaultParam( prgCtx, userId, node)
						if( sortParam )
							List params = RecArray.FieldNames( request )
							params = List.setAdd( params, "sort" )
							integer i, len= length( params )
							recArray newRequest = RecArray.create( params )
							RecArray.AddRecord( newRequest, {} )
							for( i = 1; i<=len; i+=1 )
								newRequest[1].( params[i] ) = request.( params[i] )
							end
							newRequest[1].sort = sortParam
							request = newRequest[1]
						end
					else
						sortParam = $PAWDPATCHES.Utils.getSortDefaultParam( prgCtx, userId, node, request.sort )
						request.sort = sortParam
					end
				end
			end
			// OVERRIDE >>
			
			result = .InArgsToRequest( ctxIn, ctxOut, request )
			
			if ( result.ok == TRUE )
			
				request = result.request
				webNode = request.webNode
		
				$WEBDSP.WebTimingsPkg.AddTimingData( '__ExecutionHandler', webNode )
					
				if ( Assoc.IsKey( result, 'prgCtx' ) && IsDefined( result.prgCtx ) )
					
					prgCtx = result.prgCtx
					
				end
					
				.SetPageManager( request.pageManager ) 
		
				// Modify the request parameters based on the action
		
				for callback in ModifyRequestCallbacks
		
					request = callback.ModifyRequest( prgCtx, request )
		
				end
							
				// Check if this a webnode action in the webnode action system
				actionName = Str.Format( "Action-%1", request.objAction )
				webNodeAction = webNode.Action( request.objAction )
					
				if ( IsDefined( webNodeAction ) )
						
					// Check whether this action should extend user's session
						
					if ( webNodeAction.ExtendSessionTimeout( prgCtx, request.objAction ) )
							
						result = ._TouchUserSession( prgCtx )
							
						if ( result.ok != TRUE )
							
							.fError = result.errMsg
								
						end
							
					end
		
					// Check whether in Content Manager mode and can run this action
						
					if ( IsUndefined( .fError ) )
							
						if ( $LLIAPIUTILS.ContentMgrPkg.IsInContentMgrMode( prgCtx ) )
								
							if ( !webNodeAction.ContentMgrCanRun( prgCtx, request.objAction ) )
									
								.fError = [WEBNODE_ERRMSG.YouAreNotAllowedToPerformThisAction]
									
							end
								
						end
						
					end
		
					//
					//	Secure Request Token for WebNodeAction
					//
										
					if ( IsUndefined( .fError ) )
						
						if ( webNodeAction.SecureRequestTokenEnabled() == TRUE )
							
							if ( IsFeature( request, "secureRequestToken" ) )
								
								//	Check the Secure Request Token
								result = $WEBDSP.RequestHandlerUtils.CheckSecureRequestToken( prgCtx, request.secureRequestToken )
									
								if ( result.ok != TRUE )
									
									.fError = result.errMsg
								end
							else
			
								.fError = [WEBDSP_ERRMSG.YourRequestContainedInvalidContentPleaseContactYourSystemAdministrator]
								EchoError( "$WEBDSP.RequestHandlerUtils.CheckSecureRequestToken: No SecureRequestToken." )
							end
						end
							
					end
										
					if ( IsUndefined( .fError ) )
						
						//	Execute the action.
						result = webNodeAction.Execute( webNode, request )
							
						// Grab the default style sheet list.
						.fStyleSheetFiles = { @.fStyleSheetFiles, @webNodeAction.StyleSheetFiles() }
							
						//	Extract the response info.
						.SetResponseFeatures( result.response )
							
						//	Set the WebScript parameters.
						.fRequest = result.request
						.fResponse = result.response
						
					end
					
					// Check if it is an Action- type action	
				elseif ( OS.IsFeature( webNode, actionName ) )
						
					// Check whether this action should extend user's session
						
					if ( webNode.ExtendSessionTimeout( prgCtx, request.objAction ) )
							
						result = ._TouchUserSession( prgCtx )
							
						if ( result.ok != TRUE )
							
							.fError = result.errMsg
								
						end
							
					end
		
					// Check whether in Content Manager mode and can run this action
						
					if ( IsUndefined( .fError ) )
							
						if ( $LLIAPIUTILS.ContentMgrPkg.IsInContentMgrMode( prgCtx ) )
								
							if ( !webNode.ContentMgrCanRun( prgCtx, request.objAction ) )
									
								.fError = [WEBNODE_ERRMSG.YouAreNotAllowedToPerformThisAction]
									
							end
								
						end
						
					end
		
					//
					//	Secure Request Token for WebNode
					//
						
					if ( IsUndefined( .fError ) )
						
						secureRequestTokenFunctionString = "SecureRequestTokenEnabled_" + request.objAction
							
						if ( IsFeature( webNode, secureRequestTokenFunctionString ) )
							
							if ( webNode.( secureRequestTokenFunctionString )() == TRUE )
								
								if ( IsFeature( request, "secureRequestToken" ) )
									
									//	Check the Secure Request Token
									result = $WEBDSP.RequestHandlerUtils.CheckSecureRequestToken( prgCtx, request.secureRequestToken )
										
									if ( result.ok != TRUE )
										
										.fError = result.errMsg
									end
								else
				
									.fError = [WEBDSP_ERRMSG.YourRequestContainedInvalidContentPleaseContactYourSystemAdministrator]
									EchoError( "$WEBDSP.RequestHandlerUtils.CheckSecureRequestToken: No SecureRequestToken." )
								end
								
							end
							
						end
							
					end
					
					//
					//	Check Prototype
					//
						
					if ( IsUndefined( .fError ) )
						
						// Does the action have a prototype?
						if ( OS.IsFeature( webNode, "fPrototype" + request.objAction ) )
								
							// Validate the action's parameters.
							.CheckArgsUtil( request, \
								webNode.( "fPrototype" + request.objAction ) )
								
							// CheckArgsUtil stores changes in .fArgs, push changes back into the request
							request = .fArgs
						end
					end
		
					// If we have invalid action parameters then .fError will be set
					if ( IsUndefined( .fError ) )
							
						Assoc	parm = .SetupParmAssoc( request, prgCtx )
							
						// Execute action callbacks.
						result = $WebNode.ActionCallbackRegistry.ExecuteCallbacks( \
									request, \
									parm.response )
							
						if ( IsDefined( result.response.error.message ) )
							
							parm.response = result.response
								
						else
							callbackResponses = parm.response.callbackResponses
								
							// The action callbacks may modify the request
							parm.request = result.request
								
							if ( $QDS.CSDistUtils.CheckQDSCallbackResponse(  result.response.callbackResponses ) )
						
								// $QDS module has callback to check the action, if GCS is enabled and parent node is in remote site,
								// the action request will be sent to remote site. If execute the action successfully, the action will
								// clone back to local site, ( this action is for metadata only ), and set to nextURL to return. 
								// If it is failed, the error will set to result.response.error.message, it will catch at the beginnig.
								// JIRA CSD-580, CSD-602
						
								parm.response.location = parm.request.nextURL
									
								// If CheckQDSCallbackResponse return TRUE, qdsResponse should be defined
								qdsResponse = result.response.callbackResponses.qdsResponse
									
								// If this is a json request a full GUI is not needed and we can close the socket. Drag and Drop uses this for instance.
								// Currently we only process create2 action, see same check in $WEBDOC.DocNode.Document.Create2
								if ( IsFeature( request, "json" ) && ( request.json == TRUE ) && IsDefined( qdsResponse ) )
		
									rtnVal.ok = qdsResponse.ok 
									rtnVal.errMsg = qdsResponse.error
										
									//	Get the parent node id .. use specific location if present
									if ( RecArray.IsColumn( request, 'CTT_ID' ) )
								
										parentID = Str.StringToInteger( request.CTT_ID )
											
									else
										
										parentID = request.parentID
											
									end
									parm.response.headers = $WebLL.WebUtils.SetWebCookie( request, "LastDestID", Str.String( parentID ), Undefined, Undefined, FALSE )
								
									Web.Write( request.ctxOut, $WebLL.JSONUtils.GetJSONHeader( parm.response.headers ) )
									Web.Write( request.ctxOut, $WebLL.JSONUtils.ToJSON( rtnVal ) )
									
									if ( Type( request.ctxOut ) == Socket.SocketType )
							
										Socket.Close( request.ctxOut )
										request.handler.fSocketClosed = TRUE
											
									end
										
								end
									
							else
								
								// Execute the action.
								webNode.( actionName )( parm )
									
							end
								
							if ( Str.Lower( request.func ) == 'll' )
		
								data = parm.response.data
								guiComponents = data.guiComponents
								pageManager = data.pageManager
		
								tempString = Str.Lower( request.objAction )
		
								switch tempString
									case 'audit'
										AVAPI.ProcessAuditTabOverride( parm )
									end
		
									case 'create'
										AVAPI.ProcessAddItemPageOverride( parm )
									end
		
									case 'info'
										AVAPI.ProcessSpecificTabOverride( parm )
									end
		
									case 'properties'
										AVAPI.ProcessGeneralTabOverride( parm )
									end
		
									case 'versions'
										AVAPI.ProcessVersionsTabOverride( parm )
									end
		
									default
										parm.response.orig = TRUE
									end
								end
		
								if ( parm.response.orig != TRUE )
									// Use ActiveView.
									guiComponents.livelink.SetContentHTMLFile( "", .module( "activeview" ).fHTMLPrefix + "activeview-base.html" )
		
									contentComponents = pageManager.getContentComponents()
									contentComponents = List.SetAdd( contentComponents, guiComponents.livelink )
		
									pageManager.setContentComponents( contentComponents )
									pageManager.SetOnLoadScript( "resetPopup();" )
									pageManager.SetContentHTMLFile( "", "" )
								end
		
								data.pageManager = pageManager
								data.guiComponents = guiComponents
							end
		
							// Store action callback responses
							parm.response.callbackResponses = callbackResponses					
						end
							
						// Grab the default style sheet list.
						.fStyleSheetFiles = { @.fStyleSheetFiles, @webNode.StyleSheetFiles() }
							
						// Extract the response info.
						.SetResponseFeatures( parm.response )
							
						// Set the WebScript parameters.
						.fRequest = parm.request
						.fResponse = parm.response
					end
					
				else
					// Not a valid action.
					.fError = [WebNode_ErrMsg.InvalidActionSpecified]
				end
			end	
				
			return Undefined
		end


	endscript
end
