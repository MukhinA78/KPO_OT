package KPONOTIFICATIONS::Utils

public object Utils inherits KPONOTIFICATIONS::KPONOTIFICATIONSRoot
	
	public string fSettingsObj = 'kponotifications'
	
	function string getFrontURL()
		
		string url = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined )
		return url
	end
	
	function string getFieldFromForNotify()
		
		string from = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'nonifyFrom', undefined )
		return from
	end
	
	function assoc deleteUnsubscribeUser( object prgCtx, integer ruleID, integer userID )
		
		string		sqlStr = "delete from [KPONotificationsUnsubscribe] where [UserID]=%1 and [RuleID]=%2 "
		sqlStr = str.format( sqlStr, userID, ruleID )
		assoc res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			return assoc{ "ok": true }
		else
			return assoc{ "ok": false, "errMsg" : res.errMsg }
		end
	end
	
	function assoc updateUnsubscribeList( object prgCtx, integer ruleID, integer userID )
		
		string		sqlStr = "select * from [KPONotificationsMap] where [ID]=%1"
		sqlStr = str.format(sqlStr, ruleID)
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			if( Length( res.data ) > 0 )
				if( res.data[1].IsUnsubscribe == 1 )
					sqlStr = "merge [KPONotificationsUnsubscribe] as target " + \
									"USING ( select %1 as UserID, %2 as RuleID ) as source " + \
									"ON ( target.UserID = source.UserID and target.RuleID = source.RuleID ) " + \
									"WHEN MATCHED THEN UPDATE SET [UserID]=%1, " + \
									"							  [RuleID]=%2 " + \ 
									"WHEN NOT MATCHED THEN INSERT ( [UserID], [RuleID] ) VALUES ( %1, %2 );"
					sqlStr = str.format( sqlStr, userID, ruleID )
					res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
					if( res.ok )
						return assoc{ "ok": true }
					else
						return assoc{ "ok": false, "errMsg" : res.errMsg }
					end
				else
					return assoc{ "ok": false, "errMsg" : [KPONOTIFICATIONS_XLATE.ImpossibleSubscribe] }
				end
			else
				return assoc{ "ok": false, "errMsg" : [KPONOTIFICATIONS_XLATE.noExistSubscribe] }
			end
		else
			return assoc{ "ok": false, "errMsg" : res.errMsg }
		end
	end
	
	function recarray getAllWFMaps( Object prgCtx )
		
		recarray ret = recarray.create({"DataID", "Name"})
		string sqlStr = "select [DataID], [Name] from [DTree] where [Deleted] = 0 and [SubType]=128"
		assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			ret = res.data
		end
		return ret
	end
	
	function assoc getExclusionUsersForRule( object prgCtx, integer ruleID )
		string sqlStr = "select e.*, isnull(u.LastName, '') + ' ' + isnull(u.FirstName, '') + ' (' + isnull(u.Name, '') + ')' [userName] from [KPONotificationsUnsubscribe] e left join KUAF u on e.UserID = u.ID where e.RuleID = %1"
		sqlStr = str.format( sqlStr, ruleID )
		return $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
	end
	
	function list getUnsubscribeEmails( object prgCtx, integer rileID )
		
		list ret
		string sqlStr = "select * from [KPONotificationsUnsubscribe] where RuleID = %1"
		sqlStr = str.format( sqlStr, rileID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok && Length( res.data ) > 0 )
			RecArray data = res.data
			record item
			integer i, userId
			for( i = 1; i<=Length( data ); i+=1 )
				item = data[i]
				userId = item.UserID
				list emails = .getEmailsOfUser( prgCtx, UserID )
				if( Length( emails ) > 0 )
					ret = list.setAdd( ret, Str.Lower( emails[ 1 ].email ) )
				end
			end
		end
		return ret
	end
	
	script sendMessageWithAttachments
		function Assoc sendMessageWithAttachments(
				Object			prgCtx,
				SMTPSession		mailSession,
				String			sender, 
				Dynamic			recipients,
				List			toAddress		= Undefined,
				String			fromAddress		= Undefined,
				String			replyTo			= Undefined,
				String			subject 		= Undefined,
				String			bodyText		= Undefined,
				String			bodyFileName	= Undefined,
				String			bodyFileMIME	= Undefined,
				Dynamic			attachmentFile	= Undefined,
				List			ccAddresses		= Undefined,
				List			bccAddresses	= Undefined,
				List			xHeaders		= Undefined,
				Dynamic			forward			= Undefined,
				Integer			priority		= Undefined )
			
			Boolean			isSMTPError, ok = TRUE
			Dynamic			apiError, checkVal
			MailMessage		newMessage
			String			errCode, errMsg, mailPriority
			
			RecArray		badAddresses = RecArray.Create( { 'address', 'status', 'response'} )
			Assoc			retVal
			
			string fieldFrom = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
		
			if!( isUndefined( fieldFrom ) || fieldFrom == '' )
				fromAddress = fieldFrom
			end
			
			if IsUndefined(mailSession)
				
				Assoc config = $LLAgent.Utils.ConfigLoad( prgCtx.fDBConnect.fConnection, 100 )
				
				if ( IsDefined( config ) )
					// Create an instance of the SMTP Client
					checkVal = KERNEL::MailUtils.GetSMTPSession( prgCtx, 
															config.smtpServer, 
															config.smtpPort, 
															config.smtpssl, 
															config.smtpauth, 
															config.smtpUsername, 
															config.smtpPassword,
															config.smtpTimeout,
															config.SMTPHELOHostName )
					
					if ( checkVal.ok )
						mailSession = checkVal.mailSession
					else
						retVal.ok = false
						retVal.errMsg = checkVal.errMsg
						return retVal
					end
				else
					retVal.ok = false
					retVal.errMsg = "Cannot load mail config"
					return retVal
				end
			end
			
			
			// Call Kernel MailUtils to build a basic message.
			checkVal = KERNEL::MailUtils.BuildMailMessage( prgCtx, recipients, sender, subject, bodyText, bodyFileName, bodyFileMime, attachmentFile, undefined, ccAddresses, bccAddresses )
			
			// Add extra header fields that eLink may require.
			if ( checkVal.ok )
				
				newMessage = checkVal.mailMessage
				AddAddressToHeader( newMessage, 'From', fromAddress )
				AddAddressToHeader( newMessage, 'To', toAddress )
				AddAddressToHeader( newMessage, 'Reply-To', replyTo )
				
				// Set mail priority
				if ( IsDefined( priority ) && ( priority > 0 ) )
					
					mailPriority = Str.ValueToString( priority )
					AddAddressToHeader( newMessage, 'X-Priority', mailPriority )
				end
			else
				
				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError
			end
			
			// Add forward message as string attachment.
			if ( ok && IsDefined( forward ) && ( IsFeature( forward, "AttachmentString" ) &&
				 IsDefined( forward.AttachmentString ) && ( Length( forward.AttachmentString ) > 0 ) &&
				 IsFeature( forward, "DisplayName" ) && IsDefined( forward.DisplayName ) &&
				 ( Length( forward.DisplayName ) > 0 ) ) )
				
				checkVal = newMessage.AddStringAttachment( forward.displayName, forward.AttachmentString, MailMessage.ENCODING_BASE64, forward.Mime )		
				
				if ( checkVal != 0 )
					
					ok = FALSE
					errMsg = Str.Format([ELINK_ERRMSG.ErrorAddingForwardedMessageAsAttachment1Reason2], forward.DisplayName, newMessage.GetLastError() )
					apiError = checkVal
				end
			end
			
			// Send message
			if ( ok )
				checkVal = mailSession.sendMessage( newMessage, badAddresses )
				
				if ( checkVal < 0 )
					errMsg = mailSession.GetLastError()
					ok = FALSE
				end
				
				if ( ok == FALSE )
					isSMTPError = TRUE
				end
			end
			
			// If error occured during email transation and connection is ok, Reset the SMTP connection to clean up buffered data.
			if ( ( !ok ) && ( isSMTPError == TRUE ) )
				
				errCode = getSMTPErrorCode( errMsg )
				apiError = checkVal
				if ( ( isDefined( mailSession ) ) )
					mailSession.SendCommand( 'RSET' )
				end
			end
			
			retVal.ok = ok
			retVal.errMsg = errMsg
			retVal.apiError = apiError
			retVal.errCode = errCode
			retVal.badAddresses = badAddresses
			
			return retVal
		end
		
		function AddAddressToHeader( MailMessage newMessage, String name, Dynamic address )
			
			Integer		result
			String		addr
			String		errMsg
			
			if ( IsDefined( address ) && ( Length( address ) > 0 ) )
				
				if ( Type( address ) == StringType )
					newMessage.SetHeaderField( name, address )
				elseif ( Type( address ) == ListType )
					for addr in address
						
						if ( ( Type( addr ) == StringType ) && ( Length( addr ) > 0 ) )
							result = newMessage.SetHeaderField( name, addr )
							if ( result != 0 )
								errMsg = newMessage.GetLastError()
								echo(errMsg)
							end
						end
					end
				end
			end
		end	
		
		function String getSMTPErrorCode( String errMsg )
			
			Integer 	n
			List		msgList
			String		errCode
			
			if ( IsDefined( errMsg ) && ( length( errMsg ) > 0 ) )
				
				msgList = Str.Elements( errMsg, ':' )
				n = length( msgList )	
				errMsg = msgList[n]
				errMsg = Str.Trim( errMsg )
				msgList = Str.Elements( errMsg, ' ' )
				errCode = msgList[1]
			end
			
			return errCode
		end
	endscript
	
	function Assoc sendMessage( object prgCtx,
								list	toAddresses,
								list cc,
								string from,
								string message,
								string subject )
		Assoc	config, configAssoc, res
		String 	errMsg
		SMTPSession	mailSession
		Boolean ok = true
		
		string fieldFrom = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
		
		if!( isUndefined( fieldFrom ) || fieldFrom == '' )
			from = fieldFrom
		end
		
		configAssoc.configMail = $LLAgent.Utils.ConfigLoad( prgCtx.fDBConnect.fConnection, 100 )
		config = configAssoc.configMail
		
		if ( IsDefined( config ) )
			// Create an instance of the SMTP Client
			res = KERNEL::MailUtils.GetSMTPSession( prgCtx,
													config.smtpServer,
													config.smtpPort,
													config.smtpssl,
													config.smtpauth,
													config.smtpUsername,
													config.smtpPassword,
													config.smtpTimeout,
													config.SMTPHELOHostName )
			
			if ( res.ok )
				mailSession = res.mailSession
			else
				ok = False
				errMsg = [WEBNOTIFY_ERRMSG.CouldNotLoadConfiguration]
			end
		end
		
		if( ok )
			res = KERNEL::MailUtils.SendMail(
								prgCtx,
								mailSession,
								toAddresses,
		 						from,
								subject,
								message,
								undefined,
								"text/html", 
								undefined,
								cc )
			return res
		end
		return Assoc{"ok":ok, "errMsg":errMsg}
	end
	
	function assoc prepareAttachments(Object prgCtx, List nodeIds)
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		Integer		special
		List 		dft_disallowedFileCharacters = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,34,35,38,39,40,41,42,47,58,59,60,62,63,92,124,126}
		List		disallowedFileCharacters = $eLink.ConfigUtil.GetKiniPref( 
			'DisallowedFileCharacters', 
			dft_disallowedFileCharacters,
			Elink::configUtil.PREF_SECTION,
			prgCtx )
		RecArray attachmentsRecArray = RecArray.Create( { 'fileName', 'displayName', 'encodingType', 'mimeType' } )
		Integer nodeId
		DAPINODE node
		DAPIVERSION	publishedVer
		String		docName, fileSpec, fileMIMEType, \
					tempDir = $eLink.ConfigUtil.PREF_TEMPDIR
		Assoc		fetchInfo, result, \
					checkVal = $eLink.configUtil.GetTempPath( tempDir )
		Object		llnode = $LLIApi.LLNodeSubsystem.GetItem( $TypeDocument )
		
		if !( checkVal.ok)	
			return assoc{ "ok":false, "data":undefined, "errMsg":checkVal.errMsg }
		end
		
		string tempPath = checkVal.tempPath
		
		for nodeId in nodeIds
			node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeId )
			if ( IsError( node ) || IsUndefined( node ) )
				retVal.ok = false
				retVal.errMsg = [eLink_ErrMsg.YouHaveAttemptedToEMailADocumentFromLivelinkHoweverTheDocumentNoLongerExists] + Str.CRLF + Str.CRLF + \
											Str.Format( [eLink_ErrMsg.UnableToFindDocument1], nodeId) + Str.CRLF
				return retVal
			end
			
			publishedVer = DAPI.GetVersion( node, DAPI.VERSION_GET_CURRENT )
			if ( IsError( publishedVer ) )
				retVal.ok = false
				retVal.errMsg = [ELINK_ERRMSG.YouHaveAttemptedToEMailADocumentFromLivelinkHoweverTheDocumentCanNotBeFetched] + Str.CRLF + Str.CRLF + \
												Str.Format( [ELINK_ERRMSG.UnableToGetTheCurrentPublishedVersionForDocument1], node.pName, nodeId ) + Str.CRLF	
				return retVal
			end
			
			// convert all special characters of the docName to underscore
			docName = node.pName
			
			for special in disallowedFileCharacters
				
				docName = Str.ReplaceAll( docName, Str.Ascii( special ), "_" )
			end
			
			// Is the extension already part of the file name??
			if ( !Str.LocateI( docName, '.' + publishedVer.pFileType ) )
				
				if ( Length( publishedVer.pFileType ) > 0 )
					
					docName += "." + publishedVer.pFileType
				elseif ( Str.Locate( publishedVer.pFileName, "." ) )
				
					docName += publishedVer.pFileName[ Str.Locate( publishedVer.pFileName, "." ) : ]
				end
			end
			
			fileSpec = Str.Format( '%1%2-%3', tempPath, System.ThreadID(), Date.MicroTick() )
			
			fetchInfo.NoAudit = True
			fetchInfo.FilePath = fileSpec
			
			// Delete the file if it already exists in the folder. This is because Document.NodeFetchVersionPre checks file.exists.
			File.Delete( fileSpec )
			
			// Fetch the version to file system.
			result = llnode.NodeFetchVersion( node, publishedVer, fetchInfo )
			
			if ( result.ok )
				
				result = llnode.NodeInfo( node )
				if ( result.ok )
					
					fileMIMEType = result.mimeType
				end
			else
				
				retVal.ok = false
				retVal.errMsg = [ELINK_ERRMSG.YouHaveAttemptedToEMailADocumentFromLivelinkHoweverTheDocumentCanNotBeFetched] + Str.CRLF + Str.CRLF + \
								Str.Format( [ELINK_ERRMSG.UnableToFetchDocument1], node.pName, nodeId ) + Str.CRLF	
				return retVal
			end
			
			// Add attachment info.
			if ( IsDefined( filespec ) && ( Length( filespec ) > 0 ) )
				
				RecArray.AddRecord( attachmentsRecArray, { filespec, docName, MailMessage.ENCODING_BASE64, fileMIMEType } )
				
			end
		end
		
		retVal.data = attachmentsRecArray
		return retVal
	end
	
	function String ReplaceTags(String message, Assoc replacementTags)
		String key
		for key in Assoc.Keys(replacementTags)
			String tagVal = Str.String(replacementTags.(key))
			message = Str.ReplaceAll(message, '%' + key + '%', tagVal)
		end
		
		return message
	end
	
	function dynamic getAdditionalParametersForRule( object prgCtx = $SSCOMMON.Utils.getAdminPrgCtx(), integer RuleID = 32 )
		
		dynamic additionalParameters = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kponotifications', 'additionalParamsSettings' )
		if( isFeature( additionalParameters, RuleID ) )
			return additionalParameters.( RuleID )
		end
		return undefined
	end
	
	function List getActionsHeaders()
		Dynamic item, headers = $KPONOTIFICATIONS.ActionSubsystem.GetItems()
		list res
		for item in headers
			if( item.fEnabled )
				Assoc itemData = Assoc.CreateAssoc()
				itemData.methodName = item.methodName
				itemData.methodID = item.methodID
				res = list.setAdd( res, itemData )
			end
		end
		
		return res
	end

	function List getServicesHeaders()
		Dynamic item, headers = $KPONOTIFICATIONS.ServiceSubsystem.GetItems()
		list res
		for item in headers
			if( item && IsNotError(item) && item.fEnabled )
				Assoc itemData = Assoc.CreateAssoc()
				itemData.methodName = item.methodName
				itemData.methodID = item.methodID
				res = list.setAdd( res, itemData )
			end
		end
		return res
	end
	
	function List getAliaceServicesHeaders()
		Dynamic item, headers = $KPONOTIFICATIONS.AliacesSubsystem.GetItems()
		list res
		for item in headers
			if( item && IsNotError(item) && item.fEnabled )
				Assoc itemData = Assoc.CreateAssoc()
				itemData.name = item.methodName
				itemData.id = item.methodID
				res = list.setAdd( res, itemData )
			end
		end
		return res
	end
	
	function List getCcValues( Object prgCtx, integer ruleID, integer nodeID = undefined, integer WorkID = undefined, integer SubWorkID = undefined, integer TaskID = undefined )
		string	sqlStr = "select * from [KPONotificationsCcMap] where [RuleID] = %1"
		sqlStr = str.format( sqlStr, ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		integer i, len = Length( res.data )
		if( !res.ok )
			return {}
		elseif( len == 0 )
			return {}
		end
		dynamic recipient
		list	eList
		for( i = 1; i<=len; i += 1 )
			recipient = res.data[i]
			switch( recipient.Type )
				case 'group', 'user'
					if( recipient.Type == 'group' )
						eList = List.SetUnion( eList, .getEmailsOfGroup( prgCtx, recipient.GroupID ) )
					elseif( recipient.Type == 'user' )
						eList = List.SetUnion( eList, .getEmailsOfUser( prgCtx, recipient.UserID ) )
					end
				end
				case 'attribute'
					
					if( nodeID && !WorkID)
						DAPINODE node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
						if ( !isError( node ) )
							switch ( recipient.AttrSource )
								case 'owner'
									eList = List.SetUnion( eList, .getEmailsOfAttribute( prgCtx, node.pVolumeID, recipient.CatID, recipient.AttrID ) )
								end
								case 'parent'
									eList = List.SetUnion( eList, .getEmailsOfAttribute( prgCtx, node.pParentID, recipient.CatID, recipient.AttrID ) )
								end
								case 'object'
									eList = List.SetUnion( eList, .getEmailsOfAttribute( prgCtx, node.pID, recipient.CatID, recipient.AttrID ) )
								end
							end
						end
					else
						
						eList = List.SetUnion( eList, .getEmailsOfWFAttribute( prgCtx, WorkID, SubWorkID, TaskID, recipient.AttrID ) )
					end
				end
				case 'service'
					//recipient.ServiceID
					List allServices = $KPONOTIFICATIONS.ServiceSubsystem.GetItems()
					Object	service
					for service in allServices
						if( service.methodID == recipient.ServiceID )
							Assoc serviceData = service.Execute( prgCtx, nodeID, ruleID )
							if( serviceData.ok )
								eList = List.SetUnion( eList, serviceData.data )
							end
						end
					end
				end
				case 'email'
					eList = List.SetAdd( eList, Assoc{ "email":recipient.eMail, "recipientName": recipient.eMail} )
				end
			end
		end
		List ret
		list unsubscribeEmails = .getUnsubscribeEmails( prgCtx, ruleID )
		for( i = 1; i<=Length( eList ); i+=1 ) 
			if( ( Str.Lower( eList[i].email ) in unsubscribeEmails ) <= 0 )
				ret = List.SetAdd( ret, eList[i].email )
			end
		end
		return ret
	end
	
	function Assoc findRecipientsByRuleForSJ(	Object prgCtx, integer ruleID )
		
		string	sqlStr = "select * from [KPONotificationsRecipientsMap] where [RuleID] = %1"
		sqlStr = str.format( sqlStr, ruleID )
		Assoc	ret, res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		integer i, len = Length( res.data )
		
		if( !res.ok )
			return res
		elseif( len == 0 )
			return Assoc{"ok":false, "errMsg":"Recipients are not set." }
		end
		
		dynamic recipient
		list eList
		
		ret.data = Assoc.CreateAssoc()
		
		eList = {}
		
		for( i = 1; i<=len; i += 1 )
			recipient = res.data[i]
			
			switch( recipient.Type )
				
				case 'group', 'user'
					if( recipient.Type == 'group' )
						eList = List.SetUnion( eList, .getEmailsOfGroup( prgCtx, recipient.GroupID ) )
					elseif( recipient.Type == 'user' ) 
						eList = List.SetUnion( eList, .getEmailsOfUser( prgCtx, recipient.UserID ) )
					end
				end
				case 'service'
					//recipient.ServiceID
					List allServices = $KPONOTIFICATIONS.ServiceSubsystem.GetItems()
					Object	service
					for service in allServices
						if( service.methodID == recipient.ServiceID )
							Assoc serviceData = service.Execute( prgCtx, undefined, ruleID )
							if( serviceData.ok )
								eList = List.SetUnion( eList, serviceData.data )
							end
						end
					end
				end
				case 'email'
					eList = List.SetAdd( eList, Assoc{ "email":recipient.eMail, "recipientName": recipient.eMail} )
				end
			end
		end
		
		if( Length( eList ) == 0 )
			Assoc	headersData	= $KPONOTIFICATIONS.Utils.getAllRulesHeaders( prgCtx )
			RecArray	headers = headersData.data
			integer hLen = Length( headers )
			for( i = 1; i<=hLen; i += 1 ) 
				if( headers[i].ID == ruleID )
					if( headers[i].isRecipientsNull )
						eList = List.SetAdd( eList, Assoc{ "email":headers[i].isRecipientsNull, "recipientName": "empty" } )
					end
					break
				end
			end	
		end
		ret.data.( "jobRecipients" ) = Assoc{ "emails": eList }
		ret.ok = true
		
		return ret
	end
	
	function Assoc findRecipientsByRuleForCJ(	Object prgCtx, Record rec,
								integer ruleID )
		string	sqlStr = "select * from [KPONotificationsRecipientsMap] where [RuleID] = %1"
		sqlStr = str.format( sqlStr, ruleID )
		Assoc	ret, res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		integer i, len = Length( res.data )
		
		if( !res.ok )
			return res
		elseif( len == 0 )
			return Assoc{"ok":false, "errMsg":"Recipients are not set." }
		end
		
		dynamic recipient
		list eList
		
		ret.data = Assoc.CreateAssoc()
		
		eList = {}
		
		for( i = 1; i<=len; i += 1 )
			recipient = res.data[i]
			
			switch( recipient.Type )
				
				case 'attribute'
						
					switch ( recipient.AttrSource )
						case 'owner'
							eList = List.SetUnion( eList, .getEmailsOfAttribute( prgCtx, rec.OwnerID, recipient.CatID, recipient.AttrID ) )
						end
						case 'parent'
							eList = List.SetUnion( eList, .getEmailsOfAttribute( prgCtx, rec.ParentID, recipient.CatID, recipient.AttrID ) )
						end
						case 'object'
							eList = List.SetUnion( eList, .getEmailsOfAttribute( prgCtx, rec.DataID, recipient.CatID, recipient.AttrID ) )
						end
					end
				end
				case 'group', 'user'
					if( recipient.Type == 'group' )
						eList = List.SetUnion( eList, .getEmailsOfGroup( prgCtx, recipient.GroupID ) )
					elseif( recipient.Type == 'user' ) 
						eList = List.SetUnion( eList, .getEmailsOfUser( prgCtx, recipient.UserID ) )
					end
				end
				case 'service'
					//recipient.ServiceID
					List allServices = $KPONOTIFICATIONS.ServiceSubsystem.GetItems()
					Object	service
					for service in allServices
						if( service.methodID == recipient.ServiceID )
							Assoc serviceData = service.Execute( prgCtx, rec.DataID, ruleID )
							if( serviceData.ok )
								eList = List.SetUnion( eList, serviceData.data )
							end
						end
					end
				end
				case 'email'
					eList = List.SetAdd( eList, Assoc{ "email":recipient.eMail, "recipientName": recipient.eMail} )
				end
			end
		end
		
		if( Length( eList ) == 0 )
			Assoc	headersData	= $KPONOTIFICATIONS.Utils.getAllRulesHeaders( prgCtx )
			RecArray	headers = headersData.data
			integer hLen = Length( headers )
			for( i = 1; i<=hLen; i += 1 ) 
				if( headers[i].ID == ruleID )
					if( headers[i].isRecipientsNull )
						eList = List.SetAdd( eList, Assoc{ "email":headers[i].isRecipientsNull, "recipientName": "empty" } )
					end
					break
				end
			end	
		end
		ret.data.( "jobRecipients" ) = Assoc{ "emails": eList }
		ret.ok = true
		
		return ret
	end
	
	function Assoc findRecipientsByRule(	Object prgCtx,
											integer ruleID,
											RecArray dataRecords )
		record dataRec
		string	sqlStr = "select * from [KPONotificationsRecipientsMap] where [RuleID] = %1"
		sqlStr = str.format( sqlStr, ruleID )
		Assoc	ret, res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		integer i, k, len = Length( res.data ), rLen = Length( dataRecords )
		
		if( !res.ok )
			return res
		elseif( len == 0 )
			return Assoc{"ok":false, "errMsg":"Recipients are not set." }
		end
		
		dynamic recipient
		list eList
		
		ret.data = Assoc.CreateAssoc()
		for( k = 1; k <= rLen; k += 1 )
			dataRec = dataRecords[k]
			assoc serviceExtraData = assoc{"dataForRule": dataRec}
			
			eList = {}
			dynamic dataKey = dataRec.DataID 
			boolean isWFRule = ( isDefined( dataRec.WorkID ) && dataRec.WorkID > 0 )
			
			if( isWFRule )
				dataKey = { dataRec.WorkID, dataRec.SubWorkID, dataRec.TaskID }
			end
			for( i = 1; i<=len; i += 1 )
				recipient = res.data[i]
				
				switch( recipient.Type )
					
					case 'group', 'user'
						if( recipient.Type == 'group' )
							eList = List.SetUnion( eList, .getEmailsOfGroup( prgCtx, recipient.GroupID ) )
						elseif( recipient.Type == 'user' ) 
							eList = List.SetUnion( eList, .getEmailsOfUser( prgCtx, recipient.UserID ) )
						end
					end
					case 'wfstep'
						eList = List.SetUnion( eList, .getEmailsOfWFStep( prgCtx, dataRec.WorkID, dataRec.TaskID ) )
					end
					case 'attribute'
						
						if( isWFRule )
							eList = List.SetUnion( eList, .getEmailsOfWFAttribute( prgCtx, dataRec.WorkID, dataRec.SubWorkID, dataRec.TaskID, recipient.AttrID ) )
						else
							switch ( recipient.AttrSource )
								case 'owner'
									eList = List.SetUnion( eList, .getEmailsOfAttribute( prgCtx, dataRec.OwnerID, recipient.CatID, recipient.AttrID ) )
								end
								case 'parent'
									eList = List.SetUnion( eList, .getEmailsOfAttribute( prgCtx, dataRec.ParentID, recipient.CatID, recipient.AttrID ) )
								end
								case 'object'
									eList = List.SetUnion( eList, .getEmailsOfAttribute( prgCtx, dataRec.DataID, recipient.CatID, recipient.AttrID ) )
								end
							end
						end
					end
					case 'service'
						//recipient.ServiceID
						List allServices = $KPONOTIFICATIONS.ServiceSubsystem.GetItems()
						Object	service
						for service in allServices
							if( service.methodID == recipient.ServiceID )
								Assoc serviceData = (IsFeature(service, "isExtraExecute") && service.isExtraExecute) ? 
									service.ExtraExecute( prgCtx, dataRec.DataID, ruleID, serviceExtraData ) :
									service.Execute( prgCtx, dataRec.DataID, ruleID )
								if( serviceData.ok )
									eList = List.SetUnion( eList, serviceData.data )
								end
							end
						end
					end
					case 'email'
						eList = List.SetAdd( eList, Assoc{ "email":recipient.eMail, "recipientName": recipient.eMail} )
					end
				end
			end
			
			if( Length( eList ) == 0 )
				Assoc	headersData	= $KPONOTIFICATIONS.Utils.getAllRulesHeaders( prgCtx )
				RecArray	headers = headersData.data
				integer hLen = Length( headers )
				for( i = 1; i<=hLen; i += 1 ) 
					if( headers[i].ID == ruleID )
						if( headers[i].isRecipientsNull )
							eList = List.SetAdd( eList, Assoc{ "email":headers[i].isRecipientsNull, "recipientName": "empty" } )
						end
						break
					end
				end	
			end
			ret.data.( dataKey ) = Assoc{ "nodeRec": dataRec, "emails": eList }
		end
		ret.ok = true
		
		return ret
	end
	
	function string getServiceAliaceData( object prgCtx, integer serviceID, integer nodeID, integer RuleID, assoc extraData )
		string ret = "Error getting aliace data."
		dynamic item, headers = $KPONOTIFICATIONS.AliacesSubsystem.GetItems()
		for item in headers
			if( item.fEnabled && item.methodID == serviceID )
				assoc res = item.Execute( prgCtx, nodeID, RuleID, extraData )
				if( res.ok )
					return res.data
				else
					return res.errMsg
				end
				break
			end
		end
		
		return ret
	end
	
	function Assoc getAliacesValues(
		Object prgCtx,
		integer ruleID,
		string unsubscribeBody = '',
		integer nodeID = undefined,
		integer WorkID = undefined,
		integer SubWorkID = undefined,
		integer TaskID = undefined,
		dynamic DateInitiated = undefined,
		dynamic Map_Title = undefined,
		integer PerformerID = undefined,
		string Task_Title = undefined )
		
		boolean isWFRule = ( WorkID > 0 ) ? !!true : !!false
		Object		wapiCtx
		Dynamic		r, taskInfo, performerPrgCtx
		integer		_performerID
		RecArray	_performerRec
		string		performerName
		assoc		resPrgCtx, packagesData
		boolean		attrsPacckageIsFind = false
		recarray	WFCommentsData = RecArray.Create( {"Performer", "Comment"} )
		
		if( isWFRule )
			
			wapiCtx = prgCtx.WSession()
			taskInfo = wapiCtx.LoadTaskStatus( \
							WorkID, \
							SubWorkID, \
							TaskID )
			_performerID = taskInfo[1].SubWorkTask_PerformerID
			
			if IsDefined(_performerID)
				_performerRec = UAPI.getByID( prgCtx.uSession().fSession, _performerID )
				if( length( _performerRec ) <= 0 )
					return assoc{"ok":false, "errMsg":"Can't find performer for step."}
				end
				performerName = _performerRec[ 1 ].Name
			else
				boolean isOrchestraStep
				if taskInfo[1].MapTask_Type == 1 && taskInfo[1].MapTask_SubType == 101
					isOrchestraStep = true
				end
				if !isOrchestraStep
					return assoc{"ok": false, "errMsg": "Performer for step is empty."}
				end
				performerName = "Admin"
			end
			

			resPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( performerName )
			if( resPrgCtx.ok )
				performerPrgCtx = resPrgCtx.pSession
			else
				return assoc{"ok":false, "errMsg":"Can't get performer session."}
			end
			packagesData = $KPOJOC.WFUtils.GetWorkPackages( performerPrgCtx, WorkID, SubWorkID, TaskID )
			if( !packagesData.ok )
				// Fallback
				assoc taskPackagesRes = .getTaskPackages(performerPrgCtx, WorkID, SubWorkID, TaskID)
				if !taskPackagesRes.ok
					return assoc{
						"ok": false,
						"errMsg": "Can't find work packages. " + Str.String(taskPackagesRes.errMsg)
					}
				end
				packagesData.data = taskPackagesRes.value
			end
			
			integer k =1
			for ( k = 1; k<=Length( packagesData.data ); k+=1 )
				r = packagesData.data[ k ]
				Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
				if ( IsDefined( dataType ) && dataType.OSName == 'WFAttributes' )
					attrsPacckageIsFind = true
				end
				if ( IsDefined( dataType ) && dataType.OSName == 'WFComments' )
					recarray allComments = ( length( r.USERDATA ) > 1 ) ? r.USERDATA[2] : RecArray.Create( {} )
					dynamic c
					for c in allComments 
						RecArray.AddRecord( WFCommentsData, {c.USERNAME, c.COMMENTS } ) 
					end
				end
			end
		end
		
		Assoc ret = Assoc.CreateAssoc()
		ret.data = Assoc.CreateAssoc()
		Assoc aliacesData = .getAliacesByRule( prgCtx, ruleID )
		if( !aliacesData.ok || length( aliacesData.data) <= 0 )
			return aliacesData
		end
		integer i
		string sqlStr = "select * from [KPONotificationsAttrsMap] where [ID] in %1"
		sqlStr = str.format( sqlStr, '(' + Str.Join( aliacesData.data, ',') + ')' )
		
		Assoc	needAliacesData	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		assoc serviceExtraData = assoc{"taskInfo": taskInfo}
		
		DAPINODE node
		if( isDefined( nodeID ) )
			
			node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
			if( needAliacesData.ok )
				list defineDocCategories 
				Dynamic llnode, attrData, fAttrData, cat, attr, fAttrDefData
				Assoc nodeData
				if( !isWFRule )
					if ( IsNotError( node ) && IsDefined( node ) )
						llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
						nodeData = llnode.NodeCategoriesGet( node )
					end
					if( nodeData.OK )
						attrData = nodeData.AttrData
						fAttrData = attrData.fData
						fAttrDefData = attrData.fDefinitions
						defineDocCategories = nodeData.AttrData.AttrGroupList()
					else
						return nodeData
					end
				end
				dynamic attrValue
				ret.data = Assoc.CreateAssoc()
				integer catID, attrID
				for( i = 1; i <= Length( needAliacesData.data ); i+=1 )
					string	aliaceName = needAliacesData.data[i].NickName
					string aliaceType = needAliacesData.data[i].AliaceType 
					switch ( aliaceType )
						case 'service'
							ret.data.( aliaceName ) = .getServiceAliaceData( prgCtx, needAliacesData.data[i].ServiceID, nodeID, RuleID, serviceExtraData )
						end
						case 'wfattribute'
							attrID = needAliacesData.data[i].AttrID
							dynamic values, child
							if( attrsPacckageIsFind )
								dynamic uData = r.USERDATA
								values = uData.Content.RootSet.ValueTemplate.Values[ 1 ]
								integer attrType
								for child in uData.Content.RootSet.Children
									
									if ( child.ID == AttrID )
										attrValue = values.( child.ID ).Values[1]
										attrType = child.Type
										ret.data.( aliaceName ) = attrValue
										break
									end
								end
								if( attrType)
									switch ( attrType )
										case 670, 5 //(boolean)
											attrValue = Str.String( attrValue )
											ret.data.( aliaceName ) = attrValue
										end
										case 630, -7, 13, 10058	//(date) date
											ret.data.( aliaceName ) = ( attrValue ) ? Date.DateToString( values.( child.ID ).Values[1], "%Y-%m-%d" ) : ""
										end
										case 615, 614, 14, 19 // user, UserOfGroup
											string userFullName
											if( attrValue )
												RecArray u = UAPI.getByID( prgCtx.uSession().fSession, attrValue )
												string	lName = (u[1].LastName)?u[1].LastName:"",
														fName= (u[1].FirstName)?u[1].FirstName:""
														
												userFullName = lName + ", " + fName + " (" + u[1].Name + ")"
											end
											ret.data.( aliaceName ) = userFullName
										end
										case 641, 640, 642, 2, 12 //(indeger) documentlink, integer, SecurityTemplate, user, UserOfGroup
											attrValue = Str.String( attrValue )
											ret.data.( aliaceName ) = attrValue
										end
										case 10890, -4 //(real) real
											attrValue = Str.String( attrValue )
											ret.data.( aliaceName ) = attrValue
										end
										case 680, 652, 651, 11 //(long string) StringMultiLine, StringClassificationPath, StringMultiLine
											attrValue = Str.String( attrValue )
											ret.data.( aliaceName ) = attrValue
										end
										case 660, 650, 616, 691, 690, -1, 10, 10888 //(string) SAPRequestStringField, string, StringPopup, SystemName, docnumber
											attrValue = Str.String( attrValue )
											ret.data.( aliaceName ) = attrValue
										end
										case 600, 601
											//List dV = $KPODICTIONARIES.Utils.getDisplayValue( prgCtx, attrDef.DictionaryID, attrDef.DictionaryTableName, attrDef.CurrentPrimaryKey, attr.Values )
											ret.data.( aliaceName ) = "UNDEFINED"//dV[1]
										end
									end
								end
							end
						end
						case 'attribute'
							catID = needAliacesData.data[i].CatID
							attrID = needAliacesData.data[i].AttrID
							//,aliaceId = needAliacesData.data[i].ID,
							//,attrType = needAliacesData.data[i].AttrType
							boolean curAttrIsFind = false
							for cat in defineDocCategories
								Dynamic catDefs = fAttrDefData.( cat )
								if ( IsDefined( fAttrData.( cat ) ) && catID == cat[1] )
									for attr in fAttrData.( cat ).Values[1]
										
										if( attr.ID == attrID )
											dynamic a, attrDef
											for a in catDefs.children
												if(a.ID == attr.ID )
													attrDef = a
													break
												end
											end
											
											switch ( attrDef.Type )
												case 670, 5 //(boolean)
													attrValue = Str.String( attr.Values[1] )
													ret.data.( aliaceName ) = attrValue
												end
												case 630, -7, 13, 10058	//(date) date
													ret.data.( aliaceName ) = ( attr.Values[1] ) ? Date.DateToString( attr.Values[1], "%Y-%m-%d" ) : ""
												end
												
												case 615, 614, 19, 14 // user, UserOfGroup
													attrValue = attr.Values[1]
													string userFullName
													if( attrValue )
														RecArray u = UAPI.getByID( prgCtx.uSession().fSession, attrValue )
														string	lName = (u[1].LastName)?u[1].LastName:"",
																fName= (u[1].FirstName)?u[1].FirstName:""
																
														userFullName = lName + ", " + fName + " (" + u[1].Name + ")"
													end
													ret.data.( aliaceName ) = userFullName
												end
												case 641, 640, 642, 2, 12 //(indeger) documentlink, integer, SecurityTemplate, user, UserOfGroup
													attrValue = Str.String( attr.Values[1] )
													ret.data.( aliaceName ) = attrValue
												end
												case 10890, -4 //(real) real
													attrValue = Str.String( attr.Values[1] )
													ret.data.( aliaceName ) = attrValue
												end
												case 680, 652, 651, 11 //(long string) StringMultiLine, StringClassificationPath, StringMultiLine
													attrValue = Str.String( attr.Values[1] )
													ret.data.( aliaceName ) = attrValue
												end
												case 660, 650, 616, 691, 690, -1, 10, 10888 //(string) SAPRequestStringField, string, StringPopup, SystemName, docnumber
													attrValue = Str.String( attr.Values[1] )
													ret.data.( aliaceName ) = attrValue
												end
												case 600, 601
													List dV = $KPODICTIONARIES.Utils.getDisplayValue( prgCtx, attrDef.DictionaryID, attrDef.DictionaryTableName, attrDef.CurrentPrimaryKey, attr.Values )
													ret.data.( aliaceName ) = dV[1]
												end
											end 
											curAttrIsFind = true 
											break
										end
									end
									if( curAttrIsFind )
										break
									end
								end
							end	
						end
					end //switch
				end // for 
			else
				ret.data = Assoc{"ok":true,"ObjectLink":"", "Unsubscribe":""} 
			end
		end
		
		// + Based Aliaces 
		string url = .getFrontURL()
		
		if( WorkID )
			ret.data.( 'MapTitle' ) = ( Map_Title ) ? Map_Title : ""
			ret.data.( 'Task_Title' ) = ( Task_Title ) ? Task_Title : ""
			ret.data.( 'DateInitiated' ) = ( DateInitiated ) ? Date.DateToString( DateInitiated, "%Y-%m-%d" ) : "" //DateInitiated
			if ( PerformerID )
				RecArray performerRec = UAPI.getByID( prgCtx.uSession().fSession, performerID )
				string pname = ( ( performerRec[1].FirstName ) ? performerRec[1].FirstName : "" ) + " " + ( ( performerRec[1].MiddleName ) ? performerRec[1].MiddleName : "" )
				ret.data.( 'PerformerName' ) = pname
			end
			string taskTitle = ( Task_Title ) ? Task_Title : Str.Format("%1", TaskID)
			ret.data.( 'TaskLinkSmartUI' ) = "<a href=""" + url + Str.Format("/OTCS/livelink.exe/app/processes/%1/%2/%3", WorkID, SubWorkID, TaskID) + """>" + taskTitle + "</a>"
			ret.data.( 'TaskLink' ) = "<a href=""" + url + Str.Format("/OTCS/livelink.exe?func=work.EditTaskHeader&workid=%1&subworkid=%2&taskid=%3", WorkID, SubWorkID, TaskID) + "&nexturl=%2Fotcs%2Fcs%2Eexe%3Ffunc%3DPersonal%2EAssignments" + """>" + taskTitle + "</a>"
			//recarray WFCommentsData = RecArray.Create( {"Performer", "Comment"} )
			ret.data.( 'WFComments' ) = ""
			if( length( WFCommentsData ) > 0 )
				dynamic _c
				string commentsTbl ="</br><table cellpadding='0' cellspacing='0' border='0' width='100%'>"
				for _c in WFCommentsData
					commentsTbl += "<tr>"
					commentsTbl += "<td>"
					commentsTbl += _c.Performer
					commentsTbl += "</td>"
					commentsTbl += "<td>"
					commentsTbl += _c.Comment
					commentsTbl += "</td>"
					commentsTbl += "</tr>"
				end
				commentsTbl += "</table></br>"
				ret.data.( 'WFComments' ) = commentsTbl
			end
		end
		
		if( isDefined( node ) && !isError( node ) )
			if( node.pSubType in { 144 } )
				ret.data.( 'EcmDirectLink' ) = "<a href=""" + url + "/OTCS/livelink.exe?func=ll&objId=" + Str.String( Math.Abs( nodeID ) ) + "&objAction=overview" + """>"+node.pName+"</a>"
				ret.data.( 'DocName' ) = node.pName
			else
				ret.data.( 'EcmDirectLink' ) = "<a href=""" + url + "/OTCS/livelink.exe?func=ll&objId=" + Str.String( Math.Abs( nodeID ) ) + "&objAction=browse" + """>"+node.pName+"</a>"
			end
			ret.data.( 'ObjectLink' ) = "<a href=""" + "https://unilink.kio.kz/overview/" + Str.String( Math.Abs( nodeID ) ) + """>" + node.pName + "</a>"
			ret.data.( 'TaskLink' ) = "<a href=""" + url + "/OTCS/livelink.exe?func=ll&objId=" + Str.String( Math.Abs( nodeID ) ) + "&objAction=BrowseTask&sorttasks=name" + """>" + node.pName + "</a>"
			DAPINODE parentNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( node.pPARENTID ) )
			if( IsNotError( parentNode ) )
				ret.data.( 'TaskLink' ) = "<a href=""" + url + "/OTCS/livelink.exe?func=ll&objId=" + Str.String( Math.Abs( nodeID ) ) + "&objAction=BrowseTask&sorttasks=name&nexturl=%2Fotcs%2Fcs%2Eexe%3Ffunc%3Dll%26objId%3D" + Str.String( Math.Abs( node.pPARENTID ) ) + "%26objAction%3DBrowseTaskList" + """>" + node.pName + "</a>"
				ret.data.( 'ParentLink' ) = "<a href=""" + "https://unilink.kio.kz/overview/" + Str.String( Math.Abs( node.pPARENTID ) ) + """>" + parentNode.pName + "</a>"
				ret.data.( 'ParentName' ) = parentNode.pName
			end
			DAPINODE ownerNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs( node.pVOLUMEID ) )
			if( IsNotError( ownerNode ) )
				ret.data.( 'OwnerLink' ) = "<a href=""" + "https://unilink.kio.kz/overview/" + Str.String( Math.Abs( node.pVOLUMEID ) ) + """>" + ownerNode.pName + "</a>"
			end
			RecArray user = UAPI.getByID( prgCtx.uSession().fSession, node.pCREATEDBY )
			string	lastName	= (user[1].LastName)?user[1].LastName:"",
					firstName	= (user[1].FirstName)?user[1].FirstName:""
			ret.data.( 'CreatedBy' ) = lastName + ", " + firstName	
		end
		
		ret.data.( 'CurrentDate' ) = Date.DateToString( Date.Now(), "%Y-%m-%d" )
		ret.data.( 'Unsubscribe' ) = "<a href=""" + url + "/OTCS/livelink.exe?func=kponotifications.Unsubscribe&RuleID=" + Str.String( Math.Abs( ruleID ) ) + """>"+unsubscribeBody+"</a>"
		ret.ok = true
		
		return ret
	end
	
	function List getEmailsOfWFStep( Object prgCtx, integer WorkID, integer TaskID, integer SubWorkID = undefined)
		Object		wapiCtx = prgCtx.WSession()
		
		if !IsDefined(SubWorkID)
			SubWorkID = WorkID
		end
		
		Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
										WorkID, \
										SubWorkID, \
										TaskID )
		integer performerID = taskInfo[1].SubWorkTask_PerformerID
		if IsUndefined(performerID)
			return {}
		end
		RecArray performerRec = UAPI.getByID( prgCtx.uSession().fSession, performerID )
		
		// -- Proxy user
		Integer proxyID = 0
		RecArray proxys = UAPI.ListUserProxysByID( prgCtx.uSession().fSession, performerID )
		if ( IsNotError( proxys ) && Length( proxys ) > 0 )
			proxyID = proxys[1].proxyID
			if proxyID != 0
				performerRec = UAPI.getByID( prgCtx.uSession().fSession, proxyID )
			end
		end
		//--
		if( length( performerRec ) > 0 )
			
			if( IsDefined(performerRec[ 1 ].MailAddress))
				return { Assoc{ "email":performerRec[1].MailAddress,
								"recipientName": ((performerRec[1].LastName)?performerRec[1].LastName:"") + " " + ((performerRec[1].FirstName)?performerRec[1].FirstName:"") + "( " + performerRec[1].Name + " )",
								"userID": performerID,
								"proxyID": proxyID} }
			else
				return .getEmailsOfGroup(prgCtx, performerRec[1].Id)
			end
			
		end
		
		return {}
	end
	
	function List getEmailsOfWFAttribute( Object prgCtx, integer WorkID , integer SubWorkID, integer TaskID, integer AttrID )
		Object		wapiCtx = prgCtx.WSession()
		Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
										WorkID, \
										SubWorkID, \
										TaskID )
		list eList
		integer performerID = taskInfo[1].SubWorkTask_PerformerID
		RecArray performerRec = UAPI.getByID( prgCtx.uSession().fSession, performerID )
		if( length( performerRec ) > 0 && performerRec[ 1 ].MailAddress )
			string performerName = performerRec[ 1 ].Name
			assoc resPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( performerName )
			object performerPrgCtx
			if( resPrgCtx.ok )
				performerPrgCtx = resPrgCtx.pSession
			else
				return eList
			end
			
			assoc packagesData = $KPOJOC.WFUtils.GetWorkPackages( performerPrgCtx, WorkID, WorkID, TaskID )
			if( !packagesData.ok ) 
				return eList
			end
			
			dynamic r, values, child
			boolean attrsPacckageIsFind = false
			integer i =1
			for ( i = 1; i<=Length( packagesData.data ); i+=1 )
				r = packagesData.data[ i ]
				Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
				if ( IsDefined( dataType ) && dataType.OSName == 'WFAttributes' )
					attrsPacckageIsFind = true
					break
				end
			end
			if( attrsPacckageIsFind )
				dynamic uData = r.USERDATA
				values = uData.Content.RootSet.ValueTemplate.Values[ 1 ]
				dynamic attrValue, attrType
				for child in uData.Content.RootSet.Children
					if ( child.Type == 11 && child.ID == AttrID )
						attrValue = values.( child.ID ).Values[1]
						attrType = child.Type
						break
					end
				end
				switch ( attrType )
					case 615, 614, 14, 19
						if( attrValue )
							string usql = " select * from KUAF where ID = %1"
							usql = str.format( usql, attrValue )
							Assoc uRes = $SSCOMMON.Utils.execSQL( prgCtx, this, usql, true )
							if( uRes.ok && Length( uRes.data ) > 0 )
								if( uRes.data[1].Type == 1)
									eList = .getEmailsOfGroup( prgCtx, attrValue )
								end
								if( uRes.data[1].Type == 0)
									eList = .getEmailsOfUser( prgCtx, attrValue )
								end
							end
						end
					end
				end
			end
		end
		
		return eList
	end
	
	function List getEmailsOfAttribute( Object prgCtx, integer nodeID, integer catID, integer attrID )
		list eList, defineDocCategories
		DAPINODE node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
		Dynamic llnode, attrData, fAttrData, cat, attr, attrValue
		Assoc nodeData
		integer attrType
		boolean attrsIsFind = false
		if ( IsNotError( node ) && IsDefined( node ) )
			llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			nodeData = llnode.NodeCategoriesGet( node )
		end
		if( nodeData.OK )
			attrData = nodeData.AttrData
			fAttrData = attrData.fData
			defineDocCategories = nodeData.AttrData.AttrGroupList()
			attrsIsFind = true
		else
			return eList
		end
		if( attrsIsFind )
			boolean attrIsFind = false
			for cat in defineDocCategories
				if ( IsDefined( fAttrData.( cat ) ) && catID == cat[1] )
					attrIsFind = false
					for attr in fAttrData.( cat ).Values[1]
						if( attr.ID == attrID )
							attrValue = attr.Values[1]
							attrIsFind = true
							break
						end
					end
					if( attrIsFind )
						break
					end
				end
			end
			if( attrIsFind )
				List attrDefs = attrData.fDefinitions.( cat ).Children
				for attr in attrDefs
					if( attr.ID == attrID )
						attrType = attr.Type
					end
				end
			end
		else
			return eList
		end
		
		switch ( attrType )
			case 615, 614, 14, 19
				if( attrValue )
					string usql = " select * from KUAF where ID = %1"
					usql = str.format( usql, attrValue )
					Assoc uRes = $SSCOMMON.Utils.execSQL( prgCtx, this, usql, true )
					if( uRes.ok && Length( uRes.data ) > 0 )
						if( uRes.data[1].Type == 1)
							eList = .getEmailsOfGroup( prgCtx, attrValue )
						end
						if( uRes.data[1].Type == 0)
							eList = .getEmailsOfUser( prgCtx, attrValue )
						end
					end
				end
			end
			//TEM 10.07.2023 added text requisites
			case 610, 616, 650, 690, 10887, 691, 10131, 10, 631, 660, -18, 632, -1, 10888
				if( attrValue )
					List emails
					Dynamic email
					
					emails = Str.Elements( attrValue, ';' )
					for email in emails
						eList = List.SetAdd( eList, Assoc{ "email":email, "recipientName":email })
					end
				end
			end
		end
		return eList
	end
	
	function List getEmailsOfGroup( Object prgCtx, integer id )
		list eList
		dynamic u, usersData
		usersData = UAPI.ChildrenListByID( prgCtx.USession().fSession, id )
		if( usersData && Length( usersData ) > 0 )
			for u in usersData
				if( u.MailAddress )
					eList = List.SetAdd( eList, Assoc{ "email":u.MailAddress, "recipientName": ((u.LastName)?u.LastName:"") + " " + ((u.FirstName)?u.FirstName:"") + "( " + u.Name + " )"} )
				end
			end
		end
		
		return eList
	end
	
	function List getEmailsOfUser( Object prgCtx, integer id )
		list eList
		dynamic usersData
		usersData = UAPI.GetUserByID( prgCtx.USession().fSession, id )
		if( usersData && Length( usersData ) > 0 )
			
			if( usersData[1].MailAddress )
				eList = List.SetAdd( eList, Assoc{ "email":usersData[1].MailAddress, "recipientName": ((usersData[1].LastName)?usersData[1].LastName:"") + " " + ((usersData[1].FirstName)?usersData[1].FirstName:"") + "( " + usersData[1].Name + " )"} )
			end
		end
		return eList
	end
	
	function Assoc getSearchingSql( Object prgCtx, integer ruleID, dynamic header = undefined )
		
		date nextTime
		if( header )
			nextTime = Date.NextTime( Date.Now(), header.MinuteMask, header.HourMask, header.DayMask )
		end
		
		string sqlHeader = "with DTreeData as " +
				"( " +
				"select dt.DataID, dt.ParentID, dt.OwnerID, dt.Name, dt.SubType from DTree dt " +
				"), " +
				"attrsMaxVers as " +
				"( " +
				"select ad.ID, MAX(ad.VerNum) VerNum from LLAttrData ad " +
				"group by ad.ID " +
				"), " +
				"defAttrsMaxVers as " +
				"( " +
				"select ad.ID, MAX(ad.DefVerN) DefVerN from LLAttrData ad " +
				"group by ad.ID " +
				")"
		Assoc conditionsData = .GetConditionsForRule( prgCtx, ruleID )
		integer len = Length( conditionsData.data )
		if( !conditionsData.ok )
			 return conditionsData 
		elseif( len == 0 )
			return Assoc{"ok":false, "errMsg":"No search terms are set." }
		end
		// Grouping conditions. One group is one condition.
		List conditions = .groupConditions( conditionsData.data )
		Integer i, k = 1
		Assoc	condition
		Assoc	requestParts = Assoc.CreateAssoc()
		len = Length( conditions )
		for( i = 1; i<=len; i += 1 )
			
			Record rec
			condition = conditions[i]
			Boolean isGroup = condition.isGroup;
			integer j, rLen = Length( condition.records )
			for( j = 1; j<=rLen; j += 1 )
				
				requestParts.(k) = Assoc.CreateAssoc()
				rec = condition.records[j]
				String recOperand = rec.Operand
				string valueStr
				switch ( rec.ConditionType )
					case 'objectType'
						requestParts.(k).('join') = ''
						requestParts.(k).('where') = " dt.SubType = " + Str.String( rec.SubType ) + ' '
					end
					case 'parent' // root
						requestParts.(k).('join') = str.format(" left join DTreeAncestors an%1 on an%1.AncestorID = " + Str.String( rec.ParentID ) + " and dt.DataID = an%1.DataID ", k )
						requestParts.(k).('where') = str.format(" an%1.AncestorID is not null ", k )
						
						/*if (!isGroup && recOperand == 'AND')
							
							requestParts.(k).('join') = str.format(" left join DTreeAncestors an%1 on an%1.AncestorID = " + Str.String( rec.ParentID ) + " and dt.DataID = an%1.DataID ", k )
							requestParts.(k).('where') = str.format(" an%1.AncestorID is not null ", k )
							requestParts.(k).('join') = requestParts.(k).('join') + "and" + requestParts.(k).('where')
							requestParts.(k).('where') = " ( 2 = 2 ) "
						else
							
							requestParts.(k).('join') = str.format(" left join DTreeAncestors an%1 on an%1.AncestorID = " + Str.String( rec.ParentID ) + " and dt.DataID = an%1.DataID ", k )
							requestParts.(k).('where') = str.format(" an%1.AncestorID is not null ", k )
						end*/
					end
					case 'classification'
						requestParts.(k).('join') = " left join LLClassify cl%1 on cl%1.ID = dt.DataID and cl%1.Status='accepted'" + ' '
						requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex )
						//
						requestParts.(k).('where') = " cl%1.CID = %2" + ' '
						requestParts.(k).('where') = Str.format( requestParts.(k).( 'where' ), rec.tableIndex, rec.ClassificationID )
						
						if (!isGroup && (recOperand == 'AND' || recOperand == ''))
							
							requestParts.(k).('join') = requestParts.(k).('join') + "and" + requestParts.(k).('where')
							requestParts.(k).('where') = " ( 2 = 2 ) "
						end
					end
					case 'SQL'
						requestParts.(k).('join') = ' ' + rec.fromSQL + ' '
						requestParts.(k).('where') = " ( 2 = 2 ) "
					end
					case 'attribute'
						switch ( rec.AttrSource )
							case 'owner'
								
								if (!isGroup && recOperand == 'AND')
									
									requestParts.(k).('join') = " left join attrsMaxVers ad%1 on ad%1.ID = dt.OwnerID " +
															" left outer join defAttrsMaxVers ad%2 on ad%1.ID = ad%2.ID " +
															" inner join LLAttrData ad%3 on ad%1.ID = ad%2.ID and ad%1.VerNum = ad%3.VerNum "
									requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex, rec.tableIndex + 1, rec.tableIndex + 2 )
									requestParts.(k).('where') = " ( " + " ad%1.ID = dt.DataID and ad%1.DefID = %2 and ad%1.AttrID = %3 and %4" + ") "
									valueStr = .getConditionStrFromRecord( prgCtx, rec, rec.tableIndex + 2 )
									requestParts.(k).('where') = str.format( requestParts.(k).('where'), rec.tableIndex + 2, rec.CatID, rec.AttrID, valueStr )
									
									requestParts.(k).('join') = requestParts.(k).('join') + "and" + requestParts.(k).('where')
									requestParts.(k).('where') = " ( 2 = 2 ) "
								else
									requestParts.(k).('join') = " left join attrsMaxVers ad%1 on ad%1.ID = dt.OwnerID " +
															" left outer join defAttrsMaxVers ad%2 on ad%1.ID = ad%2.ID " +
															" left join LLAttrData ad%3 on ad%1.ID = ad%2.ID and ad%1.VerNum = ad%3.VerNum "
									requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex, rec.tableIndex + 1, rec.tableIndex + 2 )
									requestParts.(k).('where') = " ( " + " ad%1.ID = dt.DataID and ad%1.DefID = %2 and ad%1.AttrID = %3 and %4" + ") "
									valueStr = .getConditionStrFromRecord( prgCtx, rec, rec.tableIndex + 2 )
									requestParts.(k).('where') = str.format( requestParts.(k).('where'), rec.tableIndex + 2, rec.CatID, rec.AttrID, valueStr )
									
								end
							end
							case 'parent'
								
								if (!isGroup && recOperand == 'AND')
									
									requestParts.(k).('join') = " left join attrsMaxVers ad%1 on ad%1.ID = dt.ParentID " +
															" left outer join defAttrsMaxVers ad%2 on ad%1.ID = ad%2.ID " +
															" inner join LLAttrData ad%3 on ad%1.ID = ad%2.ID and ad%1.VerNum = ad%3.VerNum "
									requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex, rec.tableIndex + 1, rec.tableIndex + 2 )
									requestParts.(k).('where') = " ( " + " ad%1.ID = dt.DataID and ad%1.DefID = %2 and ad%1.AttrID = %3 and %4" + ") "
									valueStr = .getConditionStrFromRecord( prgCtx, rec, rec.tableIndex + 2 )
									requestParts.(k).('where') = str.format( requestParts.(k).('where'), rec.tableIndex + 2, rec.CatID, rec.AttrID, valueStr )
									
									requestParts.(k).('join') = requestParts.(k).('join') + "and" + requestParts.(k).('where')
									requestParts.(k).('where') = " ( 2 = 2 ) "
								else
									
									requestParts.(k).('join') = " left join attrsMaxVers ad%1 on ad%1.ID = dt.ParentID " +
															" left outer join defAttrsMaxVers ad%2 on ad%1.ID = ad%2.ID " +
															" left join LLAttrData ad%3 on ad%1.ID = ad%2.ID and ad%1.VerNum = ad%3.VerNum "
									requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex, rec.tableIndex + 1, rec.tableIndex + 2 )
									requestParts.(k).('where') = " ( " + " ad%1.ID = dt.DataID and ad%1.DefID = %2 and ad%1.AttrID = %3 and %4" + ") "
									valueStr = .getConditionStrFromRecord( prgCtx, rec, rec.tableIndex + 2 )
									requestParts.(k).('where') = str.format( requestParts.(k).('where'), rec.tableIndex + 2, rec.CatID, rec.AttrID, valueStr )
								end
							end
							case 'object'
								
								if (!isGroup && recOperand == 'AND')
									
									requestParts.(k).('join') = " left join attrsMaxVers ad%1 on ad%1.ID = dt.DataID " +
															" left outer join defAttrsMaxVers ad%2 on ad%1.ID = ad%2.ID " +
															" inner join LLAttrData ad%3 on ad%1.ID = ad%2.ID and ad%1.VerNum = ad%3.VerNum "
									requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex, rec.tableIndex + 1, rec.tableIndex + 2 )
									requestParts.(k).('where') = " ( " + " ad%1.ID = dt.DataID and ad%1.DefID = %2 and ad%1.AttrID = %3 and %4" + ") "
									valueStr = .getConditionStrFromRecord( prgCtx, rec, rec.tableIndex + 2 )
									requestParts.(k).('where') = str.format( requestParts.(k).('where'), rec.tableIndex + 2, rec.CatID, rec.AttrID, valueStr )
									
									requestParts.(k).('join') = requestParts.(k).('join') + "and" + requestParts.(k).('where')
									requestParts.(k).('where') = " ( 2 = 2 ) "
								else
									
									requestParts.(k).('join') = " left join attrsMaxVers ad%1 on ad%1.ID = dt.DataID " +
															" left outer join defAttrsMaxVers ad%2 on ad%1.ID = ad%2.ID " +
															" left join LLAttrData ad%3 on ad%1.ID = ad%2.ID and ad%1.VerNum = ad%3.VerNum "
									requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex, rec.tableIndex + 1, rec.tableIndex + 2 )
									requestParts.(k).('where') = " ( " + " ad%1.ID = dt.DataID and ad%1.DefID = %2 and ad%1.AttrID = %3 and %4" + ") "
									valueStr = .getConditionStrFromRecord( prgCtx, rec, rec.tableIndex + 2 )
									requestParts.(k).('where') = str.format( requestParts.(k).('where'), rec.tableIndex + 2, rec.CatID, rec.AttrID, valueStr )
								end
							end
						end
					end
				end
				requestParts.(k).('operand') = recOperand + " "
				requestParts.(k).('group') = ( isGroup ) ? i : 0
				requestParts.(k).('groupOperand') = ( isGroup )?rec.GroupOperand:'' + ' '
				
				k+=1
			end 
		end
		
		len = Length( requestParts )
		string sqlJoin = "", sqlWhere = ""
		boolean isGroup = false
		for( i = 1; i<=len; i += 1 )
			Assoc eEl = requestParts.( i )
			if( isFeature( eEl, 'group' ) )
				sqlJoin += eEl.join
				if( eEl.group && !isGroup )
					isGroup = true
					sqlWhere += eEl.groupOperand + "("
				end
				
				sqlWhere += eEl.operand + eEl.where + ' '
				
				if( ( isGroup && i == len ) || ( !eEl.group && isGroup ) )
					isGroup = false
					sqlWhere += ") "
				end
			end
		end
		
		Assoc rHData = .getRuleHeader( prgCtx, ruleID )
		
		string s = " left join KPONotificationsSent sq on sq.NodeID = dt.DataID and sq.RuleID = %1 and sq.[Date] = (select max([Date]) from KPONotificationsSent where NodeID = dt.DataID and RuleID = %1)"
		if( rHData.ok && Length( rHData.data ) > 0 )
			s = str.format( s, ruleID )
			sqlJoin += s
		end
		s = " left join KPONotificationsQueue wq on wq.NodeID = dt.DataID and wq.RuleID = %1 "
		s = str.format( s, ruleID )
		sqlJoin += s
		if( rHData.ok && Length( rHData.data ) > 0 && rHData.data[1].RuleType != 4 ) //4-Custom job
			if( rHData.data[1].SingleSend == 1 )
				sqlWhere += " and ( sq.SingleSend is null or sq.SingleSend = 0 ) "
			else
				string s1 = " and ( sq.[Date] is null or getdate() >= dateadd( DAY, %1, sq.[Date] ) ) "
				sqlWhere += str.format( s1, ( rHData.data[1].RepeatInterval ) ? rHData.data[1].RepeatInterval : 1 )
			end
		end 
		sqlWhere += " and wq.NodeID is null "
		if( nextTime )
			string nextStrTime = Date.DateToString( nextTime, "%Y-%m-%d %H:%M:%S" )
			sqlWhere += str.format( " and  dateadd( MINUTE, -15, CAST('%1' as datetime) ) <= getdate() " +
									" and  dateadd( MINUTE, 0, CAST('%1' as datetime) ) > getdate() ", nextStrTime )
		end
		string sqlStr = sqlHeader +
						" select distinct top 100 dt.* from DTreeData dt " + 
						sqlJoin + 
						" where " +
						//" ( 1 = 1 ) "
						sqlWhere
						
		
		return Assoc{"ok":true, "data":sqlStr }
	end
	
	function Assoc getSearchingRawSql( Object prgCtx, integer ruleID )
		string sqlHeader = "with DTreeData as " +
				"( " +
				"select dt.DataID, dt.ParentID, dt.OwnerID, dt.Name, dt.SubType from DTree dt " +
				"), " +
				"attrsMaxVers as " +
				"( " +
				"select ad.ID, MAX(ad.VerNum) VerNum from LLAttrData ad " +
				"group by ad.ID " +
				"), " +
				"defAttrsMaxVers as " +
				"( " +
				"select ad.ID, MAX(ad.DefVerN) DefVerN from LLAttrData ad " +
				"group by ad.ID " +
				")"
		Assoc conditionsData = .GetConditionsForRule( prgCtx, ruleID )
		integer len = Length( conditionsData.data )
		if( !conditionsData.ok )
			 return conditionsData 
		elseif( len == 0 )
			return Assoc{"ok":false, "errMsg":"No search terms are set." }
		end
		// Grouping conditions. One group is one condition.
		List conditions = .groupConditions( conditionsData.data )
		Integer i, k = 1
		Assoc	condition
		Assoc	requestParts = Assoc.CreateAssoc()
		len = Length( conditions )
		for( i = 1; i<=len; i += 1 )
			condition = conditions[i]
			integer j, rLen = Length( condition.records )
			Record rec
			for( j = 1; j<=rLen; j += 1 )
				requestParts.(k) = Assoc.CreateAssoc()
				rec = condition.records[j]
				string valueStr
				switch ( rec.ConditionType )
					case 'objectType'
						requestParts.(k).('join') = ''
						requestParts.(k).('where') = " dt.SubType = " + Str.String( rec.SubType ) + ' '
					end
					case 'parent' // root
						//requestParts.(k).('join') = ''
						//requestParts.(k).('where') = "dt.ParentID = " + Str.String( rec.ParentID ) + ' '
						requestParts.(k).('join') = str.format(" left join DTreeAncestors an%1 on an%1.AncestorID = " + Str.String( rec.ParentID ) + " and dt.DataID = an%1.DataID", k )
						requestParts.(k).('where') = str.format(" an%1.AncestorID is not null ", k )
					end
					case 'classification'
						requestParts.(k).('join') = " left join LLClassify cl%1 on cl%1.ID = dt.DataID and cl%1.Status='accepted'" + ' '
						requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex )
						//
						requestParts.(k).('where') = " cl%1.CID = %2" + ' '
						requestParts.(k).('where') = Str.format( requestParts.(k).( 'where' ), rec.tableIndex, rec.ClassificationID )
					end		
					case 'SQL'
						requestParts.(k).('join') = ' ' + rec.fromSQL + ' '
						requestParts.(k).('where') = " ( 2 = 2 ) "
					end
					case 'attribute'
						switch ( rec.AttrSource )
							case 'owner'
								requestParts.(k).('join') = " left join attrsMaxVers ad%1 on ad%1.ID = dt.OwnerID " +
															" left outer join defAttrsMaxVers ad%2 on ad%1.ID = ad%2.ID " +
															" left join LLAttrData ad%3 on ad%1.ID = ad%2.ID and ad%1.VerNum = ad%3.VerNum "
								requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex, rec.tableIndex + 1, rec.tableIndex + 2 )
								requestParts.(k).('where') = " ( " + " ad%1.ID = dt.DataID and ad%1.DefID = %2 and ad%1.AttrID = %3 and %4" + ") "
								valueStr = .getConditionStrFromRecord( prgCtx, rec, rec.tableIndex + 2 )
								requestParts.(k).('where') = str.format( requestParts.(k).('where'), rec.tableIndex + 2, rec.CatID, rec.AttrID, valueStr )
							end
							case 'parent'
								requestParts.(k).('join') = " left join attrsMaxVers ad%1 on ad%1.ID = dt.ParentID " +
															" left outer join defAttrsMaxVers ad%2 on ad%1.ID = ad%2.ID " +
															" left join LLAttrData ad%3 on ad%1.ID = ad%2.ID and ad%1.VerNum = ad%3.VerNum "
								requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex, rec.tableIndex + 1, rec.tableIndex + 2 )
								requestParts.(k).('where') = " ( " + " ad%1.ID = dt.DataID and ad%1.DefID = %2 and ad%1.AttrID = %3 and %4" + ") "
								valueStr = .getConditionStrFromRecord( prgCtx, rec, rec.tableIndex + 2 )
								requestParts.(k).('where') = str.format( requestParts.(k).('where'), rec.tableIndex + 2, rec.CatID, rec.AttrID, valueStr )
							end
							case 'object'
								requestParts.(k).('join') = " left join attrsMaxVers ad%1 on ad%1.ID = dt.DataID " +
															" left outer join defAttrsMaxVers ad%2 on ad%1.ID = ad%2.ID " +
															" left join LLAttrData ad%3 on ad%1.ID = ad%2.ID and ad%1.VerNum = ad%3.VerNum "
								requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex, rec.tableIndex + 1, rec.tableIndex + 2 )
								requestParts.(k).('where') = " ( " + " ad%1.ID = dt.DataID and ad%1.DefID = %2 and ad%1.AttrID = %3 and %4" + ") "
								valueStr = .getConditionStrFromRecord( prgCtx, rec, rec.tableIndex + 2 )
								requestParts.(k).('where') = str.format( requestParts.(k).('where'), rec.tableIndex + 2, rec.CatID, rec.AttrID, valueStr )
							end
						end
					end
				end
				requestParts.(k).('operand') = rec.Operand + " "
				requestParts.(k).('group') = ( condition.isGroup )?i:0
				requestParts.(k).('groupOperand') = ( condition.isGroup )?rec.GroupOperand:'' + ' '
				
				k+=1
			end 
		end
		len = Length( requestParts )
		string sqlJoin = "", sqlWhere = ""
		boolean isGroup = false
		for( i = 1; i<=len; i += 1 )
			Assoc eEl = requestParts.( i )
			if( isFeature( eEl, 'group' ) )
				sqlJoin += eEl.join
				if( eEl.group && !isGroup )
					isGroup = true
					sqlWhere += eEl.groupOperand + "("
				end
				
				sqlWhere += eEl.operand + eEl.where + ' '
				
				if( ( isGroup && i == len ) || ( !eEl.group && isGroup ) )
					isGroup = false
					sqlWhere += ") "
				end
			end
		end
		string sqlStr = sqlHeader +
						" select dt.* from DTreeData dt " + 
						sqlJoin + 
						" where " +
						//" ( 1 = 1 ) "
						sqlWhere
		
		return Assoc{"ok":true, "data":sqlStr }
	end
	
	function aSSOC getSearchingSQLForSJSQLRule(  Object prgCtx, integer ruleID  )
		
		string sqlStm = "select [SQL] from [KPONotificationsSQL] where [RuleID]=%1"
		sqlStm = str.format( sqlStm, ruleID )
		assoc res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStm, true )
		if( res.ok )
			return assoc{ "ok" : true, "data" : res.data[1].('SQL') }
		else
			return assoc{ "ok" : true, "data" : "" }
		end
	end
	
	function Assoc getSearchingWFSql( Object prgCtx, integer ruleID )
		
		string sqlHeader =	"select distinct	WSubWork.SubWork_WorkID WorkID, " + 
							"					WSubWork.SubWork_SubWorkID SubWorkID, " +
							"					WSubWorkTask.SubWorkTask_TaskID TaskID, " +
							"					WSubWorkTask.SubWorkTask_DateReady DateInitiated, " +
							"					WSubWorkTask.SubWorkTask_PerformerID PerformerID, " +
							"					WSubWorkTask.SubWorkTask_Title Task_Title, " +
							"					WMap.Map_Title, WSubWork.SubWork_Status " +
							"			, %1 " +
							"					from WMap " +
							"		inner join WSubWork on WSubWork.SubWork_MapID = WMap.Map_MapID " +
							"		%2 " +
							"		inner join WSubWorkTask WSubWorkTask on WSubWorkTask.SubWorkTask_WorkID = WSubWork.SubWork_WorkID and WSubWorkTask.SubWorkTask_DateReady is not null and WSubWorkTask.SubWorkTask_DateDone is null" +
							"		inner join WWork ww on ww.Work_WorkID = WSubWork.SubWork_WorkID and ww.Work_Status != -2 " +
							"		where	WSubWork.SubWork_Status = 1 " +
							"				and %3"
		Assoc conditionsData = .GetConditionsForWFRule( prgCtx, ruleID )
		integer len = Length( conditionsData.data )
		if( !conditionsData.ok )
			 return conditionsData 
		elseif( len == 0 )
			return Assoc{"ok":false, "errMsg":"No search terms are set." }
		end
		integer mapID = conditionsData.data[1].WFMapID
		// Grouping conditions. One group is one condition.
		List conditions = .groupConditions( conditionsData.data )
		Integer i, k = 1
		Assoc	condition
		Assoc	requestParts = Assoc.CreateAssoc()
		len = Length( conditions )
		list steps
		for( i = 1; i<=len; i += 1 )
			condition = conditions[i]
			integer j, rLen = Length( condition.records )
			Record rec
			for( j = 1; j<=rLen; j += 1 )
				requestParts.(k) = Assoc.CreateAssoc()
				rec = condition.records[j]
				string valueStr
				switch ( rec.ConditionType )
					case 'SQL'
						requestParts.(k).('join') = ' ' + rec.fromSQL + ' '
						requestParts.(k).('where') = " ( 2 = 2 ) "
					end
					case 'attribute'
						requestParts.(k).('join') = " left join WSubWorkTask WSubWorkTask_%1 on WSubWorkTask_%1.SubWorkTask_WorkID = WSubWork.SubWork_WorkID " +
													" left join WFAttrData WFAttrData_%1 on WFAttrData_%1.WF_ID = WSubWork.SubWork_WorkID "
						requestParts.(k).('join') = str.format( requestParts.(k).('join'), rec.tableIndex )
						requestParts.(k).('where') = " WSubWorkTask_%1.SubWorkTask_Status in( 5,2,1,3 ) " +
						"				and WSubWorkTask_%1.SubWorkTask_DateReady is not null " +
						//"				and WSubWorkTask_%1.SubWorkTask_TaskID = %2 " +
						"				and WSubWorkTask.SubWorkTask_TaskID = %2 " +
						"				and WFAttrData_%1.WF_AttrID = %3" +
						"				and %4"
						valueStr = .getConditionStrFromRecord( prgCtx, rec, rec.tableIndex, "wf", "WSubWorkTask_" )
						requestParts.(k).('where') = str.format( requestParts.(k).('where'), rec.tableIndex, rec.StepID, rec.AttrID, ( valueStr ) ? valueStr : " ( 1 = 1 ) " )
						requestParts.(k).('viewvalues') = "1"
						steps = list.setAdd( steps, rec.StepID )
					end
				end
				requestParts.(k).('operand') = rec.Operand + " "
				requestParts.(k).('group') = ( condition.isGroup ) ? i : 0
				requestParts.(k).('groupOperand') = ( condition.isGroup )?rec.GroupOperand:'' + ' '
				
				k+=1
			end 
		end
		len = Length( requestParts )
		string sqlJoin = "", sqlWhere = " WMap.Map_MapObjID = %1 and ( "
		sqlWhere = str.format( sqlWhere, mapID )
		boolean isGroup = false
		for( i = 1; i<=len; i += 1 )
			Assoc eEl = requestParts.( i )
			if( isFeature( eEl, 'group' ) )
				sqlJoin += eEl.join
				if( eEl.group && !isGroup )
					isGroup = true
					sqlWhere += eEl.groupOperand + "("
				end
				
				sqlWhere += eEl.operand + ' ( ' + eEl.where + ' ) '
				
				if( ( isGroup && i == len ) || ( !eEl.group && isGroup ) )
					isGroup = false
					sqlWhere += ") "
				end
			end
		end
		sqlWhere += ") "
		
		Assoc rHData = .getRuleHeader( prgCtx, ruleID )
		
		string s = " left join KPONotificationsSent sq on sq.WorkID = WSubWork.SubWork_WorkID and sq.TaskID in ( %2 ) and sq.RuleID = %1 "
		if( rHData.ok && Length( rHData.data ) > 0 )
			s = str.format( s, ruleID, str.join( steps, ', ' ) )
			sqlJoin += s
		end
		s = " left join KPONotificationsQueue wq on wq.WorkID = WSubWork.SubWork_WorkID and wq.RuleID = %1 "
		s = str.format( s, ruleID )
		sqlJoin += s
		if( rHData.ok && Length( rHData.data ) > 0 )
			if( rHData.data[1].SingleSend == 1 )
				sqlWhere += " and ( sq.SingleSend is null or sq.SingleSend = 0 ) "
			else
				string s1 = " and ( sq.[Date] is null or getdate() >= dateadd( DAY, %1, sq.[Date] ) ) "
				sqlWhere += str.format( s1, ( rHData.data[1].RepeatInterval ) ? rHData.data[1].RepeatInterval : 1 )
			end
		end 
		sqlWhere += " and wq.WorkID is null and wq.TaskID is null"
		string sqlStr = str.format( sqlHeader, 1, sqlJoin, sqlWhere )
		return Assoc{"ok":true, "data":sqlStr }
	end
	
	function Assoc findDataByRule( Object prgCtx, integer ruleID )
		
		assoc ruleHeader = .getRuleHeader( prgCtx, ruleID )
		if( !ruleHeader.ok )
			return ruleHeader
		end
		if( ruleHeader.ok && length( ruleHeader.data ) == 0 )
			return assoc{"ok":false,"errMsg" : str.format( "Can't find data for ruleID = %1", ruleID ) }
		end
		
		assoc	sqlStrData, res
		record header = ruleHeader.data[1]
		if( header.RuleType == 2  && header.WFMapID ) // WF
			sqlStrData = $KPONOTIFICATIONS.Utils.getSearchingWFSql( prgCtx, ruleID )
		elseif( header.RuleType == 1 ) // Nodes
			sqlStrData = $KPONOTIFICATIONS.Utils.getSearchingSql( prgCtx, ruleID )
		elseif( header.RuleType == 4 ) // Custom job
			sqlStrData = $KPONOTIFICATIONS.Utils.getSearchingSql( prgCtx, ruleID, ruleHeader.data[1] )
			if( sqlStrData.ok )
				return assoc{ "ok":true, "type":header.RuleType, 
					"data": $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStrData.data, true ).data }
			else
				return assoc{ "ok":true, "type":header.RuleType, 
					"data": RecArray.Create( {'DataID', 'ParentID', 'OwnerID', 'Name', 'SubType'} ) }
			end
			
		elseif( header.RuleType == 5 ) //SJ from SQL
			sqlStrData = $KPONOTIFICATIONS.Utils.getSearchingSQLForSJSQLRule( prgCtx, ruleID )
			res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStrData.data, true )
			return assoc{ "ok":true, "type":header.RuleType, 
				"data": res.data }
		end
		
		if( sqlStrData.ok )
			res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStrData.data, true )
		else
			return sqlStrData
		end
		return res
	end
	
	function string getConditionStrFromRecord( Object prgCtx, Record rec, integer tableIndex, string _type = undefined, string tablePrefix = "" )
		string vStr = "", cond, tabSn, valueFielPrefix = ""
		integer i
		dynamic value
		switch ( _type )
			case "wf"
				tabSn = "WFAttrData_"
				valueFielPrefix = "WF_"
			end
			default 
				tabSn = "ad"
			end
		end
		switch ( rec.Condition )
			case 'equal'
				cond = ' = '
			end
			case 'notequal'
				cond = ' != '
			end
			case 'more'
				cond = ' > '
			end
			case 'moreOrEqual'
				cond = ' >= '
			end
			case 'less'
				cond = ' < '
			end
			case 'lessOrEqual'
				cond = ' <= '
			end
		end
		switch ( rec.AttrType )
			case 670, 5 //(boolean)
				vStr = " %4%1.%5ValInt %2 %3 "
				value = .getValueFromRecord( prgCtx, rec, tableIndex, tablePrefix )
			end
			case 630, -7, 13, 10058	//(date) date
				vStr = " convert( date, %4%1.%5ValDate ) %2 %3 " 
				value = .getValueFromRecord( prgCtx, rec, tableIndex, tablePrefix )
			end
			case 641, 640, 642, 615, 614, 2, 12, 14, 19 //(indeger) documentlink, integer, SecurityTemplate, user, UserOfGroup
				vStr = " %4%1.%5ValInt %2 %3 "
				value = .getValueFromRecord( prgCtx, rec, tableIndex, tablePrefix )
			end
			case 10890, -4 //(real) real
				vStr = " %4%1.%5ValReal %2 %3 "
				value = .getValueFromRecord( prgCtx, rec, tableIndex, tablePrefix )
			end
			case 680, 652, 651, 11 //(long string) StringMultiLine, StringClassificationPath, StringMultiLine
				vStr = " %4%1.%5ValLong %2 %3 "
				value = .getValueFromRecord( prgCtx, rec, tableIndex, tablePrefix )
			end
			case 660, 650, 616, 691, 690, -1, 10, 10888 //(string) SAPRequestStringField, string, StringPopup, SystemName, docnumber
				vStr = " %4%1.%5ValStr %2 %3 "
				value = .getValueFromRecord( prgCtx, rec, tableIndex, tablePrefix )
			end
			case 600 //(integer) dictionary
				// Initialy we get all record ids which contain value from specified field, 
				// after that we compare these ids whith attribute value and make to result.
				integer dictID = rec.DictID,
						dictField = rec.DictField
				Dynamic chekDictValue// = rec.CheckValue
				string	dictCheckFieldName, 
						//dictCheckFieldType, 
						dictPK, tableName
				
				Assoc dictStruct = $KPODICTIONARIES.Utils.GetCurrentDictionaryStructure( prgCtx, dictID )
				if ( dictStruct.OK )
					
					dictPK = dictStruct.value.Type.currentPK
					tableName = dictStruct.value.HeaderData.('_en_US').TableName
					for ( i = 1; i<=Length( dictStruct.value.CurrentDictionaryAttrs ); i+=1)
						
						if ( dictStruct.value.CurrentDictionaryAttrs[i].ID == dictField )
							
							dictCheckFieldName = dictStruct.value.CurrentDictionaryAttrs[i].InternalAttrName
							//dictCheckFieldType = dictStruct.value.CurrentDictionaryAttrs[i].InternalDataType
							break
						end
					end
				end
				if ( dictCheckFieldName )
					
					string sqlStr = "select [%1] from [%2] where %3 %4 %5"
					chekDictValue = .getValueFromRecord( prgCtx, rec, tableIndex, tablePrefix )
					sqlStr = str.format( sqlStr, dictPK, tableName, dictCheckFieldName, cond, chekDictValue )
					Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
					string	recIdsStr
					if ( res.ok )
						
						list recIds = { -1000 }
						for ( i = 1; i<=Length( res.data ); i+=1)
							
							recIds = list.setAdd( recIds, res.data[i].( dictPK ) )
						end
						recIdsStr = '(' + Str.Join( recIds, ',' )+ ')'
					end
					vStr = " %4%1.%5ValInt %2 %3 "
					cond = 'in'
					value = recIdsStr
				end
			end
		end
		vStr = str.format( vStr, tableIndex, cond, value, tabSn, valueFielPrefix )
		
		return vStr
	end
	
	function string getValueFromRecord ( Object prgCtx, Record rec, integer tableIndex = undefined, string tablePrefix = "" )
		string tagStr = "", vStr = rec.CheckValue
		integer i, len = Length( vStr ), startPrintIndex
		boolean	startPrintTag = false
		
		List	tags
		for( i = 1; i<=len; i+=1 )
			if( vStr[i] == '{' )
				startPrintTag = true
				startPrintIndex = i+1
			end
			if( vStr[i] == '}' )
				Assoc	tagData = Assoc.CreateAssoc()
				startPrintTag = false
				tagData.tagData = tagStr[3:Length(tagStr)]
				tagData.type = tagStr[1]
				tagData.fullName = vStr[startPrintIndex-1 : i]
				tagStr = ""
				tags = List.setAdd( tags, tagData )
			end
			if( startPrintTag && i >= startPrintIndex )
				tagStr+=vStr[i]
			end
		end 
		len = Length( tags )
		for( i = 1; i<=len; i+=1 )
			switch ( tags[i].type )
				case 'R','I'
					vStr = Str.ReplaceAll( vStr, tags[i].fullName, tags[i].tagData )
				end
				case 'A'
					list dataItems = Str.Elements( tags[i].tagData, ':' )
					if( Length( dataItems ) > 0 )
						//string sourceValue = dataItems[1]
						string aliaceName = dataItems[2]
						Assoc aliaceData = .getAliaceByName( prgCtx, aliaceName )
						
						if( aliaceData.ok && length( aliaceData.data ) > 0 )
							string	aliaceType = aliaceData.data[1].AliaceType,
									checkAliaceValue
							if( aliaceData.data[1].MapID > 0 )
								if ( aliaceType == 'wfattribute' )
									switch ( rec.AttrType )
										case 670, 5 //(boolean) 
											checkAliaceValue = "WF_ValInt"
										end
										case 630, -7, 13 //(date) date
											checkAliaceValue = "WF_ValDate"
										end
										case 641, 640, 642, 615, 614, 2, 12, 14 //(indeger) documentlink, integer, SecurityTemplate, user, UserOfGroup
											checkAliaceValue = "WF_ValInt"
										end
										case 10890, -4 //(real) real
											checkAliaceValue = "WF_ValReal"
										end
										case 680, 652, 651, 11 //(long string) StringMultiLine, StringClassificationPath, StringMultiLine
											checkAliaceValue = "WF_ValLong"
										end
										case 660, 650, 616, 691, 690, -1, 10, 10888 //(string) SAPRequestStringField, string, StringPopup, SystemName, docnumber
											checkAliaceValue = "WF_ValStr"
										end
										case 600 //(integer) dictionary
											
										end
									end
								end
								vStr = "( select %1 from [WFAttrData] where WF_ID = WSubWork.SubWork_WorkID and WF_AttrID = %2 )"
								vStr = str.format( vStr, checkAliaceValue, rec.AttrID )
							elseif( aliaceData.data[1].CatID > 0 && aliaceData.data[1].AttrID )
								
								if ( aliaceType == 'attribute' )
									integer catID = aliaceData.data[1].CatID,
											attrID = aliaceData.data[1].AttrID
									switch ( rec.AttrType )
										case 670, 5 //(boolean)
											checkAliaceValue = "ValInt"
										end
										case 630, -7, 13 //(date) date
											checkAliaceValue = "ValDate"
										end
										case 641, 640, 642, 615, 614, 2, 12, 14 //(indeger) documentlink, integer, SecurityTemplate, user, UserOfGroup
											checkAliaceValue = "ValInt"
										end
										case 10890, -4 //(real) real
											checkAliaceValue = "ValReal"
										end
										case 680, 652, 651, 11 //(long string) StringMultiLine, StringClassificationPath, StringMultiLine
											checkAliaceValue = "ValLong"
										end
										case 660, 650, 616, 691, 690, -1, 10, 10888 //(string) SAPRequestStringField, string, StringPopup, SystemName, docnumber
											checkAliaceValue = "ValStr"
										end
										case 600 //(integer) dictionary
											
										end
									end
									switch ( rec.AttrSource )
										case 'owner'
											vStr =	'( select la.%1 from LLAttrData la ' +
													' left join attrsMaxVers mv on mv.ID = dt.OwnerID ' +
													' left outer join defAttrsMaxVers dmv on mv.ID = dmv.ID ' +
													' where dt.OwnerID = la.ID and la.VerNum = mv.VerNum and la.DefID = %2 and la.AttrID = %3 )'					
										end
										case 'parent'
											vStr =	'( select la.%1 from LLAttrData la ' +
													' left join attrsMaxVers mv on mv.ID = dt.ParentID ' +
													' left outer join defAttrsMaxVers dmv on mv.ID = dmv.ID ' +
													' where dt.ParentID = la.ID and la.VerNum = mv.VerNum and la.DefID = %2 and la.AttrID = %3 )'
										end
										case 'object'
											vStr =	'( select la.%1 from LLAttrData la ' +
													' left join attrsMaxVers mv on mv.ID = dt.DataID ' +
													' left outer join defAttrsMaxVers dmv on mv.ID = dmv.ID ' +
													' where dt.DataID = la.ID and la.VerNum = mv.VerNum and la.DefID = %2 and la.AttrID = %3 )'
										end
									end
									vStr = str.format( vStr, checkAliaceValue, catID, attrID )
								elseif( aliaceType == 'service' )
									vStr = "ERROR need development!!!"
								end
							else
								vStr = "ERROR incorrect aliace settings"
							end
						end
					end
				end
				case 'S'
					vStr = Str.ReplaceAll( vStr, tags[i].fullName, 'N'+'''' + tags[i].tagData + '''' )
				end
				case 'D'
					string d
					list elements = Str.Elements( tags[i].tagData, ':' )
					if( length( elements ) == 1 )
						if( elements[1] == 'Now' )
							d = Date.DateToString( Date.Now(), "%Y-%m-%d" )
							vStr = Str.ReplaceAll( vStr, tags[i].fullName, '''' + d + '''' )
						elseif( ( str.Upper( elements[1] ) == 'TASKREADY' ) )
							d = str.format("%1%2.SubWorkTask_DateReady", tablePrefix, tableIndex )
							vStr = Str.ReplaceAll( vStr, tags[i].fullName, d )
						else
							vStr = Str.ReplaceAll( vStr, tags[i].fullName, '''' + tags[i].tagData + '''' )
						end
					else
						// Date expression
						string dateStr = elements[1]
						string resStr
						if( dateStr == 'Now' )
							d = Date.DateToString( Date.Now(), "%Y-%m-%d" )
							dateStr = '''' + d + ''''
						elseif( ( str.Upper( dateStr ) == 'TASKREADY' ) )
							d = str.format("%1%2.SubWorkTask_DateReady", tablePrefix, tableIndex )
							dateStr = d
						else
							dateStr = '''' + dateStr + ''''
						end		
						integer j, lenj = Length( elements )
						for( j = 2; j<=lenj; j += 1 )
							string operand = elements[j][1]
							string operandConst = elements[ j ][ 2 : Length( elements[j] ) - 1 ]
							string operandType = elements[ j ][ Length( elements[j] ) ]
							
							switch ( operandType )
								case 'Y'
									operandType = 'YEAR'
								end
								case 'M'
									operandType = 'MONTH'
								end
								case 'D'
									operandType = 'DAY'
								end
							end
							
							resStr = 'DATEADD( %1, %2, %3 )'
							resStr = str.format( resStr, operandType, operand+operandConst, dateStr )
							dateStr = resStr
						end	
						vStr = Str.ReplaceAll( vStr, tags[i].fullName, resStr )
					end
				end
			end
		end
		
		return vStr
	end
	
	function List groupConditions( RecArray records )
		Integer		i, len = Length( records )
		List		conditions // one group is one condition
		RecArray.AddField(records, "tableIndex")
		RecArray	itemRecords 
		integer		tIndex = 5
		for( i = 1; i<=len; i += 1 )
			Record rec = records[i]
			rec.tableIndex = tIndex
			if( !rec.IsGroup )
				itemRecords = RecArray.Create( RecArray.FieldNames( records ) )
				RecArray.AddRecord( itemRecords, RecArray.GetRecord( rec ) )
				conditions = List.setAdd( conditions, Assoc{ "records" : itemRecords, "isGroup":0 } )
			else
				if( rec.GroupOrderNum == 1 )
					itemRecords = RecArray.Create( RecArray.FieldNames( records ) )
				end
				
				RecArray.AddRecord( itemRecords, RecArray.GetRecord( rec ) )
				if( i == len )
					conditions = List.setAdd( conditions, Assoc{ "records" : itemRecords, "isGroup" : 1 } )
				else
					Record recNext = records[i+1]
					if( rec.GroupID != recNext.GroupID)
						conditions = List.setAdd( conditions, Assoc{ "records" : itemRecords, "isGroup" : 1 } )
					end
				end
			end
			tIndex+=5
		end
		
		return conditions
	end
	
	function Assoc getSQLForRules( Object prgCtx, integer ruleID )
		string	sqlStr = "select [SQL] from [KPONotificationsSQL] where [RuleID] = %1"
		sqlStr = str.format( sqlStr, ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		return res
	end
	
	function Assoc getAllRulesHeaders( Object prgCtx )
		string	sqlStr = "select [ID], [Name], [Description], [SingleSend], [MessageTemplateID], [Aliaces], [From], [IsActive], [IsUnsubscribe], [UsubscribeTemplateID], [IsRecipientsNull] as isRecipientsNull, [EnableSend], [RepeatInterval] as repeatInterval, [RuleType] as type, [WFMapID] as mapID, [DayMask], [HourMask], [MinuteMask] from [KPONotificationsMap]"
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		return res
	end
	
	function Assoc getRuleHeader( Object prgCtx, integer ruleID )
		string	sqlStr = "select * from [KPONotificationsMap] where ID=%1"
		sqlStr = str.format( sqlStr, ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		return res
	end
	
	function Assoc GetConditionsForWFRule(Object prgCtx, Integer ruleID )
		string	sqlStr	=	"select c.*, m.WFMapID from [KPONotificationsWFConditions] c " +
							"left join KPONotificationsMap m on m.ID = c.RuleID " +
							"where c.[RuleID]=%1 order by c.[OrderNum], c.[GroupOrderNum]"
		sqlStr = str.format( sqlStr, ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		return res
	end
	
	function Assoc GetConditionsForRule(Object prgCtx, Integer ruleID )
		string	sqlStr	=	"select * from [KPONotificationsConditions] where [RuleID]=%1 order by [OrderNum], [GroupOrderNum]"
		sqlStr = str.format( sqlStr, ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		return res	
	end
	
	function Assoc getAliacesByRule(Object prgCtx, integer ruleID )
		string	sqlStr	=	"select [Aliaces] from [KPONotificationsMap] where [ID]=%1"
		sqlStr = str.format( sqlStr, ruleID )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			if( Length( res.data ) > 0 )
				return Assoc{"ok":true, "data" : web.fromJSON( res.data[1].Aliaces ) }
			else
				return Assoc{"ok":true, "data" : {} }
			end
		else
			return res
		end
	end
	
	function Assoc getAliaceByName(Object prgCtx, string aliace )
		string	sqlStr	=	"select * from [KPONotificationsAttrsMap] where [NickName]=N'%1'"
		sqlStr = str.format( sqlStr, aliace )
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		return res
	end
	
	private function Assoc getTaskPackages(object prgCtx, integer workid, integer subworkid, integer taskid)
		object wapiCtx = prgCtx.WSession()
		
		dynamic taskInfo = wapiCtx.LoadTaskStatus( workID, subWorkID, taskID )
		assoc res = .CheckError( prgCtx, taskInfo, [Web_ErrMsg2.CouldNotAccessTaskstatus] )
		if !res.ok
			return res
		end
		
		return .getPackagesFromTaskRec( prgCtx, taskInfo[1] )
	end
	
	private function assoc getPackagesFromTaskRec(object prgCtx, record taskInfo)
		integer workid = taskInfo.SubWork_WorkID, subworkid = taskInfo.SubWork_SubWorkID
		object wapiCtx = prgCtx.WSession()

		// Allocate a work handle
		WAPIWORK work = wapiCtx.AllocWork()
		assoc res = .CheckError( prgCtx, work, [Web_ErrMsg2.CouldNotAllocwork] )
		if !res.ok
			WAPI.FreeWork(work)
			return res
		end

		dynamic status = WAPI.AccessWork( work, workID, subWorkID )
		res = .CheckError( prgCtx, status, [Web_ErrMsg2.CouldNotStarttask] )
		if !res.ok
			WAPI.FreeWork(work)
			return res
		end

		// Get the work packages
		RecArray packages = $WFMain.WAPIPkg.GetWorkPackages( prgCtx, work, taskInfo )
		res = .CheckError( prgCtx, packages, [Web_ErrMsg2.CouldNotAccessWorkpackage] )
		if !res.ok
			WAPI.FreeWork(work)
			return res
		end

		// Free the handle
		WAPI.FreeWork(work)
		return .ok(packages)
	end
	
	private function assoc CheckError(object prgCtx, dynamic data, string errMsg = undefined)
		object dbConnect = prgCtx.fDBConnect
		string errDetail

		assoc res = dbConnect.CheckError( data )

		//	Is data an Error?
		if !res.ok
			errDetail = .GetErrorDetail(errMsg, data, res.errorList)
			return .err(errDetail)
		//	Is data an error Assoc?
		elseif ( Type( data ) == Assoc.AssocType and  data.ok == false and \
				 ( Assoc.IsKey( data, "errMsg" ) or Assoc.IsKey( data, "apiError" ) ) )

			res = dbConnect.CheckError( data.apiError )

			errMsg = isDefined( errMsg ) ? errMsg : data.errMsg

			//	Is apiError an Error?
			if !res.ok
				errDetail = .GetErrorDetail(errMsg, data.apiError, res.errorList)
				return .err(errDetail)
			end
		end

		return .ok()
	end
	
	private function string GetErrorDetail(String errMsg,  Dynamic apiError, List errorList)
		string detail
		//	Do we have an error list?
		if length( errorList ) > 0

			Assoc	element
			Integer	i
			detail = [WebLL_ErrMsg.ErrorStack] + Str.LF

			for ( i = 1; i <= Length( errorList ); i += 1 )

				element = errorList[ i ]

				detail += Str.Format( "----> %1)  %2:%3:%4%5", \
									  i, \
									  Str.ValueToString( element.error ), \
									  element.errMsg, \
									  element.detail, \
									  Str.LF )
			end
		end

		return detail
	end
end