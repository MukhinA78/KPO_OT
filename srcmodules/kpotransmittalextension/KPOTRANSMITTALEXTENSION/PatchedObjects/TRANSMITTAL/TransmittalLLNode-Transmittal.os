package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public object #'TransmittalLLNode-Transmittal'# inherits TRANSMITTAL::TransmittalLLNode::Transmittal

	override	Boolean	fEnabled = TRUE

	/*
	 * Adds a response to a transmittal
	 * 
	 * @param {DAPINODE} node
	 * @param {Assoc} data
	 * @paramFeature {Integer} recipID
	 * @paramFeature {Integer} attachID
	 * @paramFeature {Integer} docID
	 * @paramFeature {String} response
	 * @paramFeature {Integer} ip
	 * 
	 * @return {Assoc}
	 * @returnFeature {Boolean} ok
	 * @returnFeature {String} errMsg 
	 * @returnFeature {Dynamic} apiError
	 */
	override function Assoc NodeRespond(\
			DAPINODE	node,\
			Assoc		data )

		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		Dynamic		checkVal
		Object		dapiCtx
		Dynamic		dbResult
		Object		dbConnect
		DAPINODE	doc
		Object		prgCtx
		String		query
		Dynamic		status

		Integer		docID = Undefined
		Object		llnode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeDocument )
		Boolean		ok = TRUE


		// Verify that the user is allowed to add a response to this transmittal

		checkVal = .CheckRespond( node, data.recipID )
		
		//TL additional check by assignments 
		if (checkVal.ok == FALSE) 
			status = CAPI.Exec(data.dbConnect.fConnection, 'SELECT * FROM Assignees WHERE DataID = :A1', data.taskID)
			Record rec
			for rec in status
				if rec.AssignedTo == data.currentUserId 
					checkVal.ok = true
				end
			end
		end

		if ( checkVal.ok == FALSE )

			ok = FALSE
			errMsg = checkVal.errMsg
			apiError = checkVal.apiError

		end

		// Get the various required session objects

		if ( ok )

			checkVal = $LLIAPI.NodeUtil.FindDapiCtx( node )

			if ( checkVal.ok == TRUE )

				dapiCtx = checkVal.dapiCtx
				prgCtx = dapiCtx.fPrgCtx
				dbConnect = dapiCtx.fDbConnect

			else

				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError

			end

		end

		if ( ok )

			if ( dapiCtx.StartTrans() == TRUE )

				//
				// If there is an attachment, then add it to the transmittal response folder.
				//	

				if ( Assoc.IsKey( data, "attachID" ) && IsDefined( data.attachID ) && data.attachID > 0 )

					status = DAPI.GetNodeByID( dapiCtx.fSession, data.attachID )

					if ( IsNotError( status ) )

						doc = status
						doc.pComment = data.response
						checkVal = llnode.NodeUpdate( doc )

						if ( checkVal.ok == TRUE )

							docID = doc.pID

						else

							ok = FALSE
							errMsg = checkVal.errMsg
							apiError = checkVal.apiError

						end

					else

						ok = FALSE
						errMsg = [TRANSMITTAL_ERRMSG.CouldNotGetDocumentNode]
						apiError = status

					end

				end

				if ( ok )

					//TL add additional data
					query = "INSERT INTO trans_recip_response " +
							  "( trans_id, recipient_id, document_id, response, receipt_time, response_ip, attachment_id, discipline, reference, comments_originator_id ) " +
							  "VALUES " +
							  "( :A1, :A2, :A3, :A4, :A5, :A6, :A7, :A8, :A9, :B1 )"


					dbResult = CAPI.Exec(
								  dbConnect.fConnection,
								  query,
								  node.pID,
								  data.recipID,
								  data.docID,
								  data.response,
								  Date.Now(),
								  data.ip,
								  docID,
								  data.discipline,
								  data.reference,
								  data.commentOriginatorId )

					if ( IsNotError( dbResult ) )

						// Register the event in the Audit log
						$LLIAPI.AuditSubsystem.Audit( $AuditRespondTransmittal, prgCtx, node.pID, node.pSubType )

					else

						ok = FALSE
						errMsg = Error.ErrorToString( dbResult )
						apiError = dbResult

					end

				end

				dapiCtx.EndTrans( ok )

			else

				ok = FALSE
				errMsg = [TRANSMITTAL_ERRMSG.CouldNotInitiateADatabaseTransaction]

			end

		end

		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError

		return rtnVal

	end

end

