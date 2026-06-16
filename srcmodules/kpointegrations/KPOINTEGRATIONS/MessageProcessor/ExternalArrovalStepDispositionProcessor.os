package KPOINTEGRATIONS::MessageProcessor

public Object ExternalArrovalStepDispositionProcessor inherits ELINK::eLinkObjects::MessageProcessor::WorkflowMessageProcessor::WorkflowStepProcessor::WorkflowStepDispositionProcessor

	override	String	fHTMLConfirmationEmail = 'EAConfirmation'
	override	String	fHTMLErrorEmail = 'EAError'
	override	List	fKeys = { '0|externalapproval' }
	public 		String 	fSystemid
	public 		String  fFromEmail = "External approval subsystem <devnull@elink.kpo.kz>"
	
	/*
	 * Prepare need register this object in elink subsystem like this:
	 * $eLink.ieLinkMessageProcessorRegistrar.iRegistry.Instance().Add(globals.ExternalApprovalStepDispositionProcessor.fKeys[1], globals.ExternalApprovalStepDispositionProcessor)
	 * in KPOINTEGRATIONSRoot.Startup
	 */
	override function Assoc Init(
		Assoc		message,
		Assoc		user )
		
		Assoc		retval = assoc{"ok":true, "errMsg":Undefined}
		Boolean		ok = TRUE
		String		errMsg
		//.fModule = $Kernel.ModuleSubsystem.GetItem( "eLink" )
		
		.fEmailAddress = .iMessageUtil.GetEmailAddress( message.header.From ).address
		
		/*
		if ( ok )
			.fUserInfo = ._GetUserByEmail( .fEmailAddress, session )
			// Does the user exist in Livelink?
			if ( !.fUserInfo.ok )
				// No.
				ok = FALSE
				errMsg = errMsg = Str.Format( [ELINK_ERRMSG.CouldNotVerifyTheIdentity1], .fEmailAddress )
			end
		end
		// Create the user session
		if ( ok )
			// Create a user session
			result = $eLink.Utils.CreateUserSession( session.PrgCtx(), .fUserInfo.userID )
			// Did we create the user Session?
			if ( result.ok )
				.fUserPrgCtx = result.PrgCtx
			else
				// No.
				ok = FALSE
				retval = result
			end
		end
		*/
		
		if ( IsUndefined( retval.ok ) )
			
			retval.ok = ok
			retval.errmsg = errMsg
		end
		
		return retval
	end
	
	/*public*/
	override function Assoc Execute(\
		Assoc		message,\
		Assoc		user,\
		Assoc		obj,\
		String		alias		= '' )
		
		Assoc		retval = assoc{"ok":true, "errMsg":Undefined}
		Assoc		result
		Assoc		attachment
		Assoc		aAssoc
		
		Boolean		found = FALSE
		Boolean		ok = TRUE
		Dynamic		apiError
		Frame		session = $eLink.Session
		//List		filesReceived = {}			// all email attachments.
		List		filesNotRestricted = {}		// email attachments that are not restricted by mimetype or ext settings.
		List		filesRestricted = {}		// email attachments that are restricted by mimetype or ext settings.
		List		filesPrepared = {}			// attachments that are prepared to be created in LL
		List		filesAdded = {}				// attachments that are created in LL.
		List		filesFailed = {}			// attachments received that are not created and nor restricted. It fails due to perm or other reasons.
		String		errMsg
		Integer		answer
		String		performer		// The user that actually performed the task.
		Boolean		suppressConfirmation = FALSE
		String		comment
		Assoc		createInfo
		RecArray	attachmentsToSAP = RecArray.Create({"ID", "NAME"})
		Integer		attachmentRootFolder, attachmentParentID
		
		List		addressParams = message.AddressParams
		
		if ( Length( addressParams ) >= 5 )
			
			// Must be a workflow action request.
			.fSystemid = addressParams[ 3 ]
			.fWorkid = Str.StringToInteger( addressParams[ 4 ] )
			.fTaskid = Str.StringToInteger( addressParams[ 5 ] )
		else
			
			ok = FALSE
			errMsg = Str.Format( [ELINK_ERRMSG.InvalidParametersInTheDynamicEmailAddress1], .fEmailAddress )
		end
		
		// Get taskInfo and check initial message
		if ( ok )
			assoc res = $KPOINTEGRATIONS.Utils.GetExternalApprovalAudit(
				session.PrgCtx(),
				.fSystemid,
				.fWorkid,
				.fTaskid,
				1 ) // event_id = 1 - sent to user
			
			if ( res.ok )
				if length(res.data) > 0
					.fTaskInfo = res.data[1]
				else
					ok = false
					errmsg = "No data found"
				end
			else
				ok = FALSE
				errmsg = res.errMsg
			end
		end
		
		// Check task already done
		if (ok)
			assoc res = $KPOINTEGRATIONS.Utils.GetExternalApprovalAudit(
				session.PrgCtx(),
				.fSystemid,
				.fWorkid,
				.fTaskid,
				2) // event_id = 2 - sent to sap
				
			if ( res.ok )
				if length(res.data) > 0
					ok = false
					errmsg = "This task alredy done"
				end
			else
				ok = FALSE
				errmsg = res.errMsg
			end
		end
		
		if ( ok )
			// Get the disposition from the parameters. The disposition could be Undefined.
			answer = ._GetSelectedDisposition( message )
			//assigneeID = taskInfo.SubWorkTask_PerformerID
			performer = .fEmailAddress
			if IsDefined(.fTaskInfo.sender)
				.fFromEmail = .fTaskInfo.sender
			end
			
			// Check performer
			if !(Str.Lower(performer) in Str.StringToValue(Str.Lower(.fTaskInfo.recipients)))
				errMsg = [ELINK_ERRMSG.YouWereNotAssignedTheTask]
				ok = false
			end
		end
		// Parse the attachments.
		
		if ( ok )
			
			result = .iMessageUtil.GetMessageAttachments( message )
			
			if ( result.ok )
				
				//filesReceived = Assoc.Items( result.attachments )
				
				for attachment in result.attachments
					
					result = ._RestrictedAttachment( attachment.mimeType, attachment.FileName )
					
					// Is the file restricted?	
					
					if ( result.OK )
						
						// No.
						filesNotRestricted = { @filesNotRestricted, attachment }
					else
						
						// Yes. Add it to the restricted list.
						filesRestricted = { @filesRestricted, attachment }
					end
				end
			else
				
				ok = FALSE
				errMsg = [ELINK_ERRMSG.CouldNotParseTheAttachmentsFromTheEmailMessage]
			end
		end
		
		// Process the task with disposition.
		
		if ( ok )
			
			// Prepare attachments
			
			String stmt = "select ss.VALUE from SAPDM_SETTINGS ss where ss.[KEY] = (select sp.SYSTEM_ID from SAPDM_PARAMETERS sp where sp.PARAMNAME = 'ExternalApprovalAttachFolder')"
			result = $SSCOMMON.Utils.execSQL( session.PrgCtx(), this, stmt, false)
				
			if result.ok && length(result.data) > 0
				attachmentRootFolder = Str.StringToInteger( result.data[1].Value )
			else	
				ok = false
				errMsg = 'Cannot get SAPDM settings "ExternalApprovalAttachFolder"'
			end
		end
		if ( ok )
			filesPrepared = ._PrepareAttachments( filesNotRestricted )
			
			if length(filesPrepared) > 0
				String folderName = Str.Format("%1.%2.%3_%4", .fTaskInfo.sys_id, .fTaskInfo.wf_id, .fTaskInfo.step_id, Date.DateToString(Date.Now(), "%Y%m%d_%H%M%S"))
				result = $KPOINTEGRATIONS.Utils.CreateAttachFolder( session.PrgCtx(), attachmentRootFolder, folderName)
				if !result.ok
					ok = false
					retVal = assoc{"ok":false, "errMsg":"Cannot save attachments from email: " + result.errMsg}
				else
					attachmentParentID = result.node.pID
				end 
			end
		end
		
		if ( ok )
			// Create the files in the attachment folder.
			for createInfo in filesPrepared
				result = .UpdateFile( session.PrgCtx(), attachmentParentID, createInfo )
				
				// was the file created sucessfully?
				if ( result.ok )
					filesAdded = List.SetAdd( filesAdded, createInfo )
					RecArray.AddRecord(attachmentsToSAP, {result.node.pID, result.node.pName})
				end
			end
		end
		
		if (ok)
			
			comment = ._HTMLtoPlainText(message.body)
			
			//send answer to SAP
			
			result = $KPOINTEGRATIONS.Utils.SendAnswerToSAP(session.PrgCtx(), .fTaskInfo.sys_id, .fTaskInfo.wf_id, .fTaskInfo.step_id, 
					true, //ok
					"", //errMsg
					answer,
					.fEmailAddress, 
					comment, 
					attachmentsToSAP)
			if !result.ok
				ok = false
				retVal = assoc{"ok":false, "errMsg":"Error from SAP RFC: " + result.errMsg}
			end 
			
		end
		
		// Delete the temp files.
		
		for aAssoc in filesPrepared
			
			File.Delete( aAssoc.VersionFile )
		end
		
		// Generate the failed file list.
		// Loop through all files that are not restricted.
		
		for attachment in filesNotRestricted
			
			// Loop the files successfully created.
			
			for aAssoc in filesAdded
				
				// Can we find the file in created list?
				
				if ( aAssoc.FileName == attachment.FileName )
					
					// Yes.
					found = TRUE
					break
				end
			end
			
			// Was the file in created list?
			
			if ( !found )
				
				// No. Add it to filesFailed
				filesFailed = { @filesFailed, attachment }
			end
			
			found = FALSE
		end
		
		if ( ok )
			
			if ( !suppressConfirmation )
				
				// Prepare the data to the email html
				Assoc   data
				
				data.step_name = Str.StringToValue(.fTaskInfo.additional_info).step_name
				data.Subject = .fTaskInfo.Subject
				
				//data.Disposition = dispositionString
				//data.FilesReceived = filesReceived
				//data.FilesAdded = filesAdded
				//data.FilesRestricted = filesRestricted
				//data.FilesFailed = filesFailed
				
				// Get the display name of the performer
				//data.PerformerDisplayName = $LLIAPI.UsersPkg.UserDisplayNameGet( prgCtx, performer )
				
				// Send the confirmation email. Don't return error status from here. It should be be captured.
				._SendConfirmationEmail( session, message, obj, { .fEmailAddress }, data )
				
			end
		else
			
			retval.ok = FALSE
			retval.apiError = apiError
			
			if ( IsUndefined( retval.errMsg ) )
				
				retval.errMsg = errMsg
			end
			
			// Don't allow the eLink agent to send error email to sender since we are sending it by ourself.
			retval.SendErrorEmailToSender = FALSE
			
			// Prepare data to the error email
			Assoc	data
			data.errMsg = errMsg
			
			//data.workid = .fWorkID
			//data.disposition = answer
			//data.dispositionString = dispositionString
			//data.errMsg = retval.errMsg
			//data.apiError = retval.apiError
			
			session.iLogUtil.ErrorMsg(
				Str.Format( 'Sending user step error by email. Error message: %1. ApiError: %2.', retval.errMsg, retval.apiError ) )
			
			// Send our own error email to the sender.
			._SendErrorEmail( session, message, Undefined, { .fEmailAddress }, data )
		end
		
		result = $KPOINTEGRATIONS.Utils.SetAuditExternalApproval(
					session.PrgCtx(),
					Str.Upper(.fSystemid),
					.fWorkid,
					.fTaskid,
					retVal.ok ? 2 : -2, // success answer from user or error sending to sap
					{Str.Lower(.fEmailAddress)},
					IsFeature(message.header, "CC") ?  {message.header.("CC")} : Undefined,
					message.header.subject,
					comment,
					.fFromEmail, //sender
					Undefined, // additional info
					retVal.errMsg, // errMsg
					RecArray.ColumnToList(attachmentsToSAP, "ID"),
					answer) 
		if !result.ok
			ok = false
			retVal = assoc{"ok":false, "errMsg":"Email from performer processed, but not saved to audit: " + result.errMsg}
		end
		
		return retval
	end
	
	override function Assoc _SendConfirmationEmail(
		Frame		eLinkSession,
		Assoc		message,
		Object		obj,
		List		toList,
		Assoc		data )
		
		Assoc	retval
		Assoc	repTags =	Assoc{ 
				"Subject": data.Subject,
				"step_name": ( IsFeature( data, "step_name") && data.step_name) ? data.step_name :""}
		
		Dynamic sendRes = $Ssemailsupport.SendSMTPMailFromTemplate( eLinkSession.PrgCtx(), \
						toList, // List	recipients, \
						toList, // header fields
						.fFromEmail, //String	fromAddress, \
						.fFromEmail, //String	replyTo, \
						"EAConfirmation", //String	templateId, \
						repTags,//Assoc	replacementTags, \
						UNDEFINED,//String	bodyFileName = UNDEFINED, \
						'text/html',//String	bodyFileMime = UNDEFINED,
						{}//List	nodeIds = {}
					)

		echo(sendRes)
		return retval
	end
	
	override function Assoc _SendErrorEmail(
		Frame		eLinkSession,
		Assoc		message,
		Object		obj,
		List		toList,
		Assoc		data )
		
		Assoc	retval
		Assoc	repTags =	Assoc{ 
				"Subject": data.Subject,
				"step_name": ( IsFeature( data, "step_name") && data.step_name) ? data.step_name :"",
				"answer_subject":message.header.subject,
				"recipient":message.header.From,
				"answer_elink_adress":message.header.("To"),
				"errMsg": data.errMsg}
		
		Dynamic sendRes = $Ssemailsupport.SendSMTPMailFromTemplate( eLinkSession.PrgCtx(), \
						toList, //List	recipients, \
						toList, // header fields
						.fFromEmail, //String	fromAddress, \
						.fFromEmail, //String	replyTo, \
						"EAError", //String	templateId, \
						repTags,//Assoc	replacementTags, \
						UNDEFINED,//String	bodyFileName = UNDEFINED, \
						'text/html',//String	bodyFileMime = UNDEFINED,
						{}//List	nodeIds = {}
					)
		
		echo(sendRes)
		return retval
	end
	
	function String _HTMLtoPlainText(String body)
		
		String comment = .iWorkflowUtil.PrepareComment( body )
		
		String	tmpresult
		
		// remove all html tags	
		tmpresult = Pattern.Change( comment, '@<[!@>]+@>', '' )
		comment = IsDefined( tmpresult ) ? tmpresult : comment
		
		tmpresult = Pattern.Change( comment, '&nbsp;', ' ' )
		comment = IsDefined( tmpresult ) ? tmpresult : comment
		
		comment  = Str.Compress(comment)
		comment = Str.Trim(comment)
		
		// remove all \\r duplicates characters
		List elements = Str.Elements(comment, Str.CR)
		String theElement
		List newElements = {}
		for theElement in elements
			if !(length(Str.Trim(theElement)) == 0)
				newElements = {@newElements, theElement}
			end	
		end
		comment = Str.Join(newElements, Str.CR)
		
		return comment
	end
	
	function Assoc UpdateFile(	\
		Object		prgctx,		\
		Integer		parentid,	\
		Assoc		createInfo )
		
		Assoc		opts
		Assoc		retVal
		Assoc		tempInfo
		Dynamic		stat
		String		llname
		
		DAPINODE	parent = DAPI.GetNodeById( prgCtx.DapiSess(), DAPI.BY_DATAID, parentid )
		Object		llnode = $LLIApi.LLNodeSubsystem.GetItem( $TypeDocument )   //  Document LLNode.
		
		if ( IsNotError( parent ) )
			
			opts.InheritNode = parent
			createInfo.platform = DAPI.PLATFORM_WINDOWS
			createInfo.InheritNode = parent
			
			tempInfo = Assoc.Copy( createInfo )
			
			if ( IsUndefined( tempInfo.Name ) || ( tempInfo.Name == '' ) )
				tempInfo.Name = [WEBWORK_HTMLLABEL.Attachment]
			end
			
			if ( IsUndefined( tempInfo.FileName ) || ( tempInfo.FileName == '' ) )
				tempInfo.FileName = [WEBWORK_HTMLLABEL.Attachment]
			end
			
			llname = tempInfo.Name
			
			DAPINODE node=DAPI.GetNode( llname,parent )
			
			if ( Type( node ) != Type( parent ) )
				
				// Need to make a new node
				
				stat = llnode.NodeAlloc( parent, llname, opts, Undefined )
				
				if ( stat.ok )
					
					node = stat.node
					
					stat = llnode.NodeCreate( node, parent, tempInfo )
					
					if ( stat.ok )
						retVal.ok = true
						retVal.node = stat.node
					else
						retVal = stat
					end
				else
					retVal = stat
				end
			else
				stat = llnode.NodeAddVersion( node, tempInfo )
				
				if ( stat.ok )
					retVal.ok = true
				else
					retVal = stat
				end
			end
		else
			retVal.ok = false
			retVal.error = parent
		end	
		
		return retVal
	end
end
