package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public Object updateRTV inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx		 = .PrgSession()
		Assoc		ret
		Dynamic		status
		List		recipients = {}
		Dynamic		recipient
		Object		dapiCtx = prgCtx.DSession()
		DAPISESSION	dSession = prgCtx.Dsession().fSession
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		String		query
		
		ret.ok = true
		
		if !(settings.RTVListID)
			ret.ok 		= false
			ret.errMsg 	= "External Transmittal list is not specified in settings"
		end
		
		
		if IsFeature(request, 'nodeid') && ret.ok
			
			if IsFeature(request, 'comment') && IsDefined(request.comment) && Length(request.comment) > 0
				query = 'UPDATE trans_data SET comments=:A1 WHERE trans_id=:A2'
				status = CAPI.Exec( prgCtx.fDBConnect.fConnection, query, request.comment, request.nodeid )
				if ( IsError( status ) )
					ret.ok = false
					ret.errMsg = [TRANSMITTAL_ERRMSG.CouldNotUpdateTransmittalComments]
				end
			end
			
			if ret.ok
				if IsFeature(request, 'recipients') && IsDefined(request.recipients) && Length(request.recipients) > 0
					
					Dynamic		formRecipTemplate, contactInfo, recipRes
					Integer		primary = 1, keyRecipEmail = 3
					DAPINODE	ParentNode = DAPI.GetNodeByID(dSession, Str.StringToInteger(settings.RTVListID))
					DAPINODE	RTVNODE = DAPI.GetNodeByID(dSession, Str.StringToInteger(request.nodeid))
					Object		WebNode = $WebNode.WebNodes.GetItem( RTVNODE.pSubType )
					Record		transListData
					Assoc		params
					Dynamic		res
					
					recipients = Str.Elements(request.recipients,',')
					status = $LLIAPI.LLNodeSubsystem.GetItem( ParentNode.pSubType ).GetMetadata( ParentNode )
					if status.ok
						transListData = status.metadata
						status = DAPI.GetNodeByID( dapiCtx.fSession, transListData.recip_template_id )
						if ( IsNotError( status ) )
							formRecipTemplate = status
							status = $FormAPI.FormTemplatePkg.GetTemplateFieldInfo( formRecipTemplate )
							if ( IsNotError( status ) )
								
								for recipient in recipients
									
									res = $Transmittal.Utils.GetContactInfo( prgCtx, Str.StringToInteger(recipient) )
									if !(res.ok)
										ret.ok = false
										ret.errMsg = "Error getting contact ID"
										break
									end
									
									params = Assoc.CreateAssoc()
									params.ackType = undefined
									params.configID = undefined
									params.dataID = res.ContactID
									params.deliveryMethod = 10
									params.node = RTVNODE
									params.primary = 0
									params.role = 'I'
									params.formData = Assoc.CreateAssoc()
									params.formData.LL_TemplateVersion = formRecipTemplate.pVersionNum
									params.formData.DataAssoc = $Kernel.DataTools.DeepCopy( status.Schema.ValueTemplate )
									
									contactInfo = $Recipients.Utils.GetContact( prgCtx, res.ContactID )
									
									if contactInfo.ok
										params.formData.DataAssoc.Values[1].(keyRecipEmail).Values[1] = contactInfo.contact.email
										recipRes = $Transmittal.Utils.AddRecipient( dapiCtx, params )
										if !(recipRes.ok)
											ret.ok = false
											ret.errMsg = "Error recipient updating"
											break
										end
									else
										ret.ok = false
										ret.errMsg = "Error getting recipient contact data"
										break
									end
									
								end
								
							else
								ret.ok = false
								ret.errMsg = "Error getting recipient form"
							end
						else
							ret.ok = false
							ret.errMsg = "Error getting recipient template"
						end
					else
						ret.ok = false
						ret.errMsg = "Error getting Transmittal List metadata"
					end
					
				end
			end
			
		else
			ret.ok = false
			ret.errMsg = 'There is no parameter "id" in request'
		end
		
		/*if IsFeature(request, 'id')
			String sqlStr = 'update trans_recip_response set comment_accepted = 1 where id = :A1'
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, request.id) 
			if IsError(status)
				ret.ok = false
				ret.errMsg = Str.Format('SQL ERROR: Could not change comment status [%1, :A1 = %2]', sqlStr, request.id)
			end
		else
			ret.ok = false
			ret.errMsg = 'There is no parameter "id" in request'
		end*/
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end

end
