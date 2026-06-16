package KPOJOC::Patches

public object #'eLink EventProcessor'# inherits ELINK::#'eLink EventProcessor'#
	override	Boolean	fEnabled = FALSE

	
	override function Assoc _SendSMTPMessage(
			Frame		session,
			Assoc		subscribers,
			Assoc		message,
			Boolean		sendHTML = FALSE )

		Assoc		attachment
		Assoc		result
		Assoc		retVal
		Dynamic		subscriber
		List		bccField
		List		toField
		String		errMsg
		String		errCode
		String		messageBody
		String		addr
		String 		sender

		Boolean		ok = TRUE
		Boolean		resend = TRUE
		Dynamic		config = session.Config().config
		Assoc		smtpClient = session.SMTPClient()
		List		addedRecipients = {}
		Object 		log = session.LogUtil()
		RecArray	attachmentsRecArray = RecArray.Create( 
			{	'fileName', 
				'displayName', 
				'encodingType', 
				'mimeType', 
				'stringData' 
			} )


		sender = session.Sender()

		// Set the recipient(s)

		for subscriber in subscribers

			if ( IsDefined( subscriber.MailAddress ) )

				addr = subscriber.mailAddress

			else

				addr = subscriber.PersonalEmail

			end

			if ( IsDefined( addr ) && ( Length( addr ) > 0 ) )

				addedRecipients = { @addedRecipients, addr }

			end

		end

		if ( Length( addedRecipients ) == 0 )

			ok = FALSE
			errMsg = [eLink_ErrMsg.CouldNotAddAnyRecipients]

		end

		if ( ok )

			// Set the To: field of the email.
			// Does the EventProcess want the email addresses to be in the To: field?

			if ( message.showEmailAddressesInToField )

				// Yes. Set the email addresses in To: field
				toField = addedRecipients

			else

				// No. Set the To: field with the default value "eLink Recipient".

				if ( IsFeature( message, "locale" ) )

					toField = { Str.Format( $eLink.Utils.XlateToLocaleString( [eLink_HTMLLabel.ELinkRecipient12], message.locale ),
									 	session.iGenericEventProcessor.NOREPLY,
										config.virtualHostname ) }

				else

					toField = session.ToField()

				end

				bccField = addedRecipients
				addedRecipients = {}

			end

			if ( sendHTML )

				messageBody = message.bodyHTML

			else

				// If the text message we are going to send contains HTML,
				// attach it instead of leaving HTML in the message body

				if ( $WebDsp.HTMLPkg.ContainsHTML( message.bodyText ) )

					// Create the attachment assoc
					attachment.String = message.bodyHTML
					attachment.MIMEType = .iUserConfigUtil.PREF_FORMAT_HTML
					// Do not xlate
					attachment.name = "message_body.html"
					attachment.maxSizeInBytes = Undefined

					// Add this attachment to the end of the existing attachments
					message.attachmentsString = attachment

				else

					messageBody = message.bodyText

				end

			end

			if ( IsDefined( message.attachmentsString ) && ( Length( message.attachmentsString ) ) != 0 )

				RecArray.AddRecord( 
					attachmentsRecArray, 
							{ Undefined, 
								attachment.name, 
								MailMessage.ENCODING_BASE64, 
								attachment.MIMEType, 
								attachment.String } )


			end

			if ( IsDefined( message.attachmentsFile ) && ( Length( message.attachmentsFile ) ) != 0 )

				for attachment in message.attachmentsFile

					// Is the attachment file name deinfed and the attachment is not the message body.

					if ( IsDefined( attachment.fileName ) && !attachment.SendAsMessageBody )

						// Yes.
						Assoc		fStat = File.Stat( attachment.fileName )

						if ( IsUndefined( attachment.maxSizeInBytes ) || 
									( IsDefined( fStat ) && ( fStat.( File.StatSize ) <= ( attachment.maxSizeinBytes * 1000 ) ) ) )

							// Add file attachment info to record
							RecArray.AddRecord( 
								attachmentsRecArray, 
								{ attachment.fileName, 
									attachment.name, 
									MailMessage.ENCODING_BASE64, 
									attachment.MIMEType } )


						else

							if ( IsDefined( fStat ) )

								errMsg = 'Unable to encode attachment file. Max size Limit. [_SendSMTPMessage()]'

							else

								errMsg = Str.Format( 'Unable to File.Stat( %1 ). [_SendSMTPMessage()]', attachment.fileName )

							end

							echo( "Returning OK = True, but errMsg set to: ", errMsg )

						end

					end

				end

			end

			//**** KPOJOC Patch start
			// add cc
			List cc = {}
			if Assoc.isKey(message, 'cc') and IsDefined(message.cc)
				cc = {@cc, @message.cc}
			end
			
			result = .ieLinkMessagesUtil.SendMaileLink(
								Undefined,
								smtpClient.mailSession,
								sender, // sender
								addedRecipients, // recipients
								toField, // toAddress
								message.from, // fromAddress
								subscriber.replyTo, // replyTo
								message.subject, // subject
								messageBody, // message
								Undefined, // bodyFileName
								subscriber.format, // bodyFileMime
								attachmentsRecArray,
								cc, // CC
								bccField, // Use 'BCC' as 'RCPT TO' field in order to display 'To' field properly.
				 				Undefined, // xHeaders
				 				Undefined, // forward
				 				message.Priority )
			
			// Send the error email to sender if there are any undeliverable addresses.

			if  ( Length( result.badAddresses ) > 0 )

				.EmailBadAddressesError( 
					smtpClient, 
								config, 
								log, 
								message.subject, 
								message.bodyText, 
								message.from, 
								result.badAddresses )


			end

			if ( !result.ok )

				ok = FALSE
				errMsg = result.errMsg
				errCode = result.errCode

				// Check errMsg for fatal SMTP errors.

				if ( isDefined( errCode ) && ( Str.StringToInteger( errCode ) >= 500 ) )

					// Caller should not re-attempt another send if SMTP reply code is 5yz.
					resend = FALSE

				end

			end

		else

			ok = FALSE
			errMsg = result.errMsg

		end

		if ( IsUndefined( retVal.ok ) )

			retVal.ok = ok
			retVal.errMsg = errMsg
			retVal.resend = resend

		end

		return retVal

	end

end
