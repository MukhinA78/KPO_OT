package SAPDMCFMANAGER::Service

public object ClassificationManager inherits SAPDMCFMANAGER::Service

	override	String	fDescription = 'SAPDM Classification Manager Web Service'
	override	Boolean	fEnabled = TRUE
	override	String	fNamespace = 'SAPDMClassificationManager'
	override	String	fNamespaceDescription = 'Provides the classes and interfaces for working with Classifications and RM Classifications'
	override	List	fSignature = { { 'CFCreateNode', 'Create CFNode.', { { 'CFNode node', 'CFNode parameters.' } }, 'Integer', 'Created Node Id.' }, { 'CFUpdateNode', 'Update CFNode.', { { 'CFNode node', 'CFNode parameters.' } }, 'Boolean', 'True - update successful.' } }


	
	public function Assoc CFCreateNode( CFNode )
			
			Assoc		retVal
			Assoc		result
			
			Boolean 	ok = TRUE
			String		errMsg
			Dynamic		apiError
				
			Object		utils = $Sapdmcfmanager.Utils
			Object 		prgCtx = .fPrgSession
			
			if ( !IsFeature( CFNode, 'fSubtype' ) || !IsDefined( CFNode.fSubtype ) )
				ok = FALSE
				errMsg = 'Subtype undefined'		
			end
			
			if ( ok == True)
			
				if ( ( CFNode.fSubtype == $TypeClassificationTree ) || ( CFNode.fSubtype == $TypeClassification ) || ( CFNode.fSubtype == $TypeRMClassification ))
					DAPINODE pNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, CFNode.fParentId )
		
					if ( IsNotError ( pNode ) )
					
						if (( CFNode.fSubtype == $TypeClassificationTree ) || ( CFNode.fSubtype == $TypeClassification ))
							/* Create Classification Node */
							result = utils.CreateClassification(prgCtx, pNode, CFNode)
						else 
							if ( CFNode.fSubtype == $TypeRMClassification )
								/* Create RM Classification Node */
							 	result = utils.CreateRMClassification(prgCtx, pNode, CFNode)
							end
						end
						
						if ( result.ok == False )
							ok = FALSE
							errMsg = result.errMsg
						end
					else
						ok = FALSE
						errMsg = Str.Format('Parent (%1) not found.', CFNode.fParentId)
					end
				else
					ok = FALSE
					errMsg = 'Subtype unknown'
				end
			end
		
			if ( ok )
				retval = .SetReturnValue( result.node.pID )
			else
				retval = .SetError( 'SAPDMCFManager.Error', errMsg, apiError )
			end
		
			return retVal
		end

	
	public function Assoc CFUpdateNode( CFNode )
			
			Assoc		retVal
			Assoc 		result
			
			Boolean 	ok = TRUE
			String		errMsg
			Dynamic		apiError	
			
			Object		utils = $Sapdmcfmanager.Utils
			Object 		prgCtx = .fPrgSession
			
			if ( !IsFeature( CFNode, 'fSubtype' ) || !IsDefined( CFNode.fSubtype ) )
				ok = FALSE
				errMsg = 'Subtype undefined'		
			end
			
			if ( ok == True)
			
				if ( ( CFNode.fSubtype == $TypeClassificationTree ) || ( CFNode.fSubtype == $TypeClassification ) || ( CFNode.fSubtype == $TypeRMClassification ))
					DAPINODE pNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, CFNode.fParentId )
					DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, CFNode.fId )
		
					if ( IsNotError ( pNode ) && IsNotError ( node ) )
					
						if (( CFNode.fSubtype == $TypeClassificationTree ) || ( CFNode.fSubtype == $TypeClassification ))
							/* Update Classification Node */
							result = utils.UpdateClassification(prgCtx, pNode, node, CFNode)
						else 
							if ( CFNode.fSubtype == $TypeRMClassification )
								/* Update RM Classification Node */
							 	result = utils.UpdateRMClassification(prgCtx, pNode, node, CFNode)
							end
						end
						
						if ( result.ok == False )
							ok = FALSE
							errMsg = result.errMsg
						end				
					else
						ok = FALSE
						errMsg = Str.Format('Parent (%1) not found.', CFNode.fParentId)
					end
				else
					ok = FALSE
					errMsg = 'Subtype unknown'
				end
			end
		
			if ( ok )
				retval = .SetReturnValue( ok )
			else
				retval = .SetError( 'SAPDMCFManager.Error', errMsg, apiError )
			end
		
			return retVal
		end

end
