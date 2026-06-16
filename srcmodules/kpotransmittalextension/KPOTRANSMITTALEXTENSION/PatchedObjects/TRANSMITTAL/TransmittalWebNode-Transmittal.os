package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public object #'TransmittalWebNode-Transmittal'# inherits TRANSMITTAL::TransmittalWebNode::Transmittal

	override	Boolean	fEnabled = TRUE
				
	override script Action-Respond
	
			
		/*
		 * Generates the transmittal response page.
		 * 
		 * @param {Dynamic} parm
		 */
		
		function Void Respond(\
			Dynamic		parm )
			
			Dynamic		checkVal
			Dynamic		dbResult
			Dynamic		status
			Assoc		guiComponents
			Object		pageManager
			String		query
			RecArray	history
			Record		rec
			List		docNodes
			RecArray	documents
			Integer		i
			String		displayVersion
			String		verType
			DAPINODE	original
			Object		llnode
			String		sortCols
			Integer		name
			Integer		mime
			Dynamic		srt
			Object		documentType
			Record		nodeRec
			DAPIVERSION	version
			DAPINODE	folder
			
			Boolean		ok			= TRUE
			Record		request		= parm.request
			Assoc		response	= parm.response
			Assoc		err			= response.error
			DAPINODE	node		= request.node
			Object		prgCtx		= request.prgCtx
			Object		dapiCtx		= prgCtx.DSession()
			Object		dbConnect	= prgCtx.fDbConnect
			Object		uapiCtx		= prgCtx.USession()
			Object		cmd			= .Cmd( "Respond" )
			
		
			//	Set the error prefix.
			err.prefix = .fErrorPrefixRespond
			
			//
			// In order to see the transmittal responses, you must have See Contents permission
			// on the Transmittal.
			//	
			if ( !( $LLIAPI.NodeUtil.CheckPermissions( node, { $PSeeContents } ) ) )
		
				err.message = "No permission to see the transmittal responses."
				
			end
			
			if ( IsUndefined( err.message ) )
				//TL if recipId is string
				request.recipId = Str.ValueToString(request.recipId)
				request.recipId = Str.StringToInteger(request.recipId)
				// CheckRespond will tell us if the user is permitted to add a response.
				response.data.modifyable = 
					$LLIAPI.LLNodeSubsystem.GetItem( node.pSubType ).CheckRespond( node, request.recipId ).ok
				//TL additional check by assignments
				if !response.data.modifyable && IsFeature(request, 'taskId')
					status = CAPI.Exec(dbConnect.fConnection, 'SELECT * FROM Assignees WHERE DataID = :A1', request.taskId)
					for rec in status
						if rec.AssignedTo == dapiCtx.fUserId
							response.data.modifyable = true
						end
					end
				end

				//  Get information about this recipient to display in the response window.
				checkVal = .LLNode().GetRecipient( node, request.recipId )
				
				if ( ._IsNotError( dbConnect, checkVal, err ) )
				
					response.data.recipient = checkVal.recipient
					
					if ( IsDefined( response.data.recipient.lluserid ) && response.data.recipient.lluserid != 0 )
					
						status = UAPI.GetByID( uapiCtx.fSession, response.data.recipient.lluserid ) 
						
						if ( ._IsNotError( dbConnect, status, err ) )
						
							response.data.recipient.llusername = status[ 1 ].Name
							
						end
						
					end
					
				end
				
			end
			
			// Get the list of documents in this transmittal to display on the Document select list.
			
			if ( IsUndefined( err.message ) )
		
				documents = RecArray.Create( { "DataID", "Name", "DisplayVersion", "Type" } )
				
				checkVal = .LLNode().GetDocuments( node )
				
				if ( ._IsNotError( dbConnect, checkVal, err ) )
				
					docNodes = checkVal.documents
		
					for i = 1 to Length( docNodes )
					
						displayVersion = ""
						
						if ( IsDefined( docNodes[ i ].pExAtt1 ) )
						
							verType = docNodes[ i ].pExAtt1 
							
						else
						
							verType = ""
							
						end
						
						status = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, docNodes[ i ].pOriginalID ) 
						
						if ( IsError( status ) )
						
							continue
							
						end
						
						original = status
						
						if ( !( $LLIAPI.NodeUtil.CheckPermissions( original, { $PSee } ) ) )
						
							continue
							
						end
						
						documentType = $TRANSMITTAL.DocumentTypeSubsystem.GetItemBySubType( original.pSubType )
						
						checkVal = documentType.GetDisplayVersion( original, docNodes[ i ] )
						
						if ( checkVal.ok == TRUE )
						
							displayVersion = checkVal.displayVersion 
						
						else
						
							continue
												
						end
						
						RecArray.AddRecord( documents, { docNodes[ i ].pID, original.pName, displayVersion, verType } )
						
					end
		
				end
				
			end
			
			if ( IsUndefined( err.message ) )
		
						query = "SELECT * FROM trans_recip_response WHERE trans_id=:A1" // " AND recipient_id=:A2"
						dbResult = CAPI.Exec( dbConnect.fConnection, query, node.pID) //, response.data.recipient.recipient_id )
				
				if ( ._IsNotError( dbConnect, dbResult, err ) )
				
					history = $KPOTRANSMITTALEXTENSION.Utils.CheckCommens(prgCtx, dbResult)
					//history = dbResult
					
				end
				
			end
			
			if ( IsUndefined( err.message ) )
		
				RecArray.AddField( history, { 'DisplayVersion', 'DocNode', 'DocNodeRec', 'OriginalNode', 'OriginalNodeRec', 'OriginalName', 'OriginalSubType', 'OriginalMimeType', 'AttachmentNodeRec', 'Visible' } )
				
				for rec in history
				
					if ( IsDefined( rec.attachment_id ) && rec.attachment_id > 0 )
					
						status = DAPI.GetNodeByID( dapiCtx.fSession, rec.attachment_id )
						
						if ( ._IsNotError( dbConnect, status, err ) )
						
							rec.AttachmentNodeRec = $WebNode.WebNodeUtils.NodeToWebNode( status ) 
						
						else
							
							break
							
						end
						
					else
					
						rec.AttachmentNodeRec = Undefined
						
					end
					
					// The document_id is actually a generation
					
					if ( IsDefined( rec.document_id ) && rec.document_id > 0 )
					
						status = DAPI.GetNodeByID( dapiCtx.fSession, rec.document_id )
						
						if ( ._IsNotError( dbConnect, status, err ) )
						
							rec.DocNode = status
							rec.DocNodeRec = $WEBNODE.WebNodeUtils.NodeToWebNode( rec.DocNode ) 
							
							status = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, rec.DocNode.pOriginalID )
							
							if ( ._IsNotError( dbConnect, status, err ) ) 
							
								original = status
								rec.OriginalSubType = original.pSubType
								
								documentType = $TRANSMITTAL.DocumentTypeSubsystem.GetItemBySubType( original.pSubType )
								checkVal = documentType.GetDisplayVersion( original, rec.DocNode )
								
								if ( checkVal.OK == TRUE )
								
									rec.DisplayVersion = checkVal.DisplayVersion
									
								end
								
								if ( $WEBNODE.WebNodes.GetItem( original.pSubType ).Versioned() == TRUE )
								
									status = DAPI.GetVersion( original, rec.DocNodeRec.VersionNum )
									
									if ( IsDefined( rec.DocNodeRec.ExAtt1 ) && Length( rec.DocNodeRec.ExAtt1 ) > 0 )
									
										status = DAPI.GetRendition( version, rec.DocNodeRec.ExAtt1 )
										
									end
									
									if ( IsNotError( status ) )
									
										version = status
										rec.OriginalNodeRec = $WEBNODE.WebNodeUtils.NodeToWebNode( original, version )
										
									else
									
										rec.OriginalNodeRec = $WEBNODE.WebNodeUtils.NodeToWebNode( original )
										
									end
									
								else
								
									rec.OriginalNodeRec = $WEBNODE.WebNodeUtils.NodeToWebNode( original )
									
								end
								
								rec.Visible = $LLIAPI.NodeUtil.CheckPermissions( original, { $PSee } )
								
								rec.OriginalName = rec.OriginalNodeRec.Name
								rec.OriginalMimeType = rec.OriginalNodeRec.MimeType						
								rec.OriginalNode = original
								
							else
		
								break
								
							end
							
							llnode = $LLIAPI.LLNodeSubsystem.GetItem( rec.OriginalNode.pSubType ) 
		
						else
		
							break
							
						end
						
					else
					
						rec.DisplayVersion = Undefined
						rec.DocNode = Undefined
						rec.DocNodeRec = Undefined
						rec.OriginalNodeRec = Undefined
						rec.OriginalNodeRec = Undefined
						rec.OriginalName = Undefined
						rec.OriginalMimeType = Undefined
						rec.Visible = TRUE
						
					end
					
				end
				
			end
		
			// Get the folder which response attachments will be stored in.  This is needed in order
			// to create a response.  This is only needed if the user is permitted to respond to the
			// transmittal.
			
			if ( IsUndefined( err.message ) )
		
				response.data.folderID = 0
						
				checkVal = .LLNode().CheckRespond( node, request.recipID )
				
				if ( checkVal.ok == TRUE ) 
				
					checkVal = .LLNode().GetRecipientResponseFolders( node, { request.recipID } )
		
					if ( ._IsNotError( dbConnect, checkVal, response.error ) )	
					
						response.data.folderID = checkVal.nodes[ 1 ].pID
		
					end
			
				end
				
			end
		
			if ( IsUndefined( err.message ) )
			
				sortCols = request.sort
				name = RecArray.IsColumn( history, 'OriginalName' )
				mime = RecArray.IsColumn( history, 'OriginalMimeType' )
				
				// parse the sort options
				
				switch Str.Upper( sortCols )
				
					case 'SUBTYPE'
					
						if mime != 0
						
							srt = { RecArray.IsColumn( history, 'OriginalSubType' ), mime, name }
							
						else
						
							srt = { RecArray.IsColumn( history, 'OriginalSubType' ), name }
							
						end
						
					end
					
					case '-SUBTYPE'
					
						if mime != 0
						
							srt = { -RecArray.IsColumn( history, 'OriginalSubType' ), -mime, name }
							
						else
						
							srt = { -RecArray.IsColumn( history, 'OriginalSubType' ), name }
							
						end
						
					end
					
					case 'NAME'
					
						srt = { name }
						
					end
					
					case '-NAME'
					
						srt = { -name }
						
					end
					
					case 'RESPONSEDATE'
					
						srt = { RecArray.IsColumn( history, 'receipt_time' ), name }
						
					end
					
					case '-RESPONSEDATE'
					
						srt = { -RecArray.IsColumn( history, 'receipt_time' ), name }
						
					end
					
					default
					
						srt = { name }
						
					end
					
				end
				
				// perform the sort
				RecArray.Sort( history, srt, TRUE )
				
				// create the sort urls
				
				response.data.sortURLSubType = Str.Format( "%1?func=ll&objAction=respond&objId=%2&recipId=%3&sort=%4", \
															request.SCRIPT_NAME, \
															request.objId, \
															request.recipId, \
															Str.Cmpi( sortCols, 'SUBTYPE' ) ? 'subtype' : '-subtype'  )
		
				response.data.sortURLName = Str.Format( "%1?func=ll&objAction=respond&objId=%2&recipId=%3&sort=%4", \
															request.SCRIPT_NAME, \
															request.objId, \
															request.recipId, \
															Str.Cmpi( sortCols, 'NAME' ) ? 'name' : '-name'  )
		
				response.data.sortURLResponseDate = Str.Format( "%1?func=ll&objAction=respond&objId=%2&recipId=%3&sort=%4", \
															request.SCRIPT_NAME, \
															request.objId, \
															request.recipId, \
															Str.Cmpi( sortCols, 'RESPONSEDATE' ) ? 'responsedate' : '-responsedate'  )		


				//TL Get task data
				if IsFeature(request, 'taskId')
					DAPINODE Task = DAPI.GetNodeByID(dapiCtx.fSession, Str.StringToInteger(request.taskId))
					if (!IsError(Task))
						response.data.task = Task
					end
				end
		
					
				response.data.documents = documents			
				response.data.history = history
				response.data.trans = node
			
				//	Set the WebScript to execute.
				guiComponents = request.GUIComponents
				
				guiComponents.title.SetTitle1( [TRANSMITTAL_HTMLLABEL.TransmittalResponses_] )
				guiComponents.title.SetTitle2( node.pName )
				guiComponents.title.SetUserNameDisplay( FALSE )
				guiComponents.title.SetBGImage( .Module().SupportPrefix() + "transmittalheader.gif" )
				guiComponents.title.SetPictogram(  .Module().SupportPrefix() + '16transmittal_large.gif' )
				guiComponents.title.SetPictogramAlt(  ( IsUndefined( request.title ) ) ? [TRANSMITTAL_HTMLLABEL.TransmittalResponses] : request.title )
				guiComponents.title.SetChickletClickable( false )
			
				guiComponents.livelink.SetContentHTMLFile( '', .HTMLFile( 'Respond', .fHTMLRespond ) )
		
				guiComponents.Search.SetIsEnabled( FALSE )
				guiComponents.Menu.SetIsEnabled( FALSE )
				
				pageManager = request.pageManager
				pageManager.SetContentComponents( { guiComponents.livelink } )
				pageManager.SetTitleString( Str.Format( [TRANSMITTAL_HTMLLABEL.TransmittalResponses1], node.pName ) )
				
				response.data.guiComponents = guiComponents
				response.data.pageManager = pageManager
					
			end	
			
		end	
	
	endscript

	override script Action-Respond2
				
		function void Respond2(\
			Dynamic		parm )
			
			Dynamic		checkVal
			Assoc		respondInfo
			Assoc		addVerInfo
			Integer		cacheID
			DAPINODE	folder
			
			Record		request		= parm.request
			Assoc		response	= parm.response
			DAPINODE	node		= request.node
			Object		prgCtx		= request.prgCtx
			Object		dbConnect	= prgCtx.fDbConnect
			Dynamic 	retValue, generationID, result, status
			Object		webNode		= $WebNode.WebNodes.GetItem( $TypeDocument )
			Object		llnode			= $LLIAPI.LLNodeSubsystem.GetItem( request.node.pSubType )
			
			//	Set the error prefix.
			
			response.error.prefix = .fErrorPrefixRespond2
		
			// If an attachment was added, respond2 is performed, the information is cached, then 
			// the document is created and the request is redirected back to respond2 which loads
			// the cached data and then saves the response
			
			if ( IsDefined( request.cacheId ) )
				
				checkVal = $LLIAPI.CacheUtil.Load( prgCtx, request.cacheId )
				
				if ( ._IsNotError( dbConnect, checkVal, response.error ) )	
				
					respondInfo.response = checkVal.objectValue
								
				end
				
			else
			
				respondInfo.response	= request.comment
				
			end
			
			if ( IsUndefined( response.error.message ) )
			
				// If there is a versionFile in the request, we need to redirect to the document
				// create2 action which will create the node.  This is required in order to work
				// with Remote Cache.
				
				respondInfo.recipID = request.recipID
				
				//TL Changes for other needs
				/*
				if(request.docID == -1)
					prgCtx = $Transmittal.Utils.GetPrgCtx()
					result = llnode.GetMetadata( request.node )
					if ( ._IsNotError( parm.prgCtx.fDBConnect, result, response.error ) )							
						retValue = $Transmittal.Utils.AddFileToContentServer(prgCtx,request.versionFile,request.versionFile_filename,result.metadata.attach_folder_id,'')
						if(retValue != 0)
							generationID = $Transmittal.Utils.CreateGenerations(prgCtx, retValue, result.metadata.doc_folder_id)
							respondInfo.docID = generationID
						end
					end
				else
					respondInfo.docID = request.docID			
				end
				
				respondInfo.attachID = request.attachID
				respondInfo.ip = request.REMOTE_ADDR*/
				//start change
				respondInfo.docID = request.docID
		
				prgCtx = $Transmittal.Utils.GetPrgCtx()
				result = llnode.GetMetadata( request.node )
		
				if ( ._IsNotError( parm.prgCtx.fDBConnect, result, response.error ) )
		
					if IsFeature(request, 'versionFile_filename')
						List filepath = Str.Elements(request.versionFile_filename, '\')
						retValue = $Transmittal.Utils.AddFileToContentServer(
									  prgCtx,
									  request.versionFile,
									  filepath[Length(filepath)], 
									  result.metadata.attach_folder_id,
									  '' )
		
						if ( retValue != 0 )
		
							respondInfo.attachID = retValue
		
						end
					end
		
				end
			
				respondInfo.ip = request.REMOTE_ADDR
				//end change

				//TL additional data
				respondInfo.discipline = request.discipline
				respondInfo.commentOriginatorId = request.commentOriginatorId
				respondInfo.reference = request.reference
				
				
				respondInfo.taskId = request.taskId
				respondInfo.currentUserId = prgCtx.fUSession.fUserId
				respondInfo.dbConnect = dbConnect
		
				checkVal = .LLNode().NodeRespond( node, respondInfo )				
				if ( ._IsNotError( dbConnect, checkVal, response.error ) )			
						response.location = request.NextURL						
				end					
			end
			
			if ( IsDefined( request.cacheId ) )
			
				checkVal = $LLIAPI.CacheUtil.Delete( prgCtx, request.cacheId )
				
				if ( checkVal.ok == FALSE )				
					// Failure to delete from the cache isn't a major issue, but echo the error message				
					echo( 'Cache entry could not be deleted: ', checkVal.errMsg )				
				end
			end			
		end
			
	endscript

	override script Action-AddCoverSheet
	
			
		//  This function essentially does the following:
		//		If no cover sheet node exists, create it
		//		Allocate a new version for the cover sheet
		//		Start with the word template, extract to a temp file
		//		foreach document form
		//			insert the form fields using MergeForm() and a specified prefix
		//		foreach recipient form
		//			insert the form fields using MergeForm() and a specified prefix
		//		insert the form fields from the header using MergeForm()
		//
		//		stream the document to the caller to use Edit.Edit (presumes IE) where a set of macros
		//		will translate the custom fields written by MergeForm() into the document fields as needed
		
		function void AddCoverSheet(\
			Dynamic	parm )
			
			//------------------------
			//    preparing data
			//------------------------
		
			Dynamic		key
			Record		rec
			DAPINODE	transmittalVol
			Dynamic		status
			Record 		transData 
			Record		transListData
			Object		llnode
			DAPINODE	docNode
			DAPIVERSION	docVer
			RecArray	formList
			Record		thisForm
			Integer 	formId
			Assoc		fetchInfo
			Assoc		createInfo
			Assoc		addVerInfo
			DAPINODE 	coverNode
			String 		tmpPath
			String 		tmpFile
			String		fieldPrefix
			String		customField
			Dynamic		docGen
			Assoc 		recipient
			Dynamic 	attrData	// for ADN category	
			Assoc		result
			String		stmt
			List		attrset
			Assoc		defaultValues
			Assoc		valueAssoc
			DAPINode 	child
			DAPINode 	original
			String		query
			Date		dueDate
			Object		propertyWriter
			Dynamic		recipientID	
			Integer		index
			Dynamic		genid
			DAPINODE	gen
			Object		documentType
			DAPINODE	headerForm
			Assoc		mapping
			Assoc		formData
			Integer		i
			Integer		j
			Integer 	k
			Assoc		schema
			Assoc		attr
			DAPINODE	folderNode
			DAPINODE	coverFolderNode
			Assoc 		projectDetails
			String 		projectName
		
			Assoc		response	= parm.response
			Record		request		= parm.request
			Assoc		err			= response.error
			Object 		prgCtx		= parm.prgCtx
			Object		dapiCtx		= prgCtx.DSession()
			Integer 	objId		= request.objId
			DAPINODE 	transmittal	= request.node
			Object		dbConnect	= prgCtx.fDbConnect
			CAPICONNECT capiConn	= prgCtx.fDBConnect.fConnection
			String 		coverName	= "" 
			Boolean		ok			= TRUE
			Date		now			= dbConnect.Now()
			String 		nextUrl
			Dynamic		csparentid,delivery_method
			String renamed
			$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: start, nodeid: %1",transmittal.pID))
	
			//	Set the error prefix.
			err.prefix = .fErrorPrefixAddCoverSheet
	
			// Get the transmittal metadata	
			if ( ok )
				status = .LLNode().GetMetadata( transmittal )
				if ( ._IsNotError( dbConnect, status, err ) )
					transData = status.metadata
				else
				ok = FALSE
				end 
			end

			// Get the transmittal list metadata	
			if ( ok )
				status = .LLNode().GetTransmittalList( transmittal )
				if ( ._IsNotError( dbConnect, status, err ) )
					status = $LLIAPI.LLNodeSubsystem.GetItem( status.TransmittalList.pSubType ).GetMetadata( status.TransmittalList )
					if ( ._IsNotError( dbConnect, status, err ) )
						transListData = status.metadata
					else
						ok = FALSE
					end
				else
					ok = FALSE
				end
			end
	
			// Get the cover sheet template ID
			if ( ok )
				if ( IsDefined( transListData.coversheet_id ) && Type( transListData.coversheet_id ) == IntegerType && transListData.coversheet_id > 0 )
					status = DAPI.GetNodeByID( dapiCtx.fSession, transListData.coversheet_id )
					if ( ._IsNotError( dbConnect, status, err ) )
						docNode = status
					else
						ok = FALSE
					end
				else
					ok = false
					response.error.message = [TRANSMITTAL_ERRMSG.NoCoverSheetIDDefined]
				end 
			end	
	
			// Get the existing cover sheet ID.
			if ( ok && IsDefined( transData.coversheet_id ) && transData.coversheet_id > 0 )
				status = DAPI.GetNodeByID( dapiCtx.fSession, transData.coversheet_id )
				if ( ._IsNotError( dbConnect, status, err ) )
					coverNode = status
				else
					ok = FALSE
				end
			end

			/////////////////////////////////////////////////////////////
			// Can't send a transmittal without any documents
			/////////////////////////////////////////////////////////////
			if ( ok )
				status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND SubType=:A2", { transData.doc_folder_id, $TypeGeneration } )
				if ( ._IsNotError( dbConnect, status, err ) )
					if ( Length( status.Contents ) == 0 )
						ok = FALSE
						response.error.message = [TRANSMITTAL_ERRMSG.TransmittalMustContainDocs]
					end
				else
						ok = FALSE
				end
			end	
	
			/////////////////////////////////////////////////////////////
			// Can't send a transmittal without any recipients
			/////////////////////////////////////////////////////////////
			if ( ok )	
				status = .LLNode().GetRecipients(transmittal)
					if ( ._IsNotError( dbConnect, status, err ) )
						if ( Length( status.recipients ) == 0 )
							ok = FALSE
						response.error.message = [TRANSMITTAL_ERRMSG.TransmittalMustContainRecips]
						end
					else
					ok = FALSE
					end
			end
		
			/////////////////////////////////////////////////////////////
			// Apply the ADN category to the transmittal
			/////////////////////////////////////////////////////////////
			if ( ok && \
			//transData.status == $TransmittalStatusDraft && \
			$ADN && \
			IsDefined( transListData.adn_category_id ) && \
			transListData.adn_category_id != 0 )
	
				$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: apply adn cat to transmittal start, nodeid: %1",transmittal.pID))
				
				// Get the header form DAPINODE	
				status = .LLNode().GetHeaderForm( request.node )
				if ( ._IsNotError( dbConnect, status, err ) )
					headerForm = status.form
				else
					ok = FALSE
				end
			
				// Get the header form data assoc
				if ( ok )
					status = $Transmittal.Utils.GetFormData( headerForm )
					if ( ._IsNotError( dbConnect, status, err ) )
						formData = status.FormData
					else
						ok = FALSE
					end
				end	
		
				// Get the transmittal categories.
				if ( ok )		
					attrData = $LLIAPI.AttrData.New( prgCtx, transmittal.pID, transmittal.pVersionNum ) // current version
					status = attrData.DBGet()
					if ( !._IsNotError( dbConnect, status, err ) )
						ok = FALSE
					end
				end
				
				// Apply the category to the transmittal node, if it isn't already there.
				if ( ok )
					attrSet = {}
					for key in Assoc.Keys( attrData.fData )
						if ( key[ 1 ] == transListData.adn_category_id )
							attrSet = key
							break
						end
					end
					
					if ( Length( attrSet ) == 0 )
						status = attrData.AttrGroupAdd( transListData.adn_category_id )
						if ( ._IsNotError( dbConnect, status, err ) )
							attrSet = status.attrSet
						else
							ok = FALSE
						end
					end
					schema = attrData.fDefinitions.( attrSet )
				end
		
		
				// Map data from header form to ADN category
				if ( ok && IsDefined( transListData.adn_mapping ) )
					status = $Transmittal.Utils.FormDataToCategory( prgCtx, formData, attrData, attrSet, schema, schema.ValueTemplate, transListData.adn_mapping )
					if ( !._IsNotError( dbConnect, status, err ) )
						ok = FALSE
					end
				end
			
				// Use the supplied Utility function to rename the transmittal	
				if ( ok )
					attr = UNDEFINED
		
					// It is possible to put a different auto-name category
					// onto the Transmittal List and not use that one to
					// number the transmittal.
					if ( IsDefined( transListData.adn_category_id ) )
						for key in Assoc.Keys( attrData.fDefinitions )
							if ( key == attrSet )
								continue
							end
							
							for i = 1 to Length( attrData.fDefinitions.( key ).Children )
								if ( $AttrTypeSet == attrData.fDefinitions.( key ).Children[ i ].Type )
									for j = 1 to Length( attrData.fDefinitions.( key ).Children[ i ].Children )
										if ( $AttrTypeADNID == attrData.fDefinitions.( key ).Children[ i ].Children[ j ].Type )
											attrData.fDefinitions.( key ).Children[ i ].Children[ j ].ResetNameTag = FALSE
											attrData.fDefinitions.( key ).Children[ i ].Children[ j ].AutoGenerate = FALSE
											attrData.fDefinitions.( key ).Children[ i ].Children[ j ].NewObjectName = FALSE
										end
									end
								elseif ( $AttrTypeADNID == attrData.fDefinitions.( key ).Children[ i ].Type )
									attrData.fDefinitions.( key ).Children[ i ].ResetNameTag = FALSE
									attrData.fDefinitions.( key ).Children[ i ].AutoGenerate = FALSE
									attrData.fDefinitions.( key ).Children[ i ].NewObjectName = UNDEFINED
								end
							end
						end
					end
					
					if ( IsDefined( transListData.adn_autoname_attr_id ) )
						for i = 1 to Length( schema.Children )
							if ( $AttrTypeSet == schema.Children[ i ].Type )
								for j = 1 to Length( schema.Children[ i ].Children )
									attr = schema.Children[ i ].Children[ j ]
									if ( transListData.adn_autoname_attr_id == attr.ID )
										attr.ResetNameTag = TRUE
										attr.AutoGenerate = TRUE
										attr.NewObjectName = '<ADN />'
									end
								end
							else
								attr = schema.Children[ i ]
								if ( transListData.adn_autoname_attr_id == attr.ID )
									attr.ResetNameTag = TRUE
									attr.AutoGenerate = TRUE
									attr.NewObjectName = '<ADN />'
								end
							end
						end
					end
					
					if (transData.status == $TransmittalStatusDraft)
						status = .LLNode().UpdateDocumentID( \
							prgCtx, \
							transmittal.pID, \
							transmittal.pSubType, \
							transmittal.pVersionNum, \
							attrData.fDefinitions, \
							attrData.fData, \
							FALSE, \
							TRUE, \
							TRUE, \
							TRUE )
							
						attrData.DBPut()
					end
					if ( ._IsNotError( dbConnect, status, err ) )
						// Update the transmittal object with new data
						DAPI.RefreshNode(transmittal)
					else
						ok = FALSE
					end	
				end
				$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: apply adn cat to transmittal finish, nodeid: %1",transmittal.pID))
				
			end
	
			if( ok )  // HTML cover sheet code starts here. 
			            // If docNode Type is WebReport , then just set response.location to execute the webreport.
				    // Set nexturl to the new webnode action that just updates the table with the coversheetid.
				    
				if ( docNode.pSubType == 30303 )
					
					if ( IsDefined( coverNode ) )
						csparentid = coverNode.pParentID
					else
						// Get the transmittal volume
						status = .LLNode().NodeAssociatedVolumeGet( transmittal )
						if ( ._IsNotError( dbConnect, status, err ) )
							transmittalVol = status.Volume
							//ignore Object permissions on folder
							prgCtx = $Transmittal.Utils.GetPrgCtx()
							transmittalVol = DAPI.GetNodeByID( prgCtx.fDSession.fSession, transmittalVol.pID )				
							//first check if coversheet folder is already added 
							status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND Name=:A2", { -transmittal.pId, 'Cover Sheets' } )
							if ( IsNotError( status) && Length( status.Contents ) == 1 )
								csparentid = status.Contents[1].DataId
							else
								status = $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder ).NodeAlloc( transmittalVol, 'Cover Sheets' )
								if ( ._IsNotError( dbConnect, status, err ) )
									folderNode = status.Node
									status = $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder ).NodeCreate( folderNode, transmittalVol )
									if ( ._IsNotError( dbConnect, status, err ) )
										csparentid = folderNode.pID
									else
										ok = False
									end
								else
									ok = FALSE
								end
							end
						else
							ok = FALSE
						end
					end
					if !IsDefined(transData.due_date)
						dueDate = now
						if ( IsDefined( transListData.duration ) && transListData.duration > 0 )
							dueDate = Date.DateInteger( now, Date.DateInteger( now ) + transListData.duration )
						end
						query = "UPDATE trans_data SET due_date=:A1 WHERE trans_id=:A2"
						status = CAPI.Exec( dbConnect.fConnection, query, dueDate, objId )
					end
					if( ok )
						Boolean callSendTrans = false
						if (Length( request.sendTrans ) > 0)
							callSendTrans = true
						end
						String	extraParams = Str.Format('docfolderid=%1&attfolderid=%2&headfolderid=%3&recipfolderid=%4&', \
											 transData.doc_folder_id, transData.attach_folder_id, transData.header_folder_id,transData.recip_folder_id)
						if(callSendTrans)
							nextUrl = Str.Format( request.script_Name + '?func=ll&sendTrans=true&objAction=wrtrans&objid=%1&csparentid=%2',transmittal.pID, csparentid)
						else
							nextUrl = Str.Format( request.script_Name + '?func=ll&objAction=wrtrans&objid=%1&csparentid=%2',transmittal.pID, csparentid)
						end
						
						String transName = transmittal.pNAME
						
						// Tray get correct transmittal name from MetaData if it exist.
						Integer transmittalNumberAttributeID = -1
						for i = 1 to Length( attrData.fDefinitions.( attrSet ).Children )
							if ( $AttrTypeADNID == attrData.fDefinitions.( attrSet ).Children[ i ].Type )
								
								transmittalNumberAttributeID = attrData.fDefinitions.( attrSet ).Children[ i ].ID
								transName = attrData.fData.(attrSet).Values[1].(transmittalNumberAttributeID).Values[1]
							end
						end
						//
						
						response.Location = Str.Format( '%1?func=ll&objid=%2&objaction=runreport&csparentid=%3&transid=%4&transname=%5&%6nexturl=%7',\
													   request.SCRIPT_NAME,docNode.pID,csparentid,transmittal.pID,Web.Escape(transName),extraParams,Web.Escape(nextUrl) )
						
					else
						response.error.message = " Error Adding Coversheet "
					end
				else
				
					if ( ok )
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: fetch coversheet start, nodeid: %1",transmittal.pID))
						DAPIVersion srcVersion = DAPI.GetVersion( docNode, docNode.pVERSIONNUM)
						String extension = srcVersion.pFileType
						coverName = Str.Format( [TRANSMITTAL_HTMLLABEL.CoverSheetName]+"."+extension, transmittal.pNAME ) 				
						llnode = $LLIAPI.LLNodeSubsystem.GetItem( docNode.pSubType )			
						tmpfile = $Transmittal.Utils.GetDocTempFile( prgCtx, coverName )
						fetchInfo.FilePath = tmpfile
						status = llnode.NodeFetchVersion( docNode, UNDEFINED, fetchInfo )
						
						if ( ._IsNotError( dbConnect, status, err ) )
							docVer = status.Version
						else
							ok = FALSE
						end
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: fetch coversheet finish, nodeid: %1",transmittal.pID))
					end
										
					if ( ok )
						propertyWriter = $Transmittal.PropertyWriter.New()
						status = propertyWriter.Open( tmpFile )
						if ( !._IsNotError( dbConnect, status, err ) )
							ok = FALSE
						end 
					end
		
					// We have multiple forms we need to inject into the document.  The fields in these
					// will be prefixed with their type (doc_x_ , recip_x_ , header_ ) The '.' is included
					//
					// !!! NOTE:  At present we're not actually looking at the result of MergeForm(), neither
					// was the code this was originally taken from.
					if ( ok )
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer doc lvl start, nodeid: %1",transmittal.pID))
						// Insert the name of the transmittal
						propertyWriter.InsertWordProperty( "Transmittal_Name", transmittal.pName, '', '' )
						propertyWriter.InsertWordProperty( "Transmittal_Comments", transData.Comments, '', '' )
						
						//TL add Name of current User
						Dynamic user = UAPI.GetByID(prgCtx.fUSession.fSession, prgCtx.fUSession.fUserID)
						String userName = (IsDefined(user[1].FirstName) ? user[1].FirstName : 'N/A') + ' ' + (IsDefined(user[1].LastName) ? user[1].LastName : 'N/A')
						propertyWriter.InsertWordProperty( "Transmittal_Sender", userName, '', '' ) 
		
						//Setting project name into cover sheet
						if IsDefined( $CRT ) && IsFeature( transData, 'project_id' ) && IsDefined( transData.project_id )
							projectDetails = $CRT.RestUtils.GetProjectName( prgCtx, transData.project_id )
							if projectDetails.OK
								projectName = projectDetails.projectName
							end
						end				
						propertyWriter.InsertWordProperty( "TRANSMITTAL_PROJECT", projectName, '', '' )
						
						if IsDefined(transData.due_date)
							propertyWriter.InsertWordProperty( "Transmittal_Due_Date", transData.due_date, '', '' )
						else
							dueDate = now
							if ( IsDefined( transListData.duration ) && transListData.duration > 0 )
								dueDate = Date.DateInteger( now, Date.DateInteger( now ) + transListData.duration )
							end
							query = "UPDATE trans_data SET due_date=:A1 WHERE trans_id=:A2"
							status = CAPI.Exec( dbConnect.fConnection, query, dueDate, objId )
							propertyWriter.InsertWordProperty( "Transmittal_Due_Date", dueDate, '', '' )
						end
		
						// --------  process document forms
						status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND SubType=:A2", { transData.doc_folder_id, $TypeForm } )
						
						if ( ._IsNotError( dbConnect, status, err ) )
							formList = status.Contents
							
							RecArray.AddField( formList, { "OriginalDisplayVersion", "OriginalName" } )
							Assoc transDocuments	
							$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer doc lvl start, nodeid: %1",docNode.pID))
							for rec in formList
								genID = Str.StringToValue( rec.ExAtt1 )  // ExAtt1 is the ID of the generation
								status = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, genID )
								if ( IsError( status ) )
									continue
								end
								gen = status
								
								status = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, gen.pOriginalID )
								if ( IsError( status ) )
									continue
								end
								original = status
												
								documentType = $Transmittal.DocumentTypeSubsystem.GetItemBySubType( original.pSubType )
								status = documentType.GetDisplayVersion( original, gen )
								if ( status.OK )
									rec.OriginalDisplayVersion = status.DisplayVersion
									rec.OriginalName = original.pName
								end
								if ( IsDefined( $CADMAN ) )					
									transDocuments.( rec.OriginalName ) = ""
								end	
							end
							
							formList = RecArray.Sort( formList, "OriginalName" ) 
							
							propertyWriter.InsertWordProperty( "Document_Count", length(formList), '', '')
													
							// Process the document forms.  There's one form for each document
							index = 1
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer doc form specific start, nodeid: %1",transmittal.pID))
							String attributename			
							String rename_category_name								
							String	rename_category_attribute						
							String	rename_category_seperator
							Dynamic dbsession  = prgCtx.fDBConnect.fConnection
							RecArray	userInfo	= UNDEFINED
							Object		uSession	= prgCtx.USession()
							
							for rec in formList					
				
								fieldPrefix = Str.Format( "Document_%1_form_", index )
								status = propertyWriter.MergeForm( prgCtx, rec.DataID, tmpFile, fieldPrefix )											
								if ( !._IsNotError( dbConnect, status, err ) )						
									ok = FALSE
									break							
								end
								
								customField = Str.Format( "Document_%1_Version", index )
								propertyWriter.InsertWordProperty( customField , rec.OriginalDisplayVersion, '', '')
						
		//						customField = Str.Format( "Document_%1_Name", index )
		//						propertyWriter.InsertWordProperty( customField , rec.OriginalName, '', '')	
		
								////////////////////////////////////////////////////////
								//	inserting rename document name in coversheet
								////////////////////////////////////////////////////////
								
								String rec_name = rec.Name		
								List rname =Str.Elements(rec_name,'_')						
								Integer genid = STR.StringToValue( rname[1])
								original = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID,genid)								   
								String query_listid ="select ParentID from DTree where DataID =:A1"													
								dbsession  = prgCtx.fDBConnect.fConnection									
								Recarray result_tid = CAPI.Exec(dbsession,query_listid,transData.trans_id)						
								INTEGER Trans_list_id = result_tid[1].ParentID						
								INTEGER recat_i
								String query_cat_name ="select renamecategory,renameattribute,seperator from trans_list_data where trans_list_id =:A1"
								Recarray result_cat_name = CAPI.Exec(dbsession,query_cat_name,Trans_list_id)
								if ( IsError( result_cat_name ) )
								
								else						
									 rename_category_name=result_cat_name[1].renamecategory					
									 rename_category_attribute = result_cat_name[1].renameattribute
									 rename_category_seperator = result_cat_name[1].seperator				
								end // if
									List renameCategories  = Str.Elements(rename_category_name, '|')
									List renameAttributes  = Str.Elements(rename_category_attribute, '|')
									List seperator  = Str.Elements(rename_category_seperator, '|')
									Integer cat
									renamed=''
									for cat = 1 to Length(renameCategories)
										
										Assoc rcatid = $Transmittal.Utils.GetCategoryID( prgCtx, renameCategories[cat] )							
										INTEGER CATEGORYID =rcatid.categoryID						
										
										String cat_query ="select CatName from CatRegionMap where CatID=:A1"					
									
										Recarray result_cat = CAPI.Exec(dbsession,cat_query,CATEGORYID)
										
										String category_r_name =result_cat[1].CatName
										 // document categories in result
										Assoc result = $Transmittal.Utils.GetCategoryData( prgCtx, original.pID )
										Dynamic key
										Integer i;
										Integer j;
										Integer a;	
										String tmpVal
										Assoc valueTemplate
										Boolean flag = FALSE;
										INTEGER  count=1;
										// loop through document categories						
										for key in Assoc.keys(result.attrData.fData)
											String query ="select Name from DTree where DataID =:A1"
											Recarray result1 = CAPI.Exec(dbsession,query,key[1])	
											for j=1 to Length ( result1) 				 
												if(result1[1].Name == category_r_name)	
													tmpVal = ''
													// Get Value template from result data of category
													valueTemplate =  result.attrData.fData.{key[1],key[2]}.Values[1]		
													 DAPINODE Catnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, key[1])
													 Dynamic  attributes =  $Transmittal.Utils.LoadCatAttributes( prgCtx, Catnode )						 
													 for a=1 to   length(attributes.Attributes.Content.RootSet.Children)	        
														attributename =  attributes.Attributes.Content.RootSet.Children[ a ].DisplayName             
														if(attributename == renameAttributes[cat])	
															INTEGER attribute_id =attributes.Attributes.Content.RootSet.Children[ a ].ID
															// Check for attribute is User field
															if( IsFeature( valueTemplate, attribute_id ) && IsDefined( valueTemplate.( attribute_id ).Values[1] ) )
		
																if ( attributes.Attributes.Content.RootSet.Children[ a ].Type == 14 )
																	userInfo = UAPI.GetUserByID(
																	uSession.fSession,
																		valueTemplate.( attribute_id ).Values[1] )
																	tmpVal = userInfo[1].Name
																else
																	tmpVal = Str.String( valueTemplate.( attribute_id ).Values[1] )
																end
															end
															
															if IsDefined(tmpVal)
																if IsDefined(seperator) AND Length(seperator) >= cat AND seperator[cat] !=''	  
																	renamed  +=tmpVal+seperator[cat]
																else
																	renamed  +=tmpVal
																end
															end
														end
													 end
												end	
											end
										end					
									end						
								if renamed!='' && Length(renamed)>0
									customField = Str.Format( "Document_%1_Name", index )
									propertyWriter.InsertWordProperty( customField , renamed, '', '')
								else
									customField = Str.Format( "Document_%1_Name", index )
									propertyWriter.InsertWordProperty( customField , rec.OriginalName, '', '')
								end
								
														
								// Getting list of sub documents to update in the cover sheet
								Dynamic Status1
								Dynamic release
								List documents
								List documents1
								Dynamic	doc	
								String docNames = ''
								String seperatr = ''				
								String docCount = ''
								String where
								if original.pSubType == 136
									String sqlStr = "Select D.DataID, D.Name,dt.Major,dt.Minor from DTree t, DTree dt,DTree D Where dt.OriginDataID= D.DataID AND dt.DataID=t.ExAtt1 AND t.DataID = :A1"
									Dynamic results = CAPI.Exec(prgCtx.fDbConnect.fConnection, sqlStr, rec.DataId)
									if IsNotError( results ) && Length( results ) > 0
										Status1 = $Transmittal.Utils.ReleaseGet( DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, results[1].DataID), results[1].Major, results[1].Minor )
										if ( Status1.OK )
											release = Status1.Release
											where = Str.Format( 'SubType=%1', $TypeCompoundDoc )
											documents = DAPI.ListSubNodes( release, where )
											if IsDefined( documents ) && IsNotError(documents)
												documents1 = DAPI.ListSubNodes( documents[1] )
												if IsDefined( documents1 ) && IsNotError(documents1)
													docCount = Str.ValueToString( Length( documents1 ) )
													for doc in documents1
														docNames = docNames + seperatr + doc.pName 
														seperatr = ","+ "    " 
													end
												end
											end
										end
									end
								end
								
								customField = Str.Format( "Document_%1_Number_of_internal_documents", index )
								propertyWriter.InsertWordProperty( customField , docCount, '', '')
								
								customField = Str.Format( "Document_%1_Internal_document_names", index )
								propertyWriter.InsertWordProperty( customField , docNames, '', '')
								
								// Getting the child documents
		
								if ( IsDefined( $CADMAN ) )
		
									if ( IsDefined( transListData.relationships ) && transListData.relationships != "" )
		
										RecArray	returtnVal	
		
										String		children	 = ""
		
										returtnVal = $Transmittal.Utils.GetChildDocuments(
														 prgCtx,
														 original.pName,
														 original.pID,
														 original.pVersionNum,
														 transListData.relationships )
										
										//Check if the parent doc is in ChildDocuments. If yes, remove
										// from the retuntnVal(i.e., Removing circular reference)
										for k=1 to Length(returtnVal)
											if(returtnVal[k].DataID == docNode.pID)
												RecArray.DropRecord(returtnVal,k)
												break
											end
										end
		
										if ( Length( returtnVal ) > 0 )
		
											for i = 1 to Length( returtnVal )
		
												if ( Assoc.IsKey( transDocuments, returtnVal[ i ].Name ) )
		
													if ( Length( children ) == 0 )
		
														children = returtnVal[ i ].Name
		
													else
		
														children += "," + "    " + returtnVal[ i ].Name
		
													end
		
												end
		
											end
		
										end
		
										customField = Str.Format( "Document_%1_Children", index )
										propertyWriter.InsertWordProperty( customField, children, '', '' )
		
									end
		
		
								end
								
								query = "select renditiontype from trans_list_data WHERE trans_list_id=:A1"
								status = CAPI.Exec( dbConnect.fConnection, query, transListData.trans_list_id )
								if ( IsNotError(status ) AND (Length(status) > 0) AND IsDefined( status[1].renditiontype ) AND status[1].renditiontype!="NULL")
									customField = Str.Format( "Rendition_%1_Type", index )
									propertyWriter.InsertWordProperty( customField , status[1].renditiontype, '', '')
								end
								index += 1
							end
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer doc form specific finish, nodeid: %1",transmittal.pID))
						else
							ok = FALSE
						end
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer doc lvl finish, nodeid: %1",docNode.pID))
					end
						
					if ( ok )			
						// -------- process header form(s)
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer hdr form start, nodeid: %1",transmittal.pID))
		
						index = 1
						status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND SubType=:A2", { transData.header_folder_id, $TypeForm } )
						
						if ( ._IsNotError( dbConnect, status, err ) )
							formList = status.Contents
							formId = formList[1].DataID
					
							fieldPrefix = Str.Format("Header_form_", index)
					
							status = propertyWriter.MergeForm(prgCtx, formId, tmpFile, fieldPrefix)
							
							if ( !._IsNotError( dbConnect, status, err ) )
								
								ok = FALSE
								
							end
							
						else
							ok = FALSE
						end
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer hdr form finish, nodeid: %1",transmittal.pID))
					end
					
					if ( ok )
						// -------- process recipient forms
						index = 1
						
						status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND SubType=:A2", { transData.recip_folder_id, $TypeForm } )
						
						if ( ._IsNotError( dbConnect, status, err ) )
							formList = status.Contents
		
							propertyWriter.InsertWordProperty( "Recipient_Count", length(formList), '', '')
							
							RecArray.AddField( formList, \
												{ \
													"role_key", \
													"role_name", \
													"first_name", \
													"last_name", \
													"middle_initial", \
													"email", \
													"organization", \
													"ack_type", \
													"delivery_method",\
													"full_name", \
													"is_primary" \
												} )
							
							$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer recip form specific start, nodeid: %1",transmittal.pID))
							for thisForm in formList
								recipientID = Str.StringToValue( thisForm.ExAtt1 )
								
								// Now, process recipient specific data
								if ( Type( recipientID ) == IntegerType )
									status = .LLNode().GetRecipient( transmittal, recipientID )
								
									if ( ._IsNotError( dbConnect, status, err ) )
										// We have the recipient structure
		
										recipient = status.recipient
										
										fieldPrefix = Str.Format( "Recipient_%1_", index )
										delivery_method = $Transmittal.DeliveryMethodSubsystem.GetItem( recipient.delivery_method ).fName
										thisForm.role_key		= recipient.role_key
										thisForm.role_name		= recipient.role_name
										thisForm.first_name		= recipient.first_name
										thisForm.last_name		= recipient.last_name
										thisForm.middle_initial	= recipient.middle_initial
										thisForm.email			= recipient.email
										thisForm.organization	= recipient.organization
										thisForm.ack_type		= IsDefined(recipient.ack_type) ? recipient.ack_type : 0
										thisForm.delivery_method = delivery_method
										thisForm.full_name		= $Recipients.Utils.FormatFullname( recipient.first_name, recipient.middle_initial, recipient.last_name )
										thisForm.is_primary		= IsDefined( recipient.is_primary ) ? recipient.is_primary : 0 
									else
										ok = FALSE
										break
									end
								end
							end
		
							if ( ok )			
								formList = RecArray.Sort( formList, { -RecArray.IsColumn( formList, "is_primary" ), "full_name" } )
								
								index = 1
								for thisForm in formList			
									formId = thisForm.DataID				
									fieldPrefix = Str.Format( "Recipient_%1_form_", index )
									status = propertyWriter.MergeForm( prgCtx, formId, tmpFile, fieldPrefix)
									
									if ( !._IsNotError( dbConnect, status, err ) )
										ok = FALSE
										break
									end
					
									fieldPrefix = Str.Format( "Recipient_%1_", index )
									propertyWriter.InsertWordProperty( fieldPrefix + "role_key", thisForm.role_key, '', '' )
									propertyWriter.InsertWordProperty( fieldPrefix + "role_name", thisForm.role_name, '', '' )
									propertyWriter.InsertWordProperty( fieldPrefix + "first_name", thisForm.first_name, '', '' )
									propertyWriter.InsertWordProperty( fieldPrefix + "last_name", thisForm.last_name, '', '' )
									propertyWriter.InsertWordProperty( fieldPrefix + "middle_initial", thisForm.middle_initial, '', '' )
									propertyWriter.InsertWordProperty( fieldPrefix + "email", thisForm.email, '', '' )
									propertyWriter.InsertWordProperty( fieldPrefix + "organization", thisForm.organization, '', '' )
									propertyWriter.InsertWordProperty( fieldPrefix + "ack_type", thisForm.ack_type, '', '' )
									propertyWriter.InsertWordProperty( fieldPrefix + "full_name", thisForm.full_name, '', '' )
									propertyWriter.InsertWordProperty( fieldPrefix + "primary", thisForm.is_primary == 1, '', '' )
									propertyWriter.InsertWordProperty( fieldPrefix + "delivery_method", thisForm.delivery_method, '', '' )
									index += 1
								end
							end
							$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer recip form specific finish, nodeid: %1",transmittal.pID))
						end
					end
					
					if ( ok )
						// We must close the file so that it isn't locked when trying to add a version to the cover sheet
						propertyWriter.Close()
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer close, nodeid: %1",transmittal.pID))
		
						if ( IsDefined( coverNode ) )
							addVerInfo.VersionFile = tmpFile
							addVerInfo.FileType = docVer.pFileType
							addVerInfo.MimeType = docVer.pMimeType
							//
							addVerInfo.Platform = docVer.pFilePlatform
		
							status = llnode.NodeAddVersion( coverNode, addVerInfo )
							if ( !._IsNotError( dbConnect, status, err ) )
								ok = FALSE
							end
						else
							createInfo.VersionFile = tmpFile
							createInfo.FileType = docVer.pFileType
							createInfo.MimeType = docVer.pMimeType
							createInfo.Platform = docVer.pFilePlatform
		
							// Get the transmittal volume
							status = .LLNode().NodeAssociatedVolumeGet( transmittal )
							if ( ._IsNotError( dbConnect, status, err ) )
								transmittalVol = status.Volume
								//ignore Object permissions on folder
							 	prgCtx = $Transmittal.Utils.GetPrgCtx()
							 	transmittalVol = DAPI.GetNodeByID( prgCtx.fDSession.fSession, transmittalVol.pID )
					  			createInfo.dapiCtx=prgCtx.fDSession
							 	//TRANS-2418 check if cover sheets folder exists before creating one
					  			coverFolderNode = DAPI.GetNode('Cover Sheets' , transmittalVol )
							 	if(IsNotError(coverFolderNode) && IsDefined(coverFolderNode))
									folderNode = coverFolderNode
							 	else
							 		//Cover sheets folder creation.
							 		status = $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder ).NodeAlloc( transmittalVol, 'Cover Sheets' )
									if ( ._IsNotError( dbConnect, status, err ) )
										folderNode = status.Node
										status = $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder ).NodeCreate( folderNode, transmittalVol )
										if ( !._IsNotError( dbConnect, status, err ) )
											ok = False
										end
									else
											ok = False
									end
								end
								//cover sheet creation.
								if ( ok && IsDefined(folderNode) )
									status = llnode.NodeAlloc( folderNode, coverName )
									if ( ._IsNotError( dbConnect, status, err ) )	
										coverNode = status.Node
										status = llnode.NodeCreate( coverNode, folderNode, createInfo )
										if ( ._IsNotError( dbConnect, status, err ) )
							
											// Now, we need to update the trans_data table to set the coversheet_id to the
											// node we just created, and the due date to the one that was calculated
											query = "UPDATE trans_data SET coversheet_id=:A1 WHERE trans_id=:A2"
											status = CAPI.Exec( dbConnect.fConnection, query, coverNode.pID, objId )
								
											if ( !._IsNotError( dbConnect, status, err ) )
												ok = FALSE
											end
										else
											ok = FALSE
										end
									else
										ok = False
									end
								else
									ok = False
								end
							else
								ok = FALSE
							end
						end
					end
					
					if ( ok )
						String func = $WEBEDIT.EditUtils.GetEditFunc( request, $WEBNODE.WebNodeUtils.NodeToWebNode( coverNode ) )
						Boolean callSendTrans = false
						if (Length( request.sendTrans ) > 0)
							callSendTrans = true
						end
						
						if (callSendTrans ==false && Length( func ) > 0 )
							response.Location = Str.Format( '%1?%2&nextUrl=%3', \
													request.SCRIPT_NAME, \
													Str.Format( func, coverNode.pID ), \
													Web.Escape( request.NextURL ) )
						else
							if(callSendTrans)						
								response.Location = Str.Format('%1?func=ll&objAction=send&objId=%2&nextUrl=%3',request.SCRIPT_NAME,request.objId,Web.Escape( request.nextURL ))
							else
								response.Location = request.NextURL
							end
							
						end
		
						.LLNode().SetStatus( transmittal, $TransmittalStatusPackaged )
					end
		
					// temp file cleanup
					if IsDefined( tmpFile ) && tmpFile <> ''  && File.Exists( tmpFile)
						File.Delete( tmpFile )
					end
					$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: finish, nodeid: %1",docNode.pID))
				end	
			end
		end
			
	endscript

	override script Action-wrtrans
						
		function Assoc wrtrans(Dynamic	parm )			
	
			Assoc	response = parm.response
			Dynamic	request	 = parm.request
			Dynamic prgctx = request.prgctx
			object dbConnect = prgctx.fDBconnect
			String	query
			Integer	csId
			Dynamic	status
			Boolean	ok = true
			String	nextUrl = Str.Format( request.script_Name + '?func=ll&objAction=browse&objid=%1',request.node.pParentID)
			String 	csName = Str.Format("%1 Transmittal Sheet",request.node.pNAME)
	
			//get the transmittal coversheet. hopefully the webreport added the coversheet
	
			//
			// Get the user language, this is used in most of the cases
			// it is used to specify the language table to use.
			//
			Dynamic checkVal = prgCtx.GetUserLanguage()
			Dynamic userLanguage
			if ( checkVal.ok == TRUE )
				userLanguage = checkVal.userLanguage
			else
				ok = FALSE
				response.error.message = checkVal.errMsg
			end
			if ( ok ) 
				query = Str.Format( "SELECT dt.DataID FROM DTree dt INNER JOIN WebNodesMeta_%1 wnm ON wnm.DataID = dt.DataID WHERE ParentID = :A1 AND wnm.Name = :A2 ", userLanguage )

				status = CAPI.Exec(dbConnect.fConnection, query, request.csparentid, csName ) 
				if ( IsNotError( status ) ) 

					if ( Length( status ) == 1 )

						csId = status[1].DataID
					elseif ( Length( status ) > 1 )
						ok = FALSE
						response.error.message = [TRANSMITTAL_ERRMSG.CouldNotGetTransmittalCoverSheet]
					end
				else
					ok = FALSE
					response.error.message = [TRANSMITTAL_ERRMSG.CouldNotGetTransmittalCoverSheet]
				end
			end
			//
			// handle the error case moving forward?
			//
	
			DapiNode CoverNode = DAPI.GetNodeById( request.prgCtx.DapiSess(),  DAPI.BY_DATAID, csID )	

			if(IsError(CoverNode))
				ok = False
				response.error.message = [TRANSMITTAL_ERRMSG.CouldNotGetTransmittalCoverSheet]
			end
			
			Dynamic transListData
			Assoc	err = response.error
			err.prefix = .fErrorPrefixAddCoverSheet
			status = .LLNode().GetTransmittalList( request.node )
			if ( ._IsNotError( dbConnect, status, err ) )
				status = $LLIAPI.LLNodeSubsystem.GetItem( status.TransmittalList.pSubType ).GetMetadata( status.TransmittalList )
				if ( ._IsNotError( dbConnect, status, err ) )
					transListData = status.metadata
				end
			end
			
			// we need to update the trans_data table to set the due date
			Date dueDate =  date.now()
			Dynamic transData
			status = $LLIAPI.LLNodeSubsystem.GetItem( request.node.pSubType ).GetMetadata( request.node )
			if ( ._IsNotError( dbConnect, status, err ) )
				transData = status.metadata
			end
			if IsUnDefined(transData.due_date)
				if ( IsDefined( transListData.duration ) && transListData.duration > 0 )
					dueDate = Date.DateInteger( dueDate, Date.DateInteger( dueDate ) + transListData.duration )					
				end
				query = "UPDATE trans_data SET due_date=:A1 WHERE trans_id=:A2"
				status = CAPI.Exec( dbConnect.fConnection, query, dueDate,  request.node.pId  )
			end
						
	
			// Now, we need to update the trans_data table to set the coversheet_id to the
			// node we just created, and the due date to the one that was calculated
			query = "UPDATE trans_data SET coversheet_id=:A1 WHERE trans_id=:A2"
			status = CAPI.Exec( dbConnect.fConnection, query, csId, request.node.pId )
	
			if ( !ok || IsError(status) )
			response.error.message = [TRANSMITTAL_ERRMSG.CouldNotGetTransmittalCoverSheet]
			else
				String func = $WEBEDIT.EditUtils.GetEditFunc( request, $WEBNODE.WebNodeUtils.NodeToWebNode( coverNode ) )
				
				Boolean callSendTrans = false				
				if (Length( request.sendTrans ) > 0)
					callSendTrans = true
				end
				if(callSendTrans == TRUE)		
					String nextUrl = Str.Format( request.script_Name + '?func=ll&objAction=browse&objid=%1',request.node.pParentID)				
					response.Location = Str.Format('%1?func=ll&objAction=send&objId=%2&nextUrl=%3',request.SCRIPT_NAME,request.objId,Web.Escape( nextUrl ))
				else										
					if ( Length( func ) > 0 )
					response.Location = Str.Format( '%1?%2&nextUrl=%3', \
										request.SCRIPT_NAME, \
										Str.Format( func, coverNode.pID ), \
										web.escape( nextUrl ) )
					else
					response.location = Str.Format( request.script_Name + '?func=ll&objAction=browse&objid=%1',request.node.pParentID)
					end
				end

			$LLIAPI.LLNodeSubsystem.GetItem( request.node.pSubType ).SetStatus( request.node, $TransmittalStatusPackaged )
			end
	
			return response
		end
	
	endscript

	override script Action-Send		
					
		function void Send(\
			Dynamic		parm )
			
			Dynamic		status
			List		generations
			DAPINODE	generation
			Object		llnode
			DAPINODE	original
			Record		nodeRec
			RecArray	documents
			Object		guiComponents
			Object		pageManager
			Integer		cacheId
			Assoc		objectValue
				
			Boolean		ok			= TRUE
			Record		request		= parm.request
			Assoc		response	= parm.response
			Object		prgCtx		= parm.prgCtx
			Object		dapiCtx		= prgCtx.DSession()
			Object		dbConnect	= prgCtx.fDbConnect
			Assoc		err			= response.error
			Assoc		retVal
			Assoc		smftSettings = Assoc.createAssoc()
			Boolean		hasSmftAdminSettings = false
			
			//TL Additional vars
			String sqlStr
			Dynamic result
			Record rec, rect
			RecArray bookDocs, tasks
			Assoc extTaskData
			Boolean isApproved = false
			Boolean skipCondition = false
			Integer i
			Boolean bookDocsIsEmpty
			//TL End
			
			//	Set the error prefix.
			err.prefix = .fErrorPrefixSend
			
			// Get the list of generation nodes within the transmittal documents folder.
			// Each generation refers to a document to be sent.
			status = .LLNode().GetDocuments( request.node )
			if ( ._IsNotError( dbConnect, status, err ) )
				generations = status.documents
			else
				ok = FALSE
			end
			
			if ( ok )
				llnode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeGeneration )
				
				for generation in generations
					status = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, generation.pOriginalID )
					if ( ._IsNotError( dbConnect, status, err ) )
						original = status
						
						//TL Check If document in External TRM is in Book and all Docs in book already approved
						if (request.node.pName[:3] == 'RTV') //Is External TRM
							//documents in the same book 
							sqlStr = "select DO.* from DTreeCore DO " + \
									 "where DataID in ( " + \ 
									 	"select distinct D.OriginDataID from DTreeCore D " + \
										"where D.ParentID in ( " + \
											"select distinct DP.DataID from DTreeCore DT " + \
											"inner join DTreeCore DP on DT.ParentID = DP.DataID " + \
											"where DP.SubType = 136 and DT.OriginDataID = :A1))"
							result = CAPI.Exec(dbConnect.fConnection, sqlStr, original.pID)
							bookDocsIsEmpty = true
							if !IsError(result) && Length(result) > 0
								bookDocs = result
								bookDocsIsEmpty = false
								for rec in bookDocs
									//check doc completion in internal transmittal tasks
									isApproved = false
									sqlStr = "select Task.* from DTreeCore TL " + \
											 "inner join DTreeCore Task on TL.DataID = -Task.ParentID and Task.SubType = 31402 " + \
											 "where TL.SubType = 204 and TL.ParentID in ( " + \
												"select top 1 T.trans_id from DTreeCore D " + \
												"inner join trans_data T on T.doc_folder_id = D.ParentID " + \
												"where D.OriginDataID = :A1 " + \
												"and (select P.Name from DTreeCore D inner join DTreeCore P on D.ParentID = P.DataID where D.DataID = T.trans_id) = '0. Internal Transmittals' " + \
												"order by T.trans_id)" 
									result = CAPI.Exec(dbConnect.fConnection, sqlStr, rec.DataID)
									tasks = Undefined
									if !IsError(result) && Length(result) > 0
										tasks = result
										for rect in tasks
											extTaskData = Str.StringToValue(rect.ExtendedData)
											for i = 1 to Length(extTaskData.reviewDocs)
												if extTaskData.reviewDocs[i].Name == rec.Name
													if IsFeature(extTaskData.reviewDocs[i], 'isApproved')
														isApproved = true
														break
													end						
												end 
											end
											if isApproved 
												break
											end
										end
									end
									if !isApproved
										break
									end
								end
							end
						end
						if !isApproved && request.node.pName[:3] == 'RTV' && !bookDocsIsEmpty && IsDefined(tasks)
							skipCondition = true
							ok = false
							response.error.message = Str.Format('Document "%1" is not approved as part of Book which include document "%2" of current transmittal. Internal Transmittal: %3', rec.Name, original.pName, rect.Name[:12])
							break
						end
						//TL End Check 
								
						status = $Transmittal.DocumentTypeSubsystem.GetItemBySubType( original.pSubType ).GetNodeRecs( original, generation )
						if ( ._IsNotError( dbConnect, status, err ) )
							if ( IsUndefined( documents ) )
								documents = status.NodeRecs
							elseif ( IsDefined( status.NodeRecs ) )
								for nodeRec in status.NodeRecs
									RecArray.InsertRecordAt( documents, nodeRec, Length( documents ) + 1 )
								end
							end
						else
							ok = False
							break
						end
					else
						ok = FALSE
						break
					end
				end
			end
			
			if ( ok )
				if ( Length( request.contactId_list ) > 0 )
					objectValue.RecipientFilter = request.contactId_list
					status = $LLIAPI.CacheUtil.New( prgCtx, objectValue )
					if ( ._IsNotError( dbConnect, status, err ) )
						cacheId = status.objectId
					else
						ok = FALSE
					end
				end
			end
			
			// check if any recipient is using MFT delivery method, so that we can connect to SMFT server from next HTML page.
			Dynamic status1 = .LLNode().GetRecipients( request.node )
			RecArray recipList = status1.Recipients
			Dynamic r
			Boolean sendViaMFT = false
			for r in recipList
				if r.delivery_method == 6 // MFT deliveryMethod
					sendViaMFT = true
					break
				end 
			end
			
			if(ok && sendViaMFT)
				retVal = $TRANSMITTAL.SMFTUtils.GetMFTDetails(prgCtx)
				smftSettings = retVal.settings
				if(IsDefined(smftSettings))
					if ( ( IsFeature( smftSettings, 'MFTServerURL' ) && IsDefined( smftSettings.MFTServerURL ) ) && 
						 ( IsFeature( smftSettings, 'UserName' ) && IsDefined( smftSettings.UserName ) ) && 
						 ( IsFeature( smftSettings, 'PassWord' ) && IsDefined( smftSettings.PassWord ) ) && 
						 ( IsFeature( smftSettings, 'TransferServerID' ) &&
						    IsDefined( smftSettings.TransferServerID ) ) )

						hasSmftAdminSettings = true
					end

				end
			end
			
			if !skipCondition //TL Skip block of Code inside condition			
				if ( ok )
					if ( IsUndefined( documents ) || Length( documents ) == 0 )
						response.error.message = 'No documents are available to be sent.'
						ok = False
					end
				end
			end
			
			if ( ok )
				response.data.documents = RecArray.Sort( documents, { "Name" } )
				response.data.cacheId = cacheId
				response.data.sendViaMFT = sendViaMFT
				response.data.hasSmftAdminSettings = hasSmftAdminSettings
			
				//	Set the WebScript to execute.
				guiComponents = request.GUIComponents
				
				guiComponents.title.SetTitle1( [TRANSMITTAL_HTMLLABEL.SendTransmittal_] )
				guiComponents.title.SetTitle2( request.node.pName )
				guiComponents.title.SetBGImage( .Module().SupportPrefix() + "transmittalheader.gif" )
				guiComponents.title.SetPictogram(  .Module().SupportPrefix() + '16transmittal_large.gif' )
				guiComponents.title.SetPictogramAlt( [TRANSMITTAL_HTMLLABEL.SendTransmittal] )
			
				guiComponents.livelink.SetContentHTMLFile( '', .HTMLFile( 'Send', .fHTMLSend ) )
		
				pageManager = request.pageManager
				pageManager.SetContentComponents( { guiComponents.livelink } )
				pageManager.SetTitleString( Str.Format( [TRANSMITTAL_HTMLLABEL.SendTransmittal1], request.node.pName ) )
				
				response.data.guiComponents = guiComponents
				response.data.pageManager = pageManager
					
			end	
		end

	endscript


