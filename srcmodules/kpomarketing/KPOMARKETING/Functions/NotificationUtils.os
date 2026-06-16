package KPOMARKETING::Functions

public Object NotificationUtils inherits KPOMARKETING::KPOMarketingRoot
	
	public function Assoc TagNotification( Object prgCtx, \
		Dynamic messageBody, \
		Dynamic		subject, \
		Dynamic		WorkID, \
		Dynamic SubWorkID,  \
		Dynamic TaskID )
		Assoc   data
		
		Assoc res = $KPOMARKETING.WfAttrUtils.GetListAllAttributes(WorkID, SubWorkID, TaskID)
		List attrDictionary = {}
		
		if (res.ok)
			attrDictionary = res.value
		end
		
		if( IsDefined(attrDictionary) && Length(attrDictionary) > 0 )
			Dynamic alias
			string aliasName, aliasValue
			for alias in attrDictionary
				aliasName = '%' + str.Format('%1', alias.Key) + '%'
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
		end	
		data = Assoc{ "messageBody":messageBody, "subject":subject }
		
		return .OK(data)
	end
	
	function string _ReplaceString(string source, string aliasName, string aliasValue)
	
		string replaced, result = source
		replaced = Str.ReplaceAll(result, aliasName, aliasValue)
		
		if IsDefined(replaced)
			result = replaced
		end
		
		return result
	end

	function void _Test()
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		//Dynamic workId = 7454013, taskid = 15, subWorkId = 7454013 //2.9
		//Dynamic workId = 7457530, taskid = 6, subWorkId = 7457530	 //2.8
		//Dynamic workId = 7458309, taskid = 2, subWorkId = 7458309	 //2.6
		//Dynamic workId = 7460945, taskid = 3, subWorkId = 7460945	 //2.12
		//Dynamic workId = 7475343, taskid = 2, subWorkId = 7475343 //2.7
		//Dynamic workId = 7475845, taskid = 4, subWorkId = 7475845 //2.5
		
		Dynamic workId = 7494491//, taskid = 15, subWorkId = 7494491 //2.9
		
		//String	notificationTemplateId,	wfAttrName = 'ResultNotificationTemplateId' //'AssignNotificationTemplateId'
		
		Object wSession = prgCtx.WSession()
		if !IsDefined(wSession)
			.LOG( Str.Format( [KPOMARKETING.CantGetWorkAttributes], 'wSession is not defined' ) )
		end
		WAPIWORK work = wSession.AllocWork()
		if !IsDefined( work )
			.LOG(Str.Format([KPOMARKETING.CantLoadWAPIWORK], workID))
		end 
		WAPI.AccessWork( work, workID, workID )
		
		WAPI.FreeWork(work)
		echo('12131')
	end
	
	public function SendNotification(Object prgCtx, Dynamic templateData, List recipientsList, RecArray attachmentsRecArray = undefined)
		string message
		assoc	config, configAssoc, sendRes
		SMTPSession	mailSession
		configAssoc.configMail = $LLAgent.Utils.ConfigLoad( prgCtx.fDBConnect.fConnection, 100 )
		config = configAssoc.configMail
		
		if ( !IsDefined( config ) )
			message = str.format("Error: can't get mail config: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ))
			.LOG( message )
			return .ERR( message )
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
			.LOG( message )
			return .ERR(message)
		end
		
		mailSession = sendRes.mailSession
		.LOG(str.format("Try to send message (subject: '%2') to %3: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ), templateData.subject, recipientsList))
		//string from = "kpoWFProcessor@elink.kpo.kz" // sender
		String from = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
		sendRes = $KPONOTIFICATIONS.Utils.sendMessageWithAttachments( prgCtx,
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
			undefined, // CC
			undefined, // Use 'BCC' as 'RCPT TO' field in order to display 'To' field properly.
			Undefined, // xHeaders
			Undefined, // forward
			undefined )
		
		if( !sendRes.ok )
			message = str.format("Error: send message return (%2) %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ), sendRes.errMsg) 
			.LOG( message )
			return .ERR( message )
		end
	
		.LOG(str.format( "----Successfuly finished----: %1", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ) ) )
		return .OK()
	end
	
	public function Assoc GetTemplateData(Object prgCtx, string NotificationTemplateId)
		
		string	sqlStr = str.Format( "select * from [SSEmailTemplates] where TemplateID = '%1'", NotificationTemplateId)
		Assoc res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		if(!res.OK || !IsDefined(res.data) || Length(res.data) == 0 ) 
			return .ERR( str.Format([KPOMARKETING.CantGetNotificationTemplate], NotificationTemplateId))
		end
		
		Assoc template = Assoc.FromRecord(res.data[1])
		
		return .OK( template )
	end
	
	/*
	 Return attachments for notification from folder, that find into attachments workflow by folder name 
	 */
	function Assoc GetRecArrayAttachments( \
		Object prgCtx, \
		WAPIWORK work, \
		Dynamic workID,
		String folderName )
		
		Assoc retVal, res
		retVal.OK = TRUE
		retval.errMsg = ''
		
		res = $KPOMARKETING.NodeUtils.GetNodesByAttachFolderName(prgCtx, work, workId, folderName)
		
		if( !res.ok )
			return res
		end
		
		List attachments = res.value
		
		if( !IsDefined(attachments) || Length(attachments) == 0)
		
			retVal.value = undefined
			return retVal
			
		end
		
		RecArray	attachmentsRecArray = RecArray.Create( {
					'fileName',
					'displayName',
					'encodingType',
					'mimeType',
					'stringData'
			} )
			
		DAPINODE attachNode
		
		for attachNode in attachments
			
			if ( attachNode.pSUBTYPE == 144 )
				
				Assoc	bytesData = $KPOMARKETING.NodeUtils.GetNodeBytes( attachNode )
				if( bytesData.ok )
					
					Dynamic filespec = $KPOMARKETING.FileUtils.PutDataInFile(
										bytesData.data.Bytes,
										"C:\\OPENTEXT\\Temp\\elink\\",
										TRUE )
					
					RecArray.AddRecord(
						attachmentsRecArray, {
						filespec,
											   attachNode.pName,
											   MailMessage.ENCODING_BASE64,
											   $KPOMARKETING.FileUtils.GetMimeTypeByFileName( attachNode.pName ),
											   undefined } )
				end
			end
		end
		
		retVal.value = attachmentsRecArray
		return retVal
	end	
end