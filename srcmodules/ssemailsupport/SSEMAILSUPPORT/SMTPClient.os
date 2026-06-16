package SSEMAILSUPPORT

public object SMTPClient inherits MULTIFILE::SMTPClient

	// Send EMail with file list as an attachment
	// attachmentFileList - list of file names	
	function Assoc SendMessageEx( \
		String	sender, \	// required fields
		List	recipients, \
		\
		List	toAddress = UNDEFINED, \	// header fields
		List	ccAddress = UNDEFINED, \	// header fields
		String	fromAddress = UNDEFINED, \
		String	replyTo = UNDEFINED, \
		String	subject = UNDEFINED, \
		\
		String	message = '', \	// message body and attachment
		String	bodyFileName = UNDEFINED, \
		String	bodyFileMime = UNDEFINED, \
		List	attachmentFileList = {} )
		
		Assoc		retval
		String		errMsg
		String		item
		
		Boolean		ok = TRUE
		Boolean		needEndMesg = FALSE
		Boolean		noSender = FALSE
		Boolean		noRecipient = FALSE
		Integer		addedRecipients = 0
		
		if Length( recipients ) <= 0
			ok = FALSE
			noRecipient = TRUE
			errMsg = [SSEMAILSUPPORT_LABELS.noRecipmentDefined]
			.Err( errMsg )
			
		elseif Length( sender ) <= 0
			ok = FALSE
			noSender = TRUE
			errMsg = 'No sender defined.[SendMessage()]'
			.Err( errMsg )
		end
		
		if ok
			if !.SetSender( sender ).ok
				ok = FALSE
				errMsg = 'Could not set sender.[SendMessage()]'
			end
		end
		
		if ok
			for item in recipients
				if ( item && IsDefined( item ) && .AddRecipient( item ).ok )
					addedRecipients += 1
				end
			end
			
			if 0 == addedRecipients
				ok = FALSE
				errMsg = 'E-mail addresses of notification recipients are missing. [SendMessage()]'
			elseif addedRecipients < Length( recipients )
				echo( 'Not all recipients are reachable.[SendMessage()]' )
			end
		end
		
		if ok
			// when send and recipient are sent, we need to end the message
			// no matter what happens afterward.
			needEndMesg = TRUE
			
			if !.BeginSendingData().ok
				ok = FALSE
				errMsg = 'Could not notify sending data.[SendMessage()]'
			end
		end
		
		if ok
			if !.SendMessageHeader( toAddress, fromAddress, replyTo, subject, undefined, ccAddress ).ok
				ok = FALSE
				errMsg = 'Could not send message header.[SendMessage()]'
			end
		end
		
		if ok
			if !.SendMessageBody( message, bodyFileName, bodyFileMime ).ok
				ok = FALSE
				errMsg = 'Could not send message body.[SendMessage()]'
			end
		end
		
		//SENDING ATTACHMENTS...
		
		if ok && ( Length( attachmentFileList ) > 0 )
			String attachmentFile
			
			for attachmentFile in attachmentFileList
				//if !.SendAttachment( attachment, attachmentMime, TRUE, attachmentDisplayName, attachmentEncoding ).ok
				if !.SendAttachment( attachmentFile, .GetMimeType(attachmentFile), TRUE, File.GetName(attachmentFile), UNDEFINED ).ok
					ok = FALSE
					errMsg = 'Could not send attachment.[SendMessage()]'
				end
			end	
		end
		
		if needEndMesg && ( !.EndSendingData().ok )
			ok = FALSE
			errMsg = 'Could not end sending data.[SendMessage()]'
		end
		
		retval.ok = ok
		retval.errMsg = errMsg
		retval.noSender = noSender
		retval.noRecipient = noRecipient
		
		return retval
	end
end