override Script Action-Resend


		// Resend a transmittal; this is the same as send, but you get to choose
		// who to resend it to.

		function Void Resend(\
			Dynamic		parm )

			Dynamic     status
			Record      rec
			Object      guiComponents
			Object      pageManager

			Object      prgCtx = parm.prgCtx
			Object      dbConnect = prgCtx.fDbConnect
			Dynamic     request = parm.request
			Dynamic     response = parm.response
			Assoc       err = parm.response.Error
			DAPINODE    node = request.node
			Object      llnode = .LLNode()
			
			Assoc		metadata, transList


			//	Set the error prefix.
			err.prefix = .fErrorPrefixResend

			status = .LLNode().GetRecipients( request.node )

			metadata = .LLNode().GetMetadata( request.node )
			transList = .LLNode().GetTransmittalList( request.node )

			if ( ._IsNotError( dbConnect, status, err) ) && ( ._IsNotError( dbConnect, metadata, err) ) && ( ._IsNotError( dbConnect, transList, err) )

				response.data.recipients = status.recipients
				response.data.nodeRec = $WebNode.WebNodeUtils.NodeToWebNode( request.node )
				
				response.data.updateInfo = Assoc.CreateAssoc()
				response.data.updateInfo.coverID = metadata.Metadata.coversheet_id
				response.data.updateInfo.comment = metadata.Metadata.comments
				response.data.updateInfo.parentName = transList.TransmittalList.pNAME

				//	Set the WebScript to execute.
				guiComponents = request.GUIComponents

				guiComponents.title.SetTitle1( [TRANSMITTAL_HTMLLABEL.ResendTransmittal_] )
				guiComponents.title.SetTitle2( request.node.pName )
				guiComponents.title.SetBGImage( .Module().SupportPrefix() + "transmittalheader.gif" )
				guiComponents.title.SetPictogram( .Module().SupportPrefix() + '16transmittal_large.gif' )
				guiComponents.title.SetPictogramAlt( [TRANSMITTAL_HTMLLABEL.ResendTransmittal] )

				guiComponents.livelink.SetContentHTMLFile( '', .HTMLFile( 'Resend', .fHTMLResend ) )

				pageManager = request.pageManager
				pageManager.SetContentComponents( { guiComponents.livelink } )
				pageManager.SetTitleString(
					Str.Format( [TRANSMITTAL_HTMLLABEL.ResendTransmittal1], request.node.pName ) )

				response.data.guiComponents = guiComponents
				response.data.pageManager = pageManager

			end

		end // function



	endscript

end

