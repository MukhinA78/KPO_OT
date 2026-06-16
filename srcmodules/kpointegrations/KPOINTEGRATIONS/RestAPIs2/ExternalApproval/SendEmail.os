package KPOINTEGRATIONS::RestAPIs2::ExternalApproval

public Object SendEmail inherits KPOINTEGRATIONS::RestAPIs2::ExternalApproval::ExternalApproval
	override	String	fAction = "SendEmail"
				Assoc 	fInputParams
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'sys_id'			, StringType	, 'sap system id'	, false },
						{ 'wf_id'			, StringType	, 'workflow id'		, false },
						{ 'step_id'			, StringType	, 'step id'			, false },
						{ 'subject'			, StringType	, 'subject'			, false },
						{ 'htmlbody'		, StringType	, 'html body'		, false },
						{ 'recipients'		, StringType	, 'recipients'		, false },
						{ 'cc'				, StringType	, 'cc'				, false },
						{ 'additional_info'	, StringType	, 'additional_info'	, true	, undefined },
						{ 'attachments'		, StringType	, 'CS ids of files'	, true	, '{}'},
						{ 'sender'			, StringType	, 'sender and return address', true	, "External approval subsystem <devnull@elink.kpo.kz>" }
						
					 }
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		assoc retVal = assoc{"ok":true, "status":"Message received from SAP", "errMsg":""}
				
		Integer status = 0
		String errMsg = Undefined
		Record ar
		RecArray attachmentsRecArray
		
		assoc res = .checkInputParams(self.fEnvelope)
		
		
		if res.ok
			if Length(.fInputParams.attachments) > 0
				res = $KPONOTIFICATIONS.Utils.prepareAttachments(prgCtx, .fInputParams.attachments)
				
				if !res.ok
					status = -1
					errMsg = res.errMsg
					retVal = assoc{"ok":false, "errMsg":res.errMsg}
				else
					attachmentsRecArray = res.data
					res = $KPONOTIFICATIONS.Utils.sendMessageWithAttachments(  prgCtx,
								Undefined,
								.fInputParams.sender, // sender
								.fInputParams.recipients, // recipients
								.fInputParams.recipients, // toAddress
								.fInputParams.sender, // fromAddress
								.fInputParams.sender, // replyTo
								.fInputParams.subject, // subject
								.fInputParams.htmlbody, // message
								Undefined, // bodyFileName
								"text/html", // bodyFileMime
								attachmentsRecArray, //attachments
								.fInputParams.cc, // CC
								undefined, // Use 'BCC' as 'RCPT TO' field in order to display 'To' field properly.
				 				Undefined, // xHeaders
				 				Undefined, // forward
				 				undefined )
				 	if res.ok
						status = 1
						retVal = assoc{"ok":true, "status":"Email sent to recipient", "errMsg":""}
					else
						status = -1
						errMsg = res.errMsg
						retVal = assoc{"ok":false, "errMsg":res.errMsg}
					end	
				end
				for ar in attachmentsRecArray
					File.Delete( ar.fileName ) 
				end
				
			else
	
				res = $KPONOTIFICATIONS.Utils.sendMessage( prgCtx, \
						.fInputParams.recipients, \
						.fInputParams.cc, \
						.fInputParams.sender, \
						.fInputParams.htmlbody, \
						.fInputParams.subject )
			end
		end
			
		if res.ok
			status = 1
			retVal = assoc{"ok":true, "status":"Email sent to recipient", "errMsg":""}
		else
			status = -1
			errMsg = res.errMsg
			retVal = assoc{"ok":false, "errMsg":res.errMsg}
		end
		
		res = $KPOINTEGRATIONS.Utils.SetAuditExternalApproval(
			prgCtx,
			.fInputParams.sys_id,
			.fInputParams.wf_id,
			.fInputParams.step_id,
			status,
			.fInputParams.recipients,
			.fInputParams.cc,
			.fInputParams.subject,
			.fInputParams.htmlbody,
			.fInputParams.sender,
			.fInputParams.additional_info,
			errMsg,
			.fInputParams.attachments)
			
		if !res.ok
			retVal = assoc{"ok":false, "errMsg":"Email sent to recipient, but not saved to audit: " + res.errMsg}
		end
	
		.result( self, retVal )
	end
	
	function Assoc checkInputParams(Assoc envelope)
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined}
		
		.fInputParams.sys_id = "null"
		.fInputParams.wf_id = 0
		.fInputParams.step_id = 0
		.fInputParams.recipients = {}
		.fInputParams.cc = undefined
		.fInputParams.subject = ''
		.fInputParams.htmlbody = ''
		.fInputParams.additional_info = undefined
		.fInputParams.attachments = undefined
		.fInputParams.sender = ''
				
		if !._convertInputParam(envelope, "sys_id", StringType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "sys_id")}
		end
		
		if !._convertInputParam(envelope, "wf_id", IntegerType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "wf_id")}
		end
		
		if !._convertInputParam(envelope, "step_id", IntegerType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "step_id")}
		end
		
		if !._convertInputParam(envelope, "subject", StringType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "subject")}
		end
		
		if !._convertInputParam(envelope, "htmlbody", StringType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "htmlbody")}
		end
		
		if !._convertInputParam(envelope, "recipients", ListType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "recipients")}
		end
		
		if !._convertInputParam(envelope, "recipients", ListType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "recipients")}
		end
		
		if !._convertInputParam(envelope, "cc", ListType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "cc")}
		end
		
		if !._convertInputParam(envelope, "additional_info", Assoc.AssocType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "additional_info")}
		end
		
		if !._convertInputParam(envelope, "attachments", ListType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "attachments")}
		end		
		
		if !._convertInputParam(envelope, "sender", StringType)
			return assoc{"ok":false, "errMsg":Str.Format("Incorrect input param '%1'", "sender")}
		end
		
		return retVal
	end
	
	function boolean _convertInputParam(Assoc envelope, String paramName, Integer paramType)
		
		Dynamic data
		if IsFeature(envelope, paramName) && IsDefined(envelope.(paramName))
			if paramType == StringType
				.fInputParams.(paramName) = envelope.(paramName)
				return true
			end
			data = Str.StringToValue(envelope.(paramName))
			if IsDefined(data) && Type(data) == paramType
				.fInputParams.(paramName) = data
				return true	
			else
				return false	
			end
		else		
			return false
		end
	end
end
