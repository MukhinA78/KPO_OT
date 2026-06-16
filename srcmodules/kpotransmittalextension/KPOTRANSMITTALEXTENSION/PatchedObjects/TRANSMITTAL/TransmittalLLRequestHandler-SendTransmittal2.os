package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public object #'TransmittalLLRequestHandler-SendTransmittal2'# inherits TRANSMITTAL::TransmittalLLRequestHandler::SendTransmittal2

	override	Boolean	fEnabled = TRUE

	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
	
		
		Assoc		mftData			
		Assoc		statusObj		
		Dynamic		status			
		Integer		eventsAdded		
		Integer		i				
		List		recipientFilter	
		Object		llnode			
		RecArray	args			
		Record		transData		
		String		query			

		Boolean		ok				 = TRUE
		Object		prgCtx			 = .PrgSession()
		Object		dbConnect		 = prgCtx.fDbConnect
		Object		dapiCtx			 = prgCtx.DSession()
		Dynamic		node			 = undefined
		String		statusURL		 = ""
		Integer		cacheID			 = 0


		if isFeature(r, 'meta')
			mftData.meta = r.meta
		end
		
		if isFeature(r, 'ExternalServerID')
			mftData.externalServerID = r.ExternalServerID
		end
		
		if isFeature(r, 'JSESSIONID')
			mftData.JSESSIONID = r.JSESSIONID
		end
		
		if isFeature(r, 'SMFTServerURL')
			mftData.SMFTServerURL = r.SMFTServerURL
		end
		
		
		status = DAPI.GetNodeByID( dapiCtx.fSession, r.nodeId )
		if ( .CheckError( status ) )
			node = status
			llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		else
			ok = FALSE
		end
		
		if ( ok )
			status = llnode.GetMetadata( node )
			if ( .CheckError( status ) )
				transData = status.metadata
			else
				ok = FALSE
			end
		end
		
		// Creating a assoc for all Delivery Method to update the Events
		Assoc events
		RecArray Email = RecArray.Create({'DeliveryMethod', 'TimeStamp', 'Message'})
		RecArray ZipAndEmail = RecArray.Create({'DeliveryMethod', 'TimeStamp', 'Message'})
		RecArray EmailCoverSheet = RecArray.Create({'DeliveryMethod', 'TimeStamp', 'Message'})
		RecArray Task = RecArray.Create({'DeliveryMethod', 'TimeStamp', 'Message'})
		RecArray MFT = RecArray.Create({'DeliveryMethod', 'TimeStamp', 'Message'})
		RecArray EmailMethods = RecArray.Create({'DeliveryMethod', 'TimeStamp', 'Message'})
		//TL Add DDM Delivery method 
		RecArray DDMTasks = RecArray.Create( { 'DeliveryMethod', 'TimeStamp', 'Message' } )
		events.Email = Email
		events.ZipAndEmail = ZipAndEmail
		events.EmailCoverSheet = EmailCoverSheet
		events.Task = Task
		events.MFT = MFT
		events.EmailMethods = EmailMethods
		//TL Add DDM Delivery method
		events.DDMTasks = DDMTasks
		// If the cache ID is defined, then this is a resend.
		if ( r.CacheID != 0 )
			status = $LLIAPI.CacheUtil.Load( prgCtx, r.CacheID )
			if ( .CheckError( status ) )
				recipientFilter = status.ObjectValue.RecipientFilter
				status.ObjectValue.Events = events
				cacheId = r.CacheID
				$LLIApi.CacheUtil.Update( prgCtx, r.CacheID, status.ObjectValue )
				statusURL = Str.Format( "%1?func=transmittal.SendStatus&transId=%2&cacheId=%3&nextURL=%4", .URL(), node.pID, r.CacheID, Web.Escape( r.nextURL ) )
				if ( !( transData.status in { $TransmittalStatusSent, $TransmittalStatusFailed, $TransmittalStatusSentWithErrors  } ) )
					ok = FALSE
					.fError = [TRANSMITTAL_ERRMSG.TransmittalMustBeSentOrFailedToBeResent]
				end
			else
				ok = FALSE
			end
		else
			statusObj = Assoc.CreateAssoc()
			statusObj.Events = events
			Dynamic cacheResult = $LLIAPI.CacheUtil.New( prgCtx, statusObj)
			if cacheResult.Ok
				cacheId = cacheResult.ObjectID
			end
	 
			recipientFilter = UNDEFINED
			statusURL = Str.Format( "%1?func=transmittal.SendStatus&transId=%2&cacheId=%3&nextURL=%4", .URL(), node.pID, Str.String(cacheId), Web.Escape( r.nextURL ) )
			if ( transData.status != $TransmittalStatusPackaged )
				ok = FALSE
				.fError = [TRANSMITTAL_ERRMSG.TransmittalMustBeInPackagedStatusToBeSent]
			end
		end
		
		//Saving the MFT session details in DTree since it is required while sending the transmittal after PDF conversion.
		if ( ok )
		
			Assoc ExtendedData 
			if IsDefined( node.pExtendedData )
				ExtendedData = node.pExtendedData
			end
			ExtendedData.mftData = mftData
			node.pExtendedData = ExtendedData
			status = llnode.NodeUpdate( node )
			if !status.ok
				ok = false
				.fError = status.errMsg
			end
		
		end
		
		if ( ok )
		
			status = llnode.NodeQueueForSend( node, recipientFilter, cacheId ) 
			if ( .CheckError( status ) )
				eventsAdded = status.eventsAdded
				
				if ( eventsAdded > 0 )
					if ( dbConnect.StartTrans() )
						if ( Length( recipientFilter ) == 0 )
							query = "UPDATE trans_recipients SET delivery_status=:A1, delivery_msg=:A2 WHERE trans_id=:A3"
							status = CAPI.Exec( dbConnect.fConnection, query, $TransmittalStatusQueued, UNDEFINED, node.pID )
						else
							query = "UPDATE trans_recipients SET delivery_status=:A1, delivery_msg=:A2 WHERE trans_id=:A3 AND recipient_id=:A4"
							args = RecArray.Create( { 'delivery_status', 'delivery_msg','trans_id', 'recipient_id' } )
							for i = 1 to Length( recipientFilter )
								RecArray.AddRecord( args, { $TransmittalStatusQueued, UNDEFINED, node.pID, recipientFilter[ i ] } )
							end
							status = CAPI.ExecN( dbConnect.fConnection, query, args )
						end
					else
						.fError = [TRANSMITTAL_ERRMSG.CouldNotInitiateADatabaseTransaction]
						ok = False
					end
					dbConnect.EndTrans(ok)
				end
				if ( ok )
					.fHTMLFile = Undefined				
					.BrowserBegone( ctxIn, ctxOut, r, statusURL )				
				end
			else
				ok = FALSE
			end
		end
		
		// If there aren't any events added to the queue, then there
		// is nothing stopping this transmittal from being sent immediately
		if ( ok )
			if ( eventsAdded == 0 )
				status = llnode.NodeSend( node, recipientFilter, cacheId )
				if ( status.OK ) AND IsDefined($LifeCycle)
				 	$LifeCycle.TransitUtils.UpdateProcessFlowForTransmittal(prgCtx, node)
				end
			end
		end		
		return Undefined
	end


end

