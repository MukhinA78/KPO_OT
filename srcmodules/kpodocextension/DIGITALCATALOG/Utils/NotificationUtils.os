package DIGITALCATALOG::Utils

public Object NotificationUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	public function SendNotification(Object prgCtx, Dynamic templateData, List recipientsList, RecArray attachmentsRecArray = undefined, dynamic cc = undefined )
		
		string message
		assoc	config, configAssoc, sendRes
		SMTPSession	mailSession
		
		configAssoc.configMail = $LLAgent.Utils.ConfigLoad( prgCtx.fDBConnect.fConnection, 100 )
		config = configAssoc.configMail
		
		if ( !IsDefined( config ) )
			message = str.format( "Error: can't get mail config: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ) )
			return .err( str.format( "DIGITALCATALOG::Utils::NotificationUtils->SendNotification[ Get Config ]: ( %1 ) ",
						message ) )
		end
		
		// Create an instance of the SMTP Client
		sendRes = KERNEL::MailUtils.GetSMTPSession( prgCtx, 
													config.smtpServer, 
													config.smtpPort, 
													config.smtpssl, 
													config.smtpauth, 
													config.smtpUsername, 
													config.smtpPassword,
													config.smtpTimeout,
													config.SMTPHELOHostName )
			
		if ( !sendRes.ok || !IsDefined(sendRes.mailSession))
			message = str.format("Error: can't get mail session: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ))
			return .err( str.format( "DIGITALCATALOG::Utils::NotificationUtils->SendNotification[ Get SMTP Session ]: ( %1 ) ",
						message ) )
		end
		
		mailSession = sendRes.mailSession
		.log( str.format(	"Try to send message (subject: '%2') to %3: %1",
							Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ),
							templateData.subject, recipientsList ) )
		string from = "kpoWFProcessor@elink.kpo.kz" // sender
		Dynamic ccList = {}
		if( cc )
			Dynamic status
			status = $Collections.CollectionsUtils.GetEmailAddress( prgCtx, cc )
			if ( status.OK )
				
				ccList = List.SetUnion( ccList, status.recipients )
			end
		end
		
		sendRes = $KPONOTIFICATIONS.Utils.sendMessageWithAttachments(  prgCtx,
							mailSession,
							from, // sender
							recipientsList, // recipients
							recipientsList, // toAddress
							from, // fromAddress
							from, // replyTo
							templateData.subject, // subject
							templateData.messageBody, // message
							Undefined, // bodyFileName
							"text/html", // bodyFileMime
							attachmentsRecArray,
							ccList, // CC
							undefined, // Use 'BCC' as 'RCPT TO' field in order to display 'To' field properly.
			 				Undefined, // xHeaders
			 				Undefined, // forward
			 				undefined )
		
		if( !sendRes.ok )
			message = str.format("Error: send message return (%2) %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ), sendRes.errMsg) 
			return .err( str.format( "DIGITALCATALOG::Utils::NotificationUtils->SendNotification[ Send ]: ( %1 ) ",
						message ) )
		end
		
		.log( str.format( "----Send Messages Successfuly finished----: %1. Recipients : %2", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ), Str.ValueToString( recipientsList ) ) )
		return .ok()
	end
	
	public function Assoc Taging( Object prgCtx, \
		Dynamic		messageBody, \
		Dynamic		subject, \
		Dynamic		WorkID, \
		Dynamic		SubWorkID, \
		Dynamic		TaskID )
		
		assoc		data
		
		dynamic		alias, currentTaskInfo
		string		aliasName, aliasValue, DCTaskLink, url, taskTitle
		list		aliases
		integer		initialDocID
		
		Object	wapiCtx = prgCtx.WSession()
		currentTaskInfo = wapiCtx.LoadTaskStatus( \
			WorkID, \
			SubWorkID, \
			TaskID )
		
		if IsError(currentTaskInfo)
			return .err( str.format( "DIGITALCATALOG::Utils::NotificationUtils->Taging[ currentTaskInfo ]: ( %1 ) ",
						Str.String( currentTaskInfo ) ) )
		end
		if IsDefined(currentTaskInfo[1].Work_CustomData.wfinitiation.DocID)
			initialDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			taskTitle = currentTaskInfo[1].SubWorkTask_Title
		end
		/*
		assoc	cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		assoc	res = $PAWDATTRIBUTES.Utils.getAttrValue(
					prgCtx,
					initialDocID, cs.AttributesCategoryID,
					cs.ContractNumberAttributeID )
		string	contractNumber = ""
		if( res.ok && res.value[ 1 ] != undefined )
			contractNumber = res.value[ 1 ]
		end
		
		res = $PAWDATTRIBUTES.Utils.getAttrValue(
					prgCtx,
					initialDocID, cs.FeedBackCategoryID,
					cs.SNAttributeID )
		string	snNumber = ""
		if( res.ok && res.value[ 1 ] != undefined )
			snNumber = str.string( res.value[ 1 ] )
		end
		
		aliases = {@aliases, assoc{ "key":"PAWFBContractNumber", "value" : contractNumber } }
		aliases = {@aliases, assoc{ "key":"PAWFBsequenceNumber", "value" : snNumber } }
		
		*/
		url = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined ) 
		DCTaskLink = "<a href=""" + url + Str.Format("/otcs/cs.exe?func=ll&objID=%1&objAction=CreationWF", initialDocID ) + """>" + taskTitle + "</a>"
		aliases = {@aliases, assoc{ "key":"DCTaskLink", "value" : DCTaskLink } }
		
		for alias in aliases
			aliasName = '%' + str.Format( '%1', alias.Key ) + '%'
			if(alias.IsDate)
				aliasValue = IsDefined(alias.Value) ? Date.DateToString(alias.Value, '%d %B %y' ): ' - '
			else
				aliasValue = IsDefined(alias.Value) ? str.Format('%1', alias.Value): ' - '
			end
			
			string tempBody = ._ReplaceString(messageBody, aliasName, aliasValue)
			messageBody = tempBody
			string tempSubject = ._ReplaceString(subject, aliasName, aliasValue)
			subject = tempSubject
		end
		data = Assoc{ "messageBody":messageBody, "subject":subject }
		
		return .ok( data )
	end
	
	function string _ReplaceString(string source, string aliasName, string aliasValue)
	
		string replaced, result = source
		replaced = Str.ReplaceAll(result, aliasName, aliasValue)
		
		if IsDefined(replaced)
			result = replaced
		end
		
		return result
	end
end
