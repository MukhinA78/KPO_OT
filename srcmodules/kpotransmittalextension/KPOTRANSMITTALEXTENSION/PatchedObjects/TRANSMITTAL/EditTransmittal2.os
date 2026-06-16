package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public Object EditTransmittal2 inherits TRANSMITTAL::TransmittalLLRequestHandler::EditTransmittal2


	override function Dynamic Execute(\
		Dynamic		ctxIn,\
		Dynamic		ctxOut,\
		Record		request )

		Integer     cacheID
		Assoc       cacheResult
		Dynamic     response
		Integer     requestType
		Dynamic     status
		Assoc       rtnVal
		Assoc       updateInfo
		Integer     totalDocs
		Dynamic     dbResults
		Assoc       statusObj
		Assoc       result

		Object      prgCtx = .fPrgCtx
		Integer     objId = Str.StringToInteger( request.objId )
		DAPINODE    node = DAPI.GetNodeByID( prgCtx.DapiSess(), objId )
		Object      webNode = $WebNode.WebNodes.GetItem( node.pSubType )
		Integer     userID = prgCtx.fUSession.fUserId
		String      projectName
		String      projectID


		// Do not save if this is not modifyable!
		Object      llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )


		status = llnode.IsEditable( prgCtx.DSession(), node )

		if ( status.OK )

			status = llnode.GetMetadata( node )

			if ( status.OK && status.Metadata.Status in { $TransmittalStatusDraft, $TransmittalStatusPackaged } )

				//continue - user can edit the transmittal

			else

				.fLocation = request.nextURL

				return undefined

			end

		else

			.fLocation = request.nextURL

			return undefined

		end

		if IsFeature( request, 'requestType' )

			requestType = Str.StringToInteger( request.requestType )

		end

		if Isfeature( request, "cacheID" )

			cacheID = Str.StringToInteger( request.cacheID )

			if requestType == 4 and !(isDefined(request.noClearCache) && request.noClearCache == 'true')

				$LLIApi.CacheUtil.Delete( prgCtx, cacheID )
				.fLocation = request.nextURL

				return Undefined

			end

			cacheResult = $LLIApi.CacheUtil.Load( prgCtx, cacheID )

			if cacheResult.ok

				response = cacheResult.ObjectValue

			end

		else

			.fError = "CacheID not found in the request. No data to update"

			return undefined

		end

		rtnVal = $Transmittal.Utils.SaveStep( prgCtx, request, response )

		if !rtnVal.OK

			.fError = rtnVal.ErrMsg

			return undefined

		end

		rtnVal = $Transmittal.Utils.ValidateInput( prgCtx, request, response )

		if !rtnVal.OK

			//.fError = rtnVal.ErrMsg
			String  nextURL


			nextUrl = Str.Format(
						'?func=transmittal.EditTransmittal&objId=%1&cacheID=%2&viewType=1&pageError=%3',
						request.objId,
						response.data.cacheID,
						Web.Escape( rtnVal.ErrMsg ) )

			if ( IsFeature( request, 'nextUrl' ) )

				nextUrl = Str.Format( '%1&nextUrl=%2', nextUrl, Web.Escape( request.nextUrl ) )

			end

			if ( IsFeature( request, "PROJECT" ) )

				projectName = request.PROJECT
				response.projectName = projectName

				if ( IsFeature( request, "pid" ) )

					projectID = request.pid
					response.projectID = projectID

				end

			end

			$LLIApi.CacheUtil.Update( prgCtx, response.data.cacheID, response )
			.fLocation = request.script_name + nextURL

			return undefined

		end

		rtnVal = webNode.UpdateSubclass( prgCtx, response, node )

		if !rtnVal.OK

			.fError = rtnVal.ErrMsg

			return undefined

		else

			if IsDefined( rtnVal.UpdateInfo )

				updateInfo = rtnVal.UpdateInfo
				updateInfo.Request = request

			end

		end

		Boolean     flag
		Integer     i = 1
		Integer     j


		if ( IsFeature( response.DocumentsData, 'Updatednodes_list' ) && IsDefined( response.DocumentsData.Updatednodes_list ) && Length( response.DocumentsData.Updatednodes_list ) > 0 )

			request.Updatednodes_list = List.SetUnion(
											request.Updatednodes_list,
											response.DocumentsData.Updatednodes_list )

		end

		Integer     len = Length( updateInfo.UpdatedDocuments )


		if ( IsFeature( request, 'Updatednodes_list' ) && IsDefined( request.Updatednodes_list ) && Length( request.Updatednodes_list ) > 0 )

			while len > 0

				flag = FALSE

				for j = 1 to Length( request.Updatednodes_list )

					if ( request.Updatednodes_list[ j ] == updateInfo.UpdatedDocuments[i].DataID )


						flag = TRUE

						break

					end

				end


				if ( flag == FALSE )

					RecArray.DropRecord( updateInfo.UpdatedDocuments, i )
					len = len - 1
					i = 1

				else

					i = i + 1

				end

			end

		else

			updateInfo.UpdatedDocuments = ""

		end


		if IsFeature(
			updateInfo,
			'AddedDocuments' ) && IsFeature( updateInfo, 'UpdatedDocuments' ) && IsFeature( updateInfo, 'DeletedDocuments' )

			totalDocs = Length(
							updateInfo.AddedDocuments ) + Length( updateInfo.UpdatedDocuments ) + Length( updateInfo.DeletedDocuments )

		end

		if ( totalDocs > 100 )

			String 	statusURL


			response.Action = "Saving Transmittal"
			response.Completed = FALSE
			response.Steps = RecArray.Create( { "State", "Description", "PercentComplete" } )
			response.UserID = userID
			response.StartTime = Date.Now()

			if requestType == 1

				response.nextURL = Str.Format(
									"%1?func=ll&objId=%2&objAction=AddCoverSheet&nextUrl=%3",
									request.SCRIPT_NAME,
									node.pID,
									Web.Escape( request.nextURL ) )

			elseif requestType == 2

				response.nextURL = Str.Format(
									"%1?func=ll&sendTrans=%4&objId=%2&objAction=AddCoverSheet&nextUrl=%3",
									request.SCRIPT_NAME,
									node.pID,
									Web.Escape( request.nextURL ),
									"true" )

			elseif requestType == 3

				response.nextURL = Str.Format(
									"%1?func=ll&objId=%2&objAction=send&nextUrl=%3",
									request.SCRIPT_NAME,
									node.pID,
									Web.Escape( request.nextURL ) )

			else

				response.nextURL = request.nextURL

			end

			RecArray.AddRecord( response.Steps, { 1, "Removed Documents", 0 } )
			RecArray.AddRecord( response.Steps, { 0, "Changed Documents", 0 } )
			RecArray.AddRecord( response.Steps, { 0, "New Documents", 0 } )

			$LLIApi.CacheUtil.Update( prgCtx, cacheID, response )

			statusURL = Str.Format(
							"%1?func=transmittal.savetransmittalactionstatus&cacheID=%2&nextURL=%3",
							.URL(),
							cacheID,
							Web.Escape( response.NextURL ) )
			.BrowserBegone(
				ctxIn,
				ctxOut,
				request,
				statusURL )

			updateInfo.cacheID = cacheID
			updateInfo.prgCtx = prgCtx
			//update node
			status = llnode.NodeUpdate( node, updateInfo )
			//Load cache and update complete status
			result = $LLIAPI.CacheUtil.Load( prgCtx, cacheId )
			statusObj = result.ObjectValue
			statusObj.Completed = TRUE
			statusObj.finishTime = Date.Now()
			$LLIApi.CacheUtil.Update( prgCtx, cacheId, statusObj )

		else

			status = llnode.NodeUpdate( node, updateInfo )
			
			if !(isDefined(request.noClearCache) && request.noClearCache == 'true')
				
				$LLIApi.CacheUtil.Delete( prgCtx, cacheID )
	
				if !status.ok
	
					.fError = status.errMsg
	
					return undefined
	
				end
			end
		end

		dbResults = CAPI.Exec(
						prgCtx.fDbConnect.fConnection,
						"SELECT coversheet_id FROM trans_list_data WHERE trans_list_id=:A1",
						node.pParentID )

		if Isdefined( dbResults ) && ( dbResults[1].coversheet_id == 0 )

			$Transmittal.Utils.UpdateTransmittalForNoCoverSheet( prgCtx, node )

		end

		if requestType == 1

			.fLocation = Str.Format(
							"%1?func=ll&objId=%2&objAction=AddCoverSheet&nextUrl=%3",
							request.SCRIPT_NAME,
							node.pID,
							Web.Escape( request.nextURL ) )

		elseif requestType == 2

			.fLocation = Str.Format(
							"%1?func=ll&sendTrans=%4&objId=%2&objAction=AddCoverSheet&nextUrl=%3",
							request.SCRIPT_NAME,
							node.pID,
							Web.Escape( request.nextURL ),
							"true" )

		elseif requestType == 3

			.fLocation = Str.Format(
							"%1?func=ll&objId=%2&objAction=send&nextUrl=%3",
							request.SCRIPT_NAME,
							node.pID,
							Web.Escape( request.nextURL ) )

		else

			.fLocation = request.nextURL

		end

		return undefined

	end

end
