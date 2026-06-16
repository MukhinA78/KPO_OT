package SAPDMCFMANAGER

public object Utils inherits SAPDMCFMANAGER::SAPDMcfmanagerRoot

	
	public function CFNodeToAssoc(CFNode)
		
			Assoc result = Assoc.CreateAssoc()
		
			result.id = CFNode.fId
			result.subtype = CFNode.fSubtype
			result.name = CFNode.fName
			result.description = CFNode.fDescription	
			result.managementtype = CFNode.fManagementType	
			result.selectable = CFNode.fSelectable
			result.score = ''
			result.query = ''	
		
			.PrepareMultilingualForCreate( CFNode, result )
			
			return result
		end

	
	public function CFRMNodeToAssoc(CFRMNode)
		
			Assoc result = Assoc.CreateAssoc()
		
			result.subtype = CFRMNode.fSubtype
			result.name = CFRMNode.fName
			result.description = CFRMNode.fDescription	
			result.managementtype = CFRMNode.fManagementType	
			result.selectable = CFRMNode.fSelectable
			result.score = ''
			result.query = ''	
		
			result.RSI				= CFRMNode.fRSI
			result.fileNumber		= CFRMNode.fFileNumber
			result.fileStatus		= CFRMNode.fFileStatus
			result.createDate		= CFRMNode.fCreateDate
			result.fileStatusDate	= CFRMNode.fFileStatusDate
			result.essential		= CFRMNode.fEssential
			result.storage			= CFRMNode.fStorage
			result.keywords			= CFRMNode.fKeywords
			result.subject			= CFRMNode.fSubject
			result.dispAuthority	= CFRMNode.fDispAuthority
			result.cyclePeriod		= CFRMNode.fCyclePeriod
			result.closedFlag		= CFRMNode.fClosedFlag
			result.closedDate		= CFRMNode.fClosedDate
			//result.lastFolderNumber = CFRMNode.fLastFolderNumber	
		
			.PrepareMultilingualForCreate( CFRMNode, result )
			
			return result
		end

	script CFRMNodeToAssocForUpdate
	
			
				function CFRMNodeToAssoc(CFRMNode)
				
					Assoc result = Assoc.CreateAssoc()
				
					result.subtype = CFRMNode.fSubtype
					result.name = CFRMNode.fName
					result.description = CFRMNode.fDescription	
					result.managementtype = CFRMNode.fManagementType	
					result.selectable = CFRMNode.fSelectable
					result.score = ''
					result.query = ''	
				
					result.rsi				= CFRMNode.fRSI
					result.fileNumber		= CFRMNode.fFileNumber
					result.status 		    = CFRMNode.fFileStatus
					result.createDate		= CFRMNode.fCreateDate
					result.statusDate		= CFRMNode.fFileStatusDate
					result.essential		= CFRMNode.fEssential
					result.storage			= CFRMNode.fStorage
					result.keywords			= CFRMNode.fKeywords
					result.subject			= CFRMNode.fSubject
					result.dispAuthority	= CFRMNode.fDispAuthority
					result.vitalRecordCycle	= CFRMNode.fCyclePeriod
					result.closedFlag		= CFRMNode.fClosedFlag
					result.closedDate		= CFRMNode.fClosedDate
					//result.lastFolderNumber = CFRMNode.fLastFolderNumber		
					
					result.applyToSubItems	= FALSE
					result.objAction = 'info2'
				
					.PrepareMultilingualForCreate( CFRMNode, result )
					
					return result
				end
			
		
	
	endscript

	
	public function Assoc CreateClassification(Object prgCtx, DAPINODE parentNode, CFNode)
			Assoc		retVal
			Assoc		checkVal
		
			String		errMsg = ''
		
			// Setup default return value
			retVal.ok = TRUE
			retVal.errMsg = errMsg
			
			Assoc nodeInfo = .CFNodeToAssoc(CFNode)
		
			echo( Str.Format( '       parent: %1', parentNode.pID ) )
			echo( Str.Format( '         name: %1', nodeInfo.name ) )
			echo( Str.Format( '  description: %1', nodeInfo.description ) )
			echo( Str.Format( '     man type: %1', nodeInfo.managementtype ) )
			echo( Str.Format( '   selectable: %1', nodeInfo.selectable ) )
			
			if ( retVal.ok ) 
				
		
				// Create the classification node
				checkVal = $Classification.ClassificationUtils.ImportCreateClassificationNode( prgCtx, \
																						       parentNode, \
																			  			       nodeInfo.subtype, \
																			 	 		       nodeInfo, \
																			 	 		       True, \
																			 	 		       undefined )
				if ( checkVal.ok ) 															 	 		 
					// Node created successfully.. pass new node back to highlevel XML parsing code
		
					// Ensure node is defined
					if ( Assoc.IsKey( checkVal, "node" ) && IsNotError ( checkVal.node ) )
						retVal.node = checkVal.node
					else
						retVal.ok = FALSE
						retVal.errMsg = [Classification_ErrMsg.NewClassificationTreeNodeNotDefined]
					end
				
				else
					// Failed to create new classification tree node
					retVal.ok = FALSE
					retVal.errMsg = checkVal.errMsg	
				end
			
			end
																		 	 		 
			return retVal	
		end

	
	public function Assoc CreateRMClassification(Object prgCtx, DAPINODE parentNode, CFRMNode)
			Assoc		retVal
			Assoc		checkVal
		
			String		errMsg = ''
		
			// Setup default return value
			retVal.ok = TRUE
			retVal.errMsg = errMsg
			
			Assoc nodeInfo = .CFRMNodeToAssoc(CFRMNode)
		
			echo( Str.Format( '        parent: %1', parentNode.pID ) ) 
			echo( Str.Format( '          name: %1', nodeInfo.name ) ) 
			echo( Str.Format( '   description: %1', nodeInfo.description ) ) 
			echo( Str.Format( '      man type: %1', nodeInfo.managementtype ) ) 
			echo( Str.Format( '    selectable: %1', nodeInfo.selectable ) ) 
			echo( Str.Format( '         score: %1', nodeInfo.score ) )
			echo( Str.Format( '         query: %1', nodeInfo.query ) )
			
			echo( Str.Format( '           RSI: %1', nodeInfo.RSI ) )
			echo( Str.Format( '    fileNumber: %1', nodeInfo.fileNumber ) )
			echo( Str.Format( '    fileStatus: %1', nodeInfo.fileStatus ) )
			echo( Str.Format( '    createDate: %1', nodeInfo.createDate ) )
			echo( Str.Format( 'fileStatusDate: %1', nodeInfo.fileStatusDate ) )
			echo( Str.Format( '     essential: %1', nodeInfo.essential ) )
			echo( Str.Format( '       storage: %1', nodeInfo.storage ) )
			echo( Str.Format( '      keywords: %1', nodeInfo.keywords ) )
			echo( Str.Format( '       subject: %1', nodeInfo.subject ) )
			echo( Str.Format( ' dispAuthority: %1', nodeInfo.dispAuthority ) )
			echo( Str.Format( '   cyclePeriod: %1', nodeInfo.cyclePeriod ) )
			echo( Str.Format( '    closedFlag: %1', nodeInfo.closedFlag ) )
			echo( Str.Format( '    closedDate: %1', nodeInfo.closedDate ) )
			
			if ( retVal.ok )
			
				if ( nodeInfo.closedFlag == True)
					retVal.ok = FALSE
					retVal.errMsg = 'ClosedFlag can not be True due to creation.'
				end	 
				
				if (retVal.ok)
		
				// Create the classification node
				checkVal = ._RMCreateClassificationNode( prgCtx, \
							 					         parentNode, \
														 nodeInfo.subtype, \
														 nodeInfo, \
														 True, \
														 undefined )
				if ( checkVal.ok ) 															 	 		 
					// Node created successfully.. pass new node back to highlevel XML parsing code
		
					// Ensure node is defined
					if ( Assoc.IsKey( checkVal, "node" ) && IsNotError ( checkVal.node ) )
						retVal.node = checkVal.node
					else
						retVal.ok = FALSE
						retVal.errMsg = [Classification_ErrMsg.NewClassificationTreeNodeNotDefined]
					end
				
				else
					// Failed to create new classification tree node
					retVal.ok = FALSE
					retVal.errMsg = checkVal.errMsg	
				end
				
				end
			
			end
																		 	 		 
			return retVal	
		end

	
	public function void PrepareMultilingualForCreate(CFNode, Assoc nodeInfo)
		
			if IsDefined( CFNode.fMultilinguals )
			    object item
			    
				for item in CFNode.fMultilinguals
					String	lang = item.fLanguage
					nodeInfo.( Str.Format( "name_%1", lang ) ) = item.fName
					nodeInfo.( Str.Format( "comment_%1", lang ) ) = item.fDescription
				
				end
				
				//Integer i
				
				//for (i = 1; i <= length(CFNode.fMultilinguals); i+=1)
					//String	language = CFNode.fMultilinguals[i].fLanguage
					//nodeInfo.( Str.Format( "name_%1", language ) ) = CFNode.fMultilinguals[i].fName
					//nodeInfo.( Str.Format( "comment_%1", language ) ) = CFNode.fMultilinguals[i].fDescription
				
				//end
				
			end
		
		end

	
	public function Assoc UpdateClassification(Object prgCtx, DAPINODE parentNode, DAPINODE node, CFNode)
			Assoc		retVal
			Assoc		checkVal
			Assoc		names
			Record      request	
		
			String		errMsg = ''
			Object		dbConnect = prgCtx.fDBConnect
		
			// Setup default return value
			retVal.ok = TRUE
			retVal.errMsg = errMsg
			
			Assoc nodeInfo = .CFNodeToAssoc(CFNode)
		
			echo( Str.Format( '       	  id: %1', nodeInfo.id ) )
			echo( Str.Format( '       parent: %1', parentNode.pID ) )
			echo( Str.Format( '         name: %1', nodeInfo.name ) )
			echo( Str.Format( '  description: %1', nodeInfo.description ) )
			echo( Str.Format( '     man type: %1', nodeInfo.managementtype ) )
			echo( Str.Format( '   selectable: %1', nodeInfo.selectable ) )
			
			nodeInfo.node = node
			request = Assoc.ToRecord(nodeInfo)
			
			if ( retVal.ok ) 
			
				Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( nodeInfo.subtype )
				checkVal = ._GetMultilingualNames( CFNode )
				
				if ( checkVal.ok == TRUE )
					names = checkVal.names
				else
					retVal.ok = FALSE
					retVal.errMsg = checkVal.errMsg
				end
		
				//NodeRename
				if ( retVal.ok )		
					if ( llnode.IsRenameable() == TRUE )
						checkVal = llnode.NodeRename( node, names )
						retVal.ok = ._IsNotError( dbConnect, checkVal, retVal )
					end	
				end
				
				//
				//	Processes the non names data received from the request ( i.e. Comments ) and set it on the node.
			
				//	
			
				if ( retVal.ok )
		
					checkVal = ._MultilingualPost( prgCtx, request, node )
		
		
					if ( checkVal.ok != TRUE )
						retVal.ok = FALSE
						retVal.errMsg = checkVal.errMsg
					end
			
				end
				
				//
				// Perform the update
				//
				if ( retVal.ok )
					nodeInfo.Request = request
					
					checkVal = llnode.NodeUpdate( node, nodeInfo )
					retVal.ok = ._IsNotError( dbConnect, checkVal, retVal )
				end
		
		
				//
				// Update DAPI
				//
				if ( retVal.ok )
					//Update ExtendedData
					Assoc extendedData = node.pExtendedData
				
					if IsError( extendedData ) || !IsDefined( extendedData )
						extendedData = Assoc.CreateAssoc()
					end
				
					extendedData.managementType = nodeInfo.managementtype
					extendedData.selectable = Str.ValueToString( nodeInfo.selectable )
			
					node.pExtendedData = extendedData
				
					if ( DAPI.UpdateNode( node ) != 0 )
						retVal.ok = FALSE
						retVal.errMsg = 'Error update node'
					end
				end		
			end
																		 	 		 
			return retVal	
		end

	
	public function Assoc UpdateRMClassification(Object prgCtx, DAPINODE parentNode, DAPINODE node, CFRMNode)
			Assoc		retVal
			Assoc		checkVal
			Assoc		names
			Record      request	
		
			String		errMsg = ''
			Object		dbConnect = prgCtx.fDBConnect
		
			// Setup default return value
			retVal.ok = TRUE
			retVal.errMsg = errMsg
			
			Assoc nodeInfo = .CFRMNodeToAssocForUpdate(CFRMNode)
		
			echo( Str.Format( '       	  id: %1', nodeInfo.id ) )
			echo( Str.Format( '       parent: %1', parentNode.pID ) )
			echo( Str.Format( '         name: %1', nodeInfo.name ) )
			echo( Str.Format( '  description: %1', nodeInfo.description ) )
			echo( Str.Format( '     man type: %1', nodeInfo.managementtype ) )
			echo( Str.Format( '   selectable: %1', nodeInfo.selectable ) )
			
			echo( Str.Format( '           RSI: %1', nodeInfo.RSI ) )
			echo( Str.Format( '    fileNumber: %1', nodeInfo.fileNumber ) )
			echo( Str.Format( '    fileStatus: %1', nodeInfo.fileStatus ) )
			echo( Str.Format( '    createDate: %1', nodeInfo.createDate ) )
			echo( Str.Format( 'fileStatusDate: %1', nodeInfo.fileStatusDate ) )
			echo( Str.Format( '     essential: %1', nodeInfo.essential ) )
			echo( Str.Format( '       storage: %1', nodeInfo.storage ) )
			echo( Str.Format( '      keywords: %1', nodeInfo.keywords ) )
			echo( Str.Format( '       subject: %1', nodeInfo.subject ) )
			echo( Str.Format( ' dispAuthority: %1', nodeInfo.dispAuthority ) )
			echo( Str.Format( '   cyclePeriod: %1', nodeInfo.cyclePeriod ) )
			echo( Str.Format( '    closedFlag: %1', nodeInfo.closedFlag ) )
			echo( Str.Format( '    closedDate: %1', nodeInfo.closedDate ) )	
			
			nodeInfo.node = node
			request = Assoc.ToRecord(nodeInfo)
			
			if ( retVal.ok ) 
			
				Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( nodeInfo.subtype )
				checkVal = ._GetMultilingualNames( CFRMNode )
				
				if ( checkVal.ok == TRUE )
					names = checkVal.names
				else
					retVal.ok = FALSE
					retVal.errMsg = checkVal.errMsg
				end
		
				//NodeRename
				if ( retVal.ok )		
					if ( llnode.IsRenameable() == TRUE )
						checkVal = llnode.NodeRename( node, names )
						retVal.ok = ._IsNotError( dbConnect, checkVal, retVal )
					end	
				end
				
				//
				//	Processes the non names data received from the request ( i.e. Comments ) and set it on the node.
			
				//	
			
				if ( retVal.ok )
		
					checkVal = ._MultilingualPost( prgCtx, request, node )
		
		
					if ( checkVal.ok != TRUE )
						retVal.ok = FALSE
						retVal.errMsg = checkVal.errMsg
					end
			
				end
				
				//
				// Perform the update
				//
				if ( retVal.ok )
					nodeInfo.Request = request
					
					checkVal = llnode.NodeUpdate( node, nodeInfo )
					retVal.ok = ._IsNotError( dbConnect, checkVal, retVal )
				end
		
		
				//
				// Update DAPI
				//
				if ( retVal.ok )
					//Update ExtendedData
					Assoc extendedData = node.pExtendedData
				
					if IsError( extendedData ) || !IsDefined( extendedData )
						extendedData = Assoc.CreateAssoc()
					end
				
					extendedData.managementType = nodeInfo.managementtype
					extendedData.selectable = Str.ValueToString( nodeInfo.selectable )
			
					node.pExtendedData = extendedData
				
					if ( DAPI.UpdateNode( node ) != 0 )
						retVal.ok = FALSE
						retVal.errMsg = 'Error update node'
					end
				end		
			end
																		 	 		 
			return retVal	
		end

	
	private function Assoc _GetMultilingualNames(CFNode)
			Assoc result = Assoc.CreateAssoc()
			Dynamic item
		
			result.ok = TRUE
			result.names = Assoc.CreateAssoc()
			
			if IsDefined( CFNode.fMultilinguals )
				for item in CFNode.fMultilinguals
					result.names.(item.fLanguage) = item.fName
				end
			end
			
			return result
		end

	script _IsNotError
	
			
				//	Returns a Boolean indicating that the specified data (data)
				//	is not an error.  If it is an error, err.message and err.detail
				//	are set.
				
				function Boolean _IsNotError( \
					Object	dbConnect, \			//	CAPI session.
					Dynamic	data, \					//	Data to validate.
					Assoc	err, \					//	Response error Assoc to fill-out.
					String	errMsg = Undefined )	//	End-user error message.
					
					Assoc	result
					
					Boolean	ok = TRUE				//	Return value.
					
					
					//	Init response error Assoc.
					err.message = Undefined
					err.detail = Undefined
					
					//	Check data for an error.
					result = dbConnect.CheckError( data )
					
					//	Is data an Error?
					if ( !result.ok )
						
						ok = FALSE
						
						SetError( errMsg, \
								  data, \
								  result.errorList, \
								  err )
						
					//	Is data an error Assoc?
					elseif ( Type( data ) == Assoc.AssocType && \
							 data.ok == FALSE && \
							 ( Assoc.IsKey( data, "errMsg" ) || \
							   Assoc.IsKey( data, "apiError" ) ) )
						
						ok = FALSE
						
						//	Check error.
						result = dbConnect.CheckError( data.apiError )
						
						errMsg = ( IsDefined( errMsg ) ) ? errMsg : data.errMsg
						
						//	Is apiError an Error?
						if ( !result.ok )
							
							SetError( errMsg, \
									  data.apiError, \
									  result.errorList, \
									  err )
						else
							err.message = errMsg
						end
					end
					
					return ok
				end
				
				
				
				function void SetError( \
					String	errMsg, \
					Dynamic	apiError, \
					List	errorList, \
					Assoc	err )
					
					
					//	Set error message.
					err.message = ( Type( errMsg ) == StringType ) ? errMsg : Str.String( apiError )
					
					//	Do we have an error list?
					if ( Length( errorList ) > 0 )
						
						String	detail
						Assoc	element
						Integer	i
						
						
						//	Set error detail.
						detail = [WebNode_ErrMsg.ErrorStack] + Str.LF
						
						for ( i = 1; i <= Length( errorList ); i += 1 )
							
							element = errorList[ i ]
							
							detail += Str.Format( "----> %1)  %2:%3:%4%5", \
												  i, \
												  Str.ValueToString( element.error ), \
												  element.errMsg, \
												  element.detail, \
												  Str.LF )
						end
						
						err.detail = detail
					end
				end
			
		
	
	endscript

	/**
		* This method will process all multilingual metadata (except name) that was retrieved from the request.
		*
		* This method will also delete the multilingualWidget.
		*
		* @param {Object} prgCtx
		* @param {Dynamic} request
		* @param {Dynamic} response
		* @param {DAPINODE} node
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok
		* @returnFeature {String} errMsg
		* @returnFeature {Dynamic} apiError
		*/
	private function Assoc _MultilingualPost( \
			Object		prgCtx,\
			Dynamic		request, \
			DAPINODE	node )
			
			Assoc		retVal
			Dynamic		checkVal
			Object		multilingualWidget
			Object		UIObj
			
			Boolean		ok = TRUE
			Dynamic		apiError = Undefined
			String		errMsg = ""
			
			
			// setup and process the multilingual comment information
		
			UIObj = $WEBNODE.WidgetSubsystem.GetItem("MultilingualComment")
			multilingualWidget = UIObj.New( prgCtx )
			
			checkVal = multilingualWidget.GetDataFromRequest( request, { "comment" } )
			
			if ( checkVal.ok == TRUE )	
			
				//	Processes the data received from the request and set it to the node
				checkVal = multilingualWidget.ProcessData( node )
			
				if ( checkVal.ok == FALSE )
			
					ok = FALSE
					errMsg = checkVal.errMsg
					apiError = checkVal.apiError
					
				end
				
			else
			
				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError
				
			end
				
			// if the multilingual widget was created - make sure it gets deleted
			if ( IsDefined( multilingualWidget ) )
				
				multilingualWidget.Delete()
				
			end
		
		
			retVal.ok = ok
			retVal.errMsg = errMsg
			retVal.apiError = apiError
		
			return retVal
		
		end

	/**
		* This method will get the multilingual metadata from the request BEFORE doing the update of the node.
		* The multilingual name information will be set into an Assoc to be passed to to the NodeRename.
		* The remaining multilingual information will get processed AFTER the rename is complete
		* using _SubclassProperties2MultilingualPost
		*
		* @param {Object} prgCtx
		* @param {Dynamic} request
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok
		* @returnFeature {String} errMsg
		* @returnFeature {Dynamic} apiError
		* @returnFeature {Assoc} names
		*/
	private function Assoc _MultilingualPre( \
			Object		prgCtx,\
			Dynamic		request )
		
			Assoc		names
			Assoc		retVal
			Dynamic		checkVal
			Object		multilingualWidget
			Object		UIObj
		
			Boolean		ok = TRUE
			Dynamic		apiError = Undefined
			String		errMsg = ""
			
			
			// setup the multilingual name information and save it in an 
			// Assoc to pass back into calling method
			UIObj = $WEBNODE.WidgetSubsystem.GetItem("MultilingualName")
			multilingualWidget = UIObj.New( prgCtx )
			
			checkVal = multilingualWidget.GetDataFromRequest( request, { "name" } )
			
			if ( checkVal.ok == TRUE )
		
				// get the names back in the form of an assoc to pass to NodeRename
				names = multilingualWidget.GetNames()
			else
				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError
			end
				
			// if the multilingual widget was created - make sure it gets deleted
			If( IsDefined( multilingualWidget ) )
				
				multilingualWidget.Delete()
			end	
			
		
			retVal.ok = ok
			retVal.errMsg = errMsg
			retVal.apiError = apiError
			retVal.names = names
		
			return retVal
		
		end

	
	private function Assoc _RMCreateClassificationNode( \
			Object		prgCtx, \
			DAPINode	parentNode, \
			Integer		subtype, \
			Assoc		nodeInfo, \
			Boolean		icLicenseKey, \
			Assoc		categoryData = Undefined )
												       
			DAPINODE	newNode	= undefined
		
			Object		llNode
			Object		webLLNode
		
			Assoc		retVal
			Assoc		checkVal
			Assoc		status
			Assoc		request
			Assoc		createInfo
			Assoc 		extendedData = Assoc.CreateAssoc()
			
			Dynamic		attrData
			Dynamic		nodeAttrData
		
			List 		catAddUpgradeList
			List		catDef
		
			Integer		s
			
			String		errMsg
			
			Boolean		catsChanged = FALSE	
			Boolean		ok = TRUE
		
			// Setup default return value
			retVal.ok = TRUE
				
			if ( IsError( parentNode ) )
				ok = FALSE	
				errMsg = [Classification_ErrMsg.ParentNodeNotDefined]	
			end
				
			if ( ok ) 		
				// Now create the node	
				status    = $LLIApi.LLNodeSubsystem.GetValidItem( subtype )
				webLLNode = $WebNode.WebNodes.GetItem( subtype )
			
				if ( status.ok )
				
					// Setup values to be sent into the create function	
					llNode = status.llNode
		
					//createInfo.name 			= nodeinfo.name
					//createInfo.comment 		= nodeinfo.description
					
					request.managementType 		= nodeinfo.managementtype
					request.selectable 			= nodeinfo.selectable
					request.score				= nodeinfo.score
		
					request.rsi 				= nodeInfo.RSI
					request.fileNumber			= nodeInfo.fileNumber
					request.status				= nodeInfo.fileStatus
					
					request.createDate			= nodeInfo.createDate
		
					request.statusDate			= nodeInfo.fileStatusDate
		
					request.essential			= nodeInfo.essential
					request.storage				= nodeInfo.storage
					request.keywords			= nodeInfo.keywords
					request.subject				= nodeInfo.subject
					request.dispAuthority		= nodeInfo.dispAuthority
					request.vitalRecordCycle	= nodeInfo.cyclePeriod
					request.closedFlag			= nodeInfo.closedFlag ? 1 : 0
					
					if (nodeInfo.closedFlag)
						request.closedDate		= nodeInfo.closedDate
					end			
							
					$Classification.ClassificationUtils.SetMultilingualForCreate( prgCtx, createInfo, nodeInfo )
					
					createInfo.request = request
					
					// Call create this to make node in LL
					checkVal = $Classification.ClassificationUtils.CreateThisMultilingual( prgCtx, llNode, webLLNode, parentNode, createInfo )
		
					if ( checkVal.ok )
						// Classification node created successfully
						newNode = checkVal.node
					
						echo( Str.Format( 'Made "%1" in "%2"', nodeinfo.name, parentNode.pName ) )
								
						// Set the management type and selectable attributes for the new node in pExtendedData
						extendedData.selectable = Str.ValueToString(request.selectable)
						extendedData.managementType = request.managementType
						
						if ( Length( request.score ) )
							// Score is stored as an Integer
							extendedData.score = Str.StringToInteger( request.score )
						end
		
						newNode.pExtendedData = extendedData
			
						s = DAPI.UpdateNode( newNode )  
		
						if ( s != 0 )
						
							ok = FALSE
							errMsg = [WebClassification_ErrMsg.CouldNotUpdateTheClassificationNode]
							echo( Str.Format( 'Could not update pExtendedData for classification node "%1" (%2)', newNode.pName, newNode.pId ) )
							
						else
						
							// Set the imported query string for the new node, if defined		
			 				if ( Length( nodeinfo.query ) > 0 ) 
				 				request = Assoc.CreateAssoc()
								request.importedQueryString = nodeinfo.query
																
								checkVal = $CLASSIFICATION.ClassificationUtils.PutClassificationData( request, newNode )
						
								if ( ! checkVal.ok )						
									ok = FALSE
									errMsg = [Classification_ErrMsg.CouldNotSaveImportedClassificationQuery]
									echo( checkVal.ErrMsg )
								end
							end // if
		
							// Assign categories from import UI
							if ( ok && IsDefined( categoryData ) )
		
								attrData = categoryData.fAttrData
		
								catAddUpgradeList = categoryData.fCatAddUpgradeList
							
								// Create new category structure
								nodeAttrData = $LLIApi.AttrData.New( prgCtx, newNode.pID, newNode.pVersionNum )
							
								for catDef in catAddUpgradeList
		
									//	Add the category
									checkVal = nodeAttrData.AttrGroupAddByAssoc( catDef, \
																				attrData.fDefinitions.( catDef ), \
																				attrData.fData.( catDef ) )
								
									if ( checkVal.ok )
										catsChanged = TRUE
										
										echo( Str.Format( '%1.ImportCreateClassificationNode: Added category: %2', \
															OS.Name( this ), \
															attrData.fDefinitions.( catDef ).DisplayName ) )
										
									else							
										errMsg = checkVal.errMsg
										ok = FALSE
									end
				
									if !ok
										break
									end
									
								end // for
								
								//	Store the categories if changes were made
								if ( ok && catsChanged )
		
									checkVal = llnode.NodeCategoriesUpdate( newNode, nodeAttrData )
							
									if ( ! checkVal.ok )
										errMsg = checkVal.ErrMsg
										ok = FALSE
									end
								end
													
							end // if
		
							if ( ok ) 
								// Return the new classification node
								retVal.node = newNode			
							end
						
						end // if..else			
		
					else
						// Error creating node	
						String		errString = IsDefined(checkVal.errMsg) ? checkVal.errMsg : [RECMAN_ERRORS.NodeNameIsInvalidOrSiblingNodeWithSameNameMayExist]
						echo( Str.Format( 'Could not create "%1". %2', nodeinfo.name, errString ) )
						errMsg = Str.Format( [RECMAN_ERRORS.CouldNotCreate12], nodeinfo.name, errString )
						
						ok = FALSE
					end // if..else
					
				else
					ok = FALSE
					errMsg = status.errMsg		
				end
			end // if
		
			if ( ! ok )
				retVal.ok = FALSE
				retVal.errMsg = errMsg
			end
				
				
			return retVal
		
		end

end
