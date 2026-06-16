package SSEMAILSUPPORT

public object SSEMailSupportGlobals inherits KERNEL::Globals

	public		Object	eLinkMessagesUtil = SSEMAILSUPPORT::eLinkMessagesUtil
	override	List	f__InitObjs = { SSEMAILSUPPORT::#'SS EMailSupport WebModule'#, SSEMAILSUPPORT::#'SS EMailSupport RequestHandlerGroup'# }
	public		Object	Utils = SSEMAILSUPPORT::Utils::Utils
	//public		Object	SMTPClient = SSEMAILSUPPORT::SMTPClient
	
	// Send eMail Message via eLink (async)
	//
	public function Assoc SendELinkMail( 	\
		Object 	prgCtx, 		\
		List 	toAddresses,	\
		List	ccAddresses,	\
		String	subject,		\
		String	message,		\
		Integer	nodeid = Undefined, \
		String 	originIP = Undefined )
		
		
		return .eLinkMessagesUtil.AddMessage( 	\
				prgCtx, 		\
			 	toAddresses,	\
				ccAddresses,	\
				subject,		\
				message,		\
				nodeid, \
			 	originIP )	
		
	end

	// Send eMail Message via SMTP client (original)
	public function Assoc SendSMTPMail(
		CAPICONNECT connection, \
		List	recipients, \
		\
		List	toAddress = UNDEFINED, \	// header fields
		String	fromAddress = UNDEFINED, \
		String	replyTo = UNDEFINED, \
		String	subject = UNDEFINED, \
		\
		String	message = '', \	// message body and attachment
		String	bodyFileName = UNDEFINED, \
		String	bodyFileMime = UNDEFINED, \
		String	attachment = UNDEFINED , \
		String	attachmentMime = UNDEFINED, \
		String  attachmentDisplayName = UNDEFINED, \
		String  attachmentEncoding = UNDEFINED )
		
		Assoc		rtnVal
		String		sender
		
		Object		smtpClient = OS.NewTemp( $Kernel.SMTPClient )
		Assoc		config = $LLAgent.Utils.ConfigLoad( connection, 100 )
		String		server = config.SMTPServer
		Integer		port
		//String		hostname
		
		rtnVal.ok = TRUE
		
		if ( Length( server ) == 0 )
			
			rtnVal.errMsg = 'Mail Server is not configured'
			rtnVal.ok = FALSE
		else
		
			if IsUndefined( config.SMTPPortport )
				port = config.SMTPPort
			else
				port = 25
			end
			
			sender = config.DftMsgFromAddress
		end
		
		if ( rtnVal.ok )
			smtpClient.SMTPClient( server, port )
			rtnVal = smtpClient.Login()
		end
		
		if ( rtnVal.ok )
			rtnVal = smtpClient.SendMessage( sender, \
											recipients, \
											toAddress, \
											isDefined(fromAddress) ? fromAddress : config.DftMsgFromAddress, \
											isDefined(replyTo) ? replyTo : config.DftMsgReplyTo, \
											subject, \
											message, \
											bodyFileName, bodyFileMime, attachment, attachmentMime, attachmentDisplayName,\
											attachmentEncoding )
			smtpClient.Logout()
		end
		
		OS.Delete( smtpClient )
		return rtnVal
	end
	
	// Send eMail Message via SMTP client, with files attached to the mail
	// attachmentFileList - the List of FileNames, which should be sent
	public function Assoc SendSMTPMailWithFiles(
		CAPICONNECT connection,\
		List	recipients, \
		\
		List	toAddress = UNDEFINED, \	// header fields
		String	fromAddress = UNDEFINED, \
		String	replyTo = UNDEFINED, \
		String	subject = UNDEFINED, \
		\
		String	message = '', \				// message body and attachment
		String	bodyFileName = UNDEFINED, \
		String	bodyFileMime = UNDEFINED, \
		List	attachmentFileList = {},
		List	ccAdreses ={} )
		
		Assoc		rtnVal
		String		sender
		
		Object		smtpClient = OS.NewTemp( SSEMAILSUPPORT::SMTPClient )
		Assoc		config = $LLAgent.Utils.ConfigLoad( connection, 100 )
		String		server = config.SMTPServer
		Integer		port
		
		rtnVal.ok = TRUE
		
		if ( Length( server ) == 0 )
		
			rtnVal.errMsg = 'Mail Server is not configured'
			rtnVal.ok = FALSE
		else
		
			if IsUndefined( config.SMTPPortport )
				port = config.SMTPPort
			else
				port = 25
			end
			
			sender = config.DftMsgFromAddress
		end
		
		if ( rtnVal.ok )
			smtpClient.SMTPClient( server, port )
			rtnVal = smtpClient.Login()
		end
		
		if ( rtnVal.ok )
			rtnVal = smtpClient.SendMessageEx(	sender, recipients, toAddress, ccAdreses, isDefined(fromAddress) ? fromAddress : config.DftMsgFromAddress, isDefined(replyTo) ? replyTo : config.DftMsgReplyTo, subject, message, \
												bodyFileName, bodyFileMime, attachmentFileList )
			smtpClient.Logout()
		end
		
		OS.Delete( smtpClient )
		if( !rtnVal.ok && !rtnVal.errMsg )
			rtnVal.errMsg = "Error: Login or password is incorrect."
		end
		return rtnVal
	end
	
	// Send eMail Message via SMTP client, with Doc content files attached to the mail
	// nodeIds - List of Ids of documents with subtype = 144, which should be sent
	public function Assoc SendSMTPMailWithDocs(
		Object 	prgCtx,\
		List	recipients, \
		\
		List	toAddress = UNDEFINED, \	// header fields
		String	fromAddress = UNDEFINED, \
		String	replyTo = UNDEFINED, \
		String	subject = UNDEFINED, \
		\
		String	message = '', \	// message body and attachment
		String	bodyFileName = UNDEFINED, \
		String	bodyFileMime = UNDEFINED, \
		List	nodeIds = {},
		List	ccAdreses ={} )
		
		Assoc		rtnVal = Assoc.CreateAssoc()
		rtnVal.ok		=	true
		rtnVal.errMsg	= ""
		
		Integer		AttMaxSize
		Dynamic 	result
		String		filePath
		
		string fieldFrom = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
		
		if!( isUndefined( fieldFrom ) || fieldFrom == '' )
			fromAddress = fieldFrom
		end
		
		// load the settings from the database and validate
		
		result = $Multifile.Settings.Get( prgCtx )
		if result.ok
		
			Dynamic config = result.config
			
			AttMaxSize = config.emlatt_max_size
			//AttDisposition = config.att_disposition
			//maxAddresses = config.att_max_addresses
		else
			rtnVal.ok		=	false
			rtnVal.errMsg	=	result.errMsg
			return rtnVal
		end
		
		// generate a temporary location for compression
		
		result = $MULTIFILE.Utils.CreateUniquePath( prgCtx )
		if result.ok
			filePath = result.path
			//fileName = result.file
		else
			rtnVal.ok		=	false
			rtnVal.errMsg	= 	result.errMsg
			return rtnVal
		end
		
		////////////////////////////////////////////////////
		// extract files from the database
		////////////////////////////////////////////////////
		
		Object	extractPkg = (SSEMAILSUPPORT::ExtractionPkg).New()
		
		result = extractPkg.ExtractFilesFromProvider2( prgCtx, nodeIds, "Email", filePath, undefined, undefined)
		
		extractPkg.Delete()
		
		Integer	fileSize
		
		if result.ok
			fileSize = result.fFileSize
			//checking filesize
			if fileSize > AttMaxSize * 1024
				rtnVal.ok		=	false
				rtnVal.errMsg	= 	"ERROR: Total File size exceeds the Limit"
				
				.DeleteTempPath(filePath)
				return rtnVal
			end
			
		else
			rtnVal.ok		=	false
			rtnVal.errMsg	= 	Str.Format( [MULTIFILE_ERRMSG.ErrorInExtractingObjectsFromDatabase], result.errMsg )
			
			.DeleteTempPath(filePath)
			
			return rtnVal
		end
		
		//send them
		
		if rtnVal.ok
			List files = File.FileList(filePath)
			String currFile
			
			for currFile in files
				if File.IsDir(currFile)
					files = List.SetRemove(files, currFile)
				end
			end
			rtnVal = .SendSMTPMailWithFiles(prgCtx.fDbConnect.fConnection, recipients, toAddress, fromAddress, replyTo, subject, message, bodyFileName, bodyFileMime, files, ccAdreses)				
			.DeleteTempPath(filePath)
		end
		
		return rtnVal
	end
	
	public function Assoc SendSMTPMailFromTemplate(
		Object 	prgCtx,\
				List	recipients, \
				\
				List	toAddress, \	// header fields
				String	fromAddress, \
				String	replyTo, \
				String	templateId, \
				Assoc	replacementTags, \
				String	bodyFileName = UNDEFINED, \
				String	bodyFileMime = UNDEFINED,
				List	nodeIds = {},
				List	ccAdreses ={} )
		
		Assoc		rtnVal = Assoc.CreateAssoc()
		rtnVal.ok		=	true
		rtnVal.errMsg	= ""
		
		String subject = '', message = ''
		String query = 	"SELECT Subject, Message  FROM SSEmailTemplates WHERE TemplateID = :A1"
		Dynamic dbResults = $SSCommon.Utils.execSQL(prgCtx, this, query, FALSE, {templateId} )
		
		if !dbResults.ok
			
			rtnVal.ok = false
			rtnVal.errMsg = "Error: " + dbResults.errMsg
			return rtnVal
		else
			Dynamic recArr = dbResults.data[1]
			subject = recArr.Subject
			message = recArr.Message
		end
		
		.PrepareTags(prgCtx, replacementTags)
		
		message = .ReplaceTags(message, replacementTags)
		subject = .ReplaceTags(subject, replacementTags)
		
		rtnVal = .SendSMTPMailWithDocs(prgCtx, recipients, toAddress, fromAddress, replyTo, subject, message, bodyFileName, bodyFileMime, nodeIds, ccAdreses)
		return rtnVal
	end
	
	private function String ReplaceTags(String message, Assoc replacementTags)
		
		String key
		
		for key in Assoc.Keys(replacementTags)	
			String tagVal = Str.String(replacementTags.(key))
			message = Str.ReplaceAll(message, '%' + key + '%', tagVal)
		end
		return message
	end	
	
	private function Assoc PrepareTags(Object 	prgCtx, Assoc replacementTags)
		
		String key
		
		for key in Assoc.Keys(replacementTags)
			
			if key == 'DOCURL'
				
				replacementTags.( key ) = .GetDocLink(prgCtx, replacementTags.( key ) )
			end
		end
		
		return replacementTags
	end
	
	// Clean temp directory
	//
	private function DeleteTempPath( String	tempPath )
		// delete working zip directory
		if IsDefined( tempPath ) && Length( tempPath )
			$Kernel.FileUtils.DeleteRecursive( Str.Format( "%1%2", tempPath, File.Separator() ) )
		end		
	end
	
	private function String GetDocLink( Object prgCtx, Integer nodeID)
		
		Dynamic	iniValue = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'Livelink.WebInfo', 'URL' )
		
		String	urlPrefix = ''
		
		if IsNotError( iniValue ) && IsDefined(urlPrefix)
			urlPrefix = iniValue[1]
		end
		
		Dynamic Result = CAPI.Exec( prgCtx.fDBConnect.fConnection, 'SELECT Name FROM DTree WHERE DataID = :A1 ', nodeID )
		
		String docName = IsNotError( Result ) && IsDefined(Result) && Length(Result) > 0? Result[1].Name : 'Undefined name'
		
		String link = Str.Format("<a href='%1?func=ll&objId=%2&objAction=browse'>%3</a>", urlPrefix, nodeID, docName)
		
		return link
	end
	
	private function Test()
		
		Object adminPrgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc replacementTags = Assoc.CreateAssoc()
		
		replacementTags.Sir = "Dear Sir "
		replacementTags.We = "We"
		replacementTags.Date = "26.06.2015"
		replacementTags.DOCURL = 145688
		
		.SendSMTPMailFromTemplate(
			adminPrgCtx, \
			{'mukhial@kpo.kz'}, \
			{'Test data'}, \
			undefined, \
			undefined, \
			"Template1", \
			replacementTags, \
			UNDEFINED, \
			'text/html', \
			{172752} )
	end
end
