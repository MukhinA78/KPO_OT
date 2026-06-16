package KPOTRANSMITTALEXTENSION

public object MailUtils inherits KERNEL::MailUtils

	/*
		* Send an email. More complex cases can be created using the MailMessage functions, using this function as an example
		*
		*
		* @param {Object} prgCtx			Program session object, not presently used, but there just in case (i.e. can be undefined for now)
		* @param {SMTPSession} mailSession	Active SMTPSession to SMTP server
		* @param {Dynamic} recipients		email address (as a string), or list of email addresses, receiving mail message
		* @param {String} from				email address of sender
		* @param {String} subject			message to be included in the subject of the email
		* @param {String} bodyText			message to be included in the body of the email
		* @param {String} bodyFile			local path to a file to be included in the body of the email
		* @param {String} contentType		specify content type (i.e. text/html), default is text/plain
		* @param {Dynamic} attachment		either (a) String which specifies the local path to a file to be included as a attachment in the email
		* 									or (b) a RecArray with information about attachments (fileName OR stringData is required for attachment to be added)
		* @parmFeature {String} fileName	specifies the local path to a file to be included as a attachment in the email
		* @parmFeature {String} stringData	string part to be added as an attachment
		* @parmFeature {String} displayName	set display name of the attachment (not used in all email clients), optional for file attachments, required for string part attachments
		* @parmFeature {Integer} encodingType	content type encoding constant,	optional, default MailMessage.ENCODING_BASE64
		* @parmFeature {String} mimeType	mime type of attachment, optional, default "text/plain"
		* @param {List} ccAddresses			list of email addresses to be included in the cc field of the email
		* @param {List} bccAddresses		list of email addresses to be included in the bcc field of the email
		* @param {String} attachmentDisplayName optional parameter for use with the single string attachmentFile. Not used when doing attachments as a recArray
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok		FALSE if an error occurred, TRUE otherwise
		* @returnFeature {String} errMsg	Error message, if an error occurred
		* @returnFeature {Dynamic} apiError	Application error, if applicable
		*/

	override function Assoc SendMail(
		Object			prgCtx,
		SMTPSession		mailSession,
		Dynamic			recipients,
		String			from,
		String			subject,
		String			bodyText					 = Undefined,
		String			bodyFile					 = Undefined,
		String			contentType					 = Undefined,
		Dynamic			attachmentFile				 = Undefined,
		List			ccAddresses					 = Undefined,
		List			bccAddresses				 = Undefined,
		String			attachmentDisplayName		 = Undefined,
		List			headers						 = Undefined )

		Assoc			retVal	
		Dynamic			apiError
		Dynamic			checkVal
		MailMessage		newMessage
		String			errMsg	

		Boolean			ok		 = TRUE


		//
		// get the message
		//

		if ( ok )

			checkVal = .BuildMailMessage(
						  prgCtx,
						  recipients,
						  from,
						  subject,
						  bodyText,
						  bodyFile,
						  contentType,
						  attachmentFile,
						  attachmentDisplayName,
						  ccAddresses,
						  bccAddresses,
						  headers )

			if ( checkVal.ok == TRUE )

				newMessage = checkVal.mailMessage

			else

				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError

			end

		end

		//
		// send message
		//

		if ( ok )

			checkVal = mailSession.sendMessage( newMessage )

			if ( checkVal < 0 )

				ok = FALSE
				errMsg = [KERNEL_MESSAGE.SendEmailMessageFailed]
				apiError = checkVal

			end

		end

		retVal.ok = ok
		retVal.errMsg = errMsg
		retVal.apiError = apiError

		return retVal

	end


	/*
		* Construct a mail message
		* Use this function, instead of the SendMail function, if you want to make your own calls to augment the MailMessage object
		* before you do the send action.
		*
		* @param {Object} prgCtx			Program session object, not presently used, but there just in case (i.e. can be undefined for now)
		* @param {Dynamic} recipients		email address (as a string), or list of email addresses, receiving mail message
		* @param {String} from				email address of sender
		* @param {String} subject			message to be included in the subject of the email
		* @param {String} bodyText			message to be included in the body of the email
		* @param {String} bodyFile			local path to a file to be included in the body of the email
		* @param {String} contentType		specify content type (i.e. text/html), default is text/plain
		* @param {Dynamic} attachment		either (a) String which specifies the local path to a file to be included as a attachment in the email
		* 									or (b) a RecArray with information about attachments (fileName OR stringData is required for attachment to be added)
		* 	@parmFeature {String} fileName		specifies the local path to a file to be included as a attachment in the email
		* 	@parmFeature {String} stringData	string part to be added as an attachment
		* 	@parmFeature {String} displayName	set display name of the attachment (not used in all email clients), optional for file attachments, required for string part attachments
		* 	@parmFeature {Integer} encodingType	content type encoding constant,	optional, default MailMessage.ENCODING_BASE64
		* 	@parmFeature {String} mimeType		mime type of attachment, optional, default "text/plain"
		* @param {String} attachmentDisplayName optional parameter for use with the single string attachment. Not used when doing attachments as a recArray
		* @param {List} ccAddresses			list of email addresses to be included in the cc field of the email
		* @param {List} bccAddresses		list of email addresses to be included in the bcc field of the email
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok		FALSE if an error occurred, TRUE otherwise
		* @returnFeature {String} errMsg	Error message, if an error occurred
		* @returnFeature {Dynamic} apiError	Application error, if applicable
		*/

	override function Assoc BuildMailMessage(
		Object			prgCtx,
		Dynamic			recipients,
		String			from,
		String			subject,
		String			bodyText			  = Undefined,
		String			bodyFile			  = Undefined,
		String			contentType			  = Undefined,
		Dynamic			attachmentFile		  = Undefined,
		String			attachmentDisplayName = Undefined,
		List			ccAddresses			  = Undefined,
		List			bccAddresses		  = Undefined,
		List			headers				  = Undefined )

		Assoc			retVal			
		Dynamic			apiError		
		Dynamic			checkVal		
		Dynamic			recipient
		Integer			encodingType
		Integer			namePointer
		String			errMsg
		String			mimeType
		Record			attachRec		

		Boolean			ok				 = TRUE
		MailMessage		newMessage		 = MailMessage.New()
		Integer			numRecipients	 = 0


		//
		// set the sender
		//
	
		if ( ok )

			checkVal = newMessage.SetSender( from )

			if ( checkVal < 0 )

				ok = FALSE
				errMsg = [KERNEL_MESSAGE.FailedToSetSender]
				apiError = checkVal

			end

		end
		
		//set attachmentDisplayName if it is not defined
		if ( ( ok ) && ( IsUndefined( attachmentDisplayName ) ) && ( Type( attachmentFile ) == StringType ) )
		
			namePointer =  Str.RChr( attachmentFile, File.Separator() )
	
			if IsDefined( namePointer )
			
				attachmentDisplayName = attachmentFile[ namePointer+1:]
			end
		end

		//
		// set the message
		//

		if ( ok && IsDefined( subject ) )

			checkVal = newMessage.SetSubject( subject )

			if ( checkVal < 0 )

				ok = FALSE
				errMsg = [KERNEL_MESSAGE.FailedToSetSubject]
				apiError = checkVal

			end

		end

		if ( ok && ( IsDefined( bodyText ) || IsDefined( bodyFile ) ) )

			checkVal = .GetBodyContent( bodyText, bodyFile )

			if ( checkVal.ok == TRUE )

				bodyText = checkVal.contents

				if ( IsDefined( contentType ) )

					checkVal = newMessage.SetContentType( contentType )

					if ( checkVal < 0 ) 

						ok = FALSE
						errMsg = [KERNEL_MESSAGE.FailedToChangeContentType]
						apiError = checkVal

					end

					checkVal = newMessage.AddStringPart(
								  "",
								  bodyText,
								  MailMessage.CONTENT_INLINE,
								  MailMessage.ENCODING_BASE64,
								  contentType )

					if ( checkVal < 0 )

						ok = FALSE
						errMsg = [KERNEL_MESSAGE.FailedToChangeContentType]
						apiError = checkVal

					end

				else

					//could use AddStringPart here was well, but since this is just a simple string being added,
					//this is the simplest call to add the body
					checkVal = newMessage.AddContent( bodyText, MailMessage.ENCODING_BASE64 )

					if ( checkVal < 0 )

						ok = FALSE
						errMsg = [KERNEL_MESSAGE.FailedToAddMessageContent]
						apiError = checkVal

					end

				end

			else

				ok = FALSE
				errMsg = [KERNEL_MESSAGE.FailedToFormatMessageContent]
				apiError = checkVal

			end

		end

		//
		// add attachments
		//
		
		if ( ok && IsDefined( attachmentFile ) && ( Length( attachmentFile ) > 0 ) )
		
			if ( Type( attachmentFile ) == StringType )
		
				checkVal = newMessage.AddFileAttachment( IsDefined( attachmentDisplayName ) ? attachmentDisplayName : attachmentFile, attachmentFile )
	
				if ( checkVal != 0 )
	
					ok = FALSE
					errMsg = [KERNEL_MESSAGE.FailedToAddAttachment]
					apiError = checkVal
	
				end
			
			elseif ( Type( attachmentFile ) == RecArray.RecArrayType )

				for attachRec in attachmentFile
				
					if ( IsFeature( attachRec, "encodingType" ) && IsDefined( attachRec.encodingType ) && ( Length( attachRec.encodingType ) > 0 ) )
					
						encodingType = attachRec.encodingType
					else
					
						encodingType = MailMessage.ENCODING_BASE64
					end
		
					if ( IsFeature( attachRec, "mimeType" ) && IsDefined( attachRec.mimeType ) && ( Length( attachRec.mimeType ) > 0 )  )
					
						mimeType = attachRec.mimeType
					else
					
						mimeType = "text/plain"
					end

					if ( IsFeature( attachRec, "fileName" ) && IsDefined( attachRec.fileName ) && ( Length( attachRec.fileName ) > 0 ) )
					
						//attach a file to the mail message
						
						checkVal = newMessage.AddFileAttachment( IsDefined( attachRec.displayName ) ? attachRec.displayName : attachRec.fileName, attachRec.fileName, encodingType, mimeType )
			
						if ( checkVal != 0 )
			
							ok = FALSE
							errMsg = Str.Format([KERNEL_MESSAGE.FailedToAddAttachment12], attachRec.displayName, attachRec.fileName )
							apiError = checkVal
			
						end
						
					elseif ( IsFeature( attachRec, "stringData" ) && IsDefined( attachRec.stringData ) && ( Length( attachRec.stringData ) > 0 ) &&
						IsFeature( attachRec, "displayName" ) && IsDefined( attachRec.displayName ) && ( Length( attachRec.displayName ) > 0 ) )
					
					 	//attach a string part to the mail message
					 	
						checkVal = newMessage.AddStringAttachment( attachRec.displayName, attachRec.stringData, encodingType, mimeType )
			
						if ( checkVal != 0 )
			
							ok = FALSE
							errMsg = Str.Format([KERNEL_MESSAGE.FailedToAddAttachment1], attachRec.displayName )
							apiError = checkVal
			
						end
					 	
					end
					
				end
			
			else
			
				ok = FALSE
				errMsg = Str.Format( [KERNEL_MESSAGE.AttachmentSubtypeIsNotValid1], attachmentFile )
			
			end

		end
		
		//
		// add recipients
		//
		
		if ( ok )

			if ( Type( recipients ) == StringType )

				recipients = { recipients }
			
			elseif ( Type( recipients ) != ListType )
			
				ok = FALSE
				errMsg = [KERNEL_MESSAGE.FailedToAddRecipient]
				apiError = errMsg
			
			end

		end

		if ( ok )			

			for recipient in recipients

				if ( ( Type( recipient ) == StringType ) && ( Length( recipient ) > 0 ) && ( IsDefined( Str.Locate( recipient, '@' ) ) ) )
				
					checkVal = newMessage.AddRecipient( MailMessage.PRIMARY_RECIPIENT, recipient )
	
					if ( checkVal == 0 )
		
						numRecipients += 1
		
					else
					
						echoDebug( Str.Format( 'Could not add primary email address %1', recipient ) )
						ok = FALSE
						errMsg = [KERNEL_MESSAGE.FailedToAddRecipient]
						apiError = checkVal
						break
						
					end
					
				end
				
			end

		end
		
		if ( ok )
		
			for recipient in ccAddresses

				if ( ( Type( recipient ) == StringType ) && ( Length( recipient ) > 0 ) && ( IsDefined( Str.Locate( recipient, '@' ) ) ) )

					checkVal = newMessage.AddRecipient( MailMessage.CC_RECIPIENT, recipient )
	
					if ( checkVal == 0 )
		
						numRecipients += 1
		
					else
					
						echoDebug( Str.Format( 'Could not add cc email address %1', recipient ) )
						ok = FALSE
						errMsg = [KERNEL_MESSAGE.FailedToAddRecipient]
						apiError = checkVal
						break
		
					end
					
				end
				
			end
		
		end
		
		if ( ok )
		
			for recipient in bccAddresses

				if ( ( Type( recipient ) == StringType ) && ( Length( recipient ) > 0 ) && ( IsDefined( Str.Locate( recipient, '@' ) ) ) )

					checkVal = newMessage.AddRecipient( MailMessage.BCC_RECIPIENT, recipient )
	
					if ( checkVal == 0 )
		
						numRecipients += 1
			
					else
					
						echoDebug( Str.Format( 'Could not add bcc email address %1', recipient ) )
						ok = FALSE
						errMsg = [KERNEL_MESSAGE.FailedToAddRecipient]
						apiError = checkVal
						break
		
					end
					
				end
				
			end
		
		end
		
		if ( ok && ( numRecipients < 1 ) )
		
			ok = FALSE
			errMsg = [KERNEL_MESSAGE.FailedToAddRecipient]
		
		end

		//
		//add headers
		//
		// this code exist only 16.2.10
		// <<< 
		if ( ok && IsDefined(headers) )
			dynamic header
			for header in headers
				checkVal = newMessage.SetHeaderField(header.field, header.value)
			end
			
		end
		// >>>
		retVal.ok = ok
		retVal.errMsg = errMsg
		retVal.apiError = apiError
		retVal.mailMessage = newMessage

		return retVal

	end
	
	function void _test()
		String a = '19-C-01648-96WMC-TX-REP-00001.1'
		String b = a[:10]
		
		echo(a, b)
	
		/*Assoc p = KPODOCEXTENSION::Utils::SysUtils.GetAdminPrgCtx()
		Object prgCtx = p.prgCtx
		
		CAPICONNECT capiConn = prgCtx.fDBConnect.fConnection
		Assoc config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )	
		
		Assoc sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, config.SMTPSERVER, config.SMTPPORT)							
		
		String sender = config.DftMsgFromAddress
		
		List headers
		Assoc a 
		a = Assoc{'field': 'Disposition-Notification-To', 'value': 'gagari@kpo.kz'}	
		headers = List.SetAdd(headers, a)
		a =  Assoc{'field': 'Return-Receipt-To', 'value': 'gagari@kpo.kz'}	
		headers = List.SetAdd(headers, a)
		
		Dynamic status = KPOTRANSMITTALEXTENSION::MailUtils.SendMail(
					      		  prgCtx,
					      		  sessionSMTP.mailSession,\
					              {'gagari@kpo.kz'},\
					              sender,\
					              'test',\
					              '<b>test</b>',\
					              undefined,\
					              'text/html',\ 
					              undefined,\
					              undefined,\
					              undefined,\
					              undefined,\
					              headers )*/
		
	end


end

