package KPOTRANSMITTALEXTENSION::TransmittalWebNode

public object Transmittal inherits TRANSMITTAL::TransmittalWebNode::Transmittal
	
	String	fHTMLConsolidate = 'transmittal_consolidate.html'
	List	fPrototypeConsolidate = { { 'objId', 2, [WEBNODE_RHPARAMS.ObjectID], FALSE },
								  	  { 'recipId', 2, [TRANSMITTAL_RHPARAMS.Recipient], FALSE },
									  { 'title', -1, [TRANSMITTAL_RHPARAMS.PageTitle], TRUE, Undefined },
									  { 'sort', -1, [WEBNODE_RHPARAMS.Sort], TRUE, '-responsedate' },
									  { 'nextURL', -1, [WEBNODE_RHPARAMS.URLToReturnTo], TRUE, Undefined } }
									  
	script Action-Consolidate
		
		/*
		* Generates the transmittal response page.
		*
		* @param {Dynamic} parm
		*/
		
		function Void Cosolidate( Dynamic parm )
			
			Assoc			guiComponents	
			//DAPINODE		folder			
			DAPINODE		original		
			DAPIVERSION		version			
			Dynamic			checkVal		
			Dynamic			dbResult		
			Dynamic			srt				
			Dynamic			status			
			Integer			i				
			Integer			mime			
			Integer			name			
			List			docNodes		
			Object			documentType	
			//Object			llnode			
			Object			pageManager		
			RecArray		documents		
			RecArray		history			
			//Record			nodeRec			
			Record			rec				
			String			displayVersion	
			String			query			
			String			sortCols		
			String			verType			
			
			//Boolean			ok				 = TRUE
			Record			request			 = parm.request
			Assoc			response		 = parm.response
			Assoc			err				 = response.error
			DAPINODE		node			 = request.node
			Object			prgCtx			 = request.prgCtx
			Object			dapiCtx			 = prgCtx.DSession()
			Object			dbConnect		 = prgCtx.fDbConnect
			Object			uapiCtx			 = prgCtx.USession()
			//Object			cmd				 = .Cmd( "Respond" )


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
				//TL additional chec by assignments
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

				query = "SELECT * FROM trans_recip_response WHERE trans_id=:A1"
				dbResult = CAPI.Exec( dbConnect.fConnection, query, node.pID )

				if ( ._IsNotError( dbConnect, dbResult, err ) )

					history = dbResult

				end

			end

			if ( IsUndefined( err.message ) )

				RecArray.AddField(
					history,
					{ 'DisplayVersion',
					  'DocNode',
					  'DocNodeRec',
					  'OriginalNode',
					  'OriginalNodeRec',
					  'OriginalName',
					  'OriginalSubType',
					  'OriginalMimeType',
					  'AttachmentNodeRec',
					  'Visible' } )
				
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

							//llnode = $LLIAPI.LLNodeSubsystem.GetItem( rec.OriginalNode.pSubType )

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

						if ( mime != 0 )

							srt = { RecArray.IsColumn( history, 'OriginalSubType' ), mime, name }

						else

							srt = { RecArray.IsColumn( history, 'OriginalSubType' ), name }

						end

					end

					case '-SUBTYPE'

						if ( mime != 0 )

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

				response.data.sortURLSubType = Str.Format(
												  "%1?func=ll&objAction=respond&objId=%2&recipId=%3&sort=%4",
												  request.SCRIPT_NAME,
												  request.objId,
												  request.recipId,
												  Str.Cmpi( sortCols, 'SUBTYPE' ) ? 'subtype' : '-subtype' )

				response.data.sortURLName = Str.Format(
												"%1?func=ll&objAction=respond&objId=%2&recipId=%3&sort=%4",
												request.SCRIPT_NAME,
												request.objId,
												request.recipId,
												Str.Cmpi( sortCols, 'NAME' ) ? 'name' : '-name' )

				response.data.sortURLResponseDate = 
					Str.Format(
						"%1?func=ll&objAction=respond&objId=%2&recipId=%3&sort=%4",
						request.SCRIPT_NAME,
						request.objId,
						request.recipId,
						Str.Cmpi( sortCols, 'RESPONSEDATE' ) ? 'responsedate' : '-responsedate' ) 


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
				guiComponents.title.SetPictogram( .Module().SupportPrefix() + '16transmittal_large.gif' ) 
				guiComponents.title.SetPictogramAlt(
					( IsUndefined( request.title ) ) ?
					  [TRANSMITTAL_HTMLLABEL.TransmittalResponses] :
					  request.title )
				guiComponents.title.SetChickletClickable( false )
				
				object		sbrokerModule			 = .Module()
				string		sbrokerHTMLPrefix		 = sbrokerModule.HTMLPrefix()
				guiComponents.livelink.SetContentHTMLFile( sbrokerHTMLPrefix, .fHTMLConsolidate )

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

end
