package KPOMARKETING::WorkspaceSubsystem

public Object KPOMarketingWorkspaceSubsystem inherits KERNEL::Subsystem
	public string NameService = ''
	public Boolean fEnabled = false
	public String TemplateNickName = ''
	public String ParentNickName = ''
	public String CategoryNickName = ''
	public String AttachmentFolderName = ''
	public String NotificationTemplateId = ''
	public String NotUpdate_AttrTag = "Not_Updated_Attr"
	public String CDTS_Info_AttrTag = "CDTS_Info"
	public String NodeLink_AttrTag = "Node_Link"
	public Object _Logger = undefined
	
	public function void __Init()
		if ( .fEnabled )
			//scheduler.DebugBreak()
			Object obj = OS.NewTemp(this)
			Object subsystem = $KPOMARKETING.WorkspaceSubsystem
			if !IsDefined(subsystem.fRegistry)
				subsystem.fRegistry = Assoc.CreateAssoc()
			end
			subsystem.RegisterItem( obj, .NameService)
		end	
	end
	
	override function Object New()
		Object  subsystem = OS.NewTemp(this)
		subsystem.fRegistry = Assoc.CreateAssoc()
		return subsystem
	end
	
	override function void RegisterItem(Object item, Dynamic key)
		.fRegistry.(key) = item
	end
	
	function Object GetLogger()
		if(!IsDefined(._Logger))
			._Logger = $KPOMARKETING.Logger.New(Logging.LEVEL_ERROR, .NameService)
		end
		return ._Logger
	end
	
	override function Object GetItem(Dynamic key = undefined)
		if !IsDefined(.fRegistry) || !Assoc.IsKey(.fRegistry, key)
			return $KPOMARKETING.ERR('Object with key="%1" not enabled.', key)
		end
		return $KPOMARKETING.OK(.fRegistry.(key))
	end
	
	function Assoc Create(Object prgCtx, \
						  Assoc attrValues, \
						  string pName = undefined
						  )
		Assoc res, rtnVal
		rtnVal.errMsg = ""
		rtnVal.ok = true
		DAPINODE parentNode, bwTemplate, catNode
		Frame attrData
		string errorMessage
		res = $KPOMARKETING.NodeUtils.GetNodeByNickname(prgCtx, .ParentNickName)
		
		if(!res.ok)
			.GetLogger().ErrorLog( str.Format("%2 Create failed: %1", res.errMsg, .NameService))
			return res
		end
		parentNode = res.Value
		
		if(!IsDefined(parentNode))
			errorMessage = Str.Format([KPOMARKETING.CantGetNodeByNickName], .ParentNickName)
			.GetLogger().ErrorLog( str.Format("%2 Create failed: %1", errorMessage, .NameService))
			return $KPOMARKETING.ERR(errorMessage)
		end
		res = $KPOMARKETING.NodeUtils.GetNodeByNickname(prgCtx, .GetTemplateNickName(attrValues))
		
		if(!res.ok)
			.GetLogger().ErrorLog( str.Format("%2 Create failed: %1", res.errMsg, .NameService))
			return res
		end
		bwTemplate = res.Value
		if(!IsDefined(bwTemplate))
			errorMessage = str.Format([KPOMARKETING.CantGetNodeByNickName], .GetTemplateNickName(attrValues) )
			.GetLogger().ErrorLog( str.Format("%2 Create failed: %1", errorMessage, .NameService))
			return $KPOMARKETING.ERR(errorMessage)
			
		end
		
		res = $KPOMARKETING.NodeUtils.GetNodeByNickname(prgCtx, .GetCategoryNickName(attrValues))
		if(!res.ok)
			.GetLogger().ErrorLog( str.Format("%2 Create failed: %1", res.errMsg, .NameService))
			return res
		end
		catNode = res.Value
		if(!IsDefined(catNode))
			errorMessage = str.Format([KPOMARKETING.CantGetNodeByNickName], .GetCategoryNickName(attrValues) )
			.GetLogger().ErrorLog( str.Format("%2 Create failed: %1", errorMessage, .NameService))
			return $KPOMARKETING.ERR(errorMessage)
		end
		
		res = $KPOMARKETING.NodeAttrUtils.GetCategoryFrameForWorkSpace(prgCtx, bwTemplate)
		if(!res.ok)
			.GetLogger().ErrorLog( str.Format("%2 Create failed: %1", res.errMsg, .NameService))
			return res
		end
		
		attrData = res.value
		
		if(!IsDefined(attrData))
			errorMessage = str.Format([KPOMARKETING.CantGetCategoryFrame], .GetCategoryNickName(attrValues) )
			.GetLogger().ErrorLog( str.Format("%2 Create failed: %1", errorMessage, .NameService))
			return $KPOMARKETING.ERR(errorMessage)
		end	
		
		res = $KPOMARKETING.NodeUtils.CreateBusinessWorkspace(prgCtx, bwTemplate, parentNode, attrData, attrValues, pName)
		
		if(!res.ok)
			.GetLogger().ErrorLog( str.Format("%2 Create failed: %1", res.errMsg, .NameService))
			return res
		end
		
		List notSetAttrValues = res.NotSetAttrValues
		
		if( IsDefined(notSetAttrValues) && Length(notSetAttrValues) > 0)
			rtnVal.NotSetAttrValues = notSetAttrValues 
		end
		
		if(IsDefined(res.bwNodeId))
			rtnVal.bwNodeId = res.bwNodeId
		else
			rtnVal.errMsg = res.errMsg
		end
		
		return  $KPOMARKETING.OK(rtnVal)
	end
	
	function Assoc CreateAttachment( Object prgCtx, \
									 Dynamic bwNodeId, \
									 String fileName, \
									 Bytes data \
									 )
		DapiNode child, attachmentFolder
		Integer	i
		Object	dapiCtx = prgCtx.DSession()	
		Assoc res
		String errorMessage
		
		if ( IsDefined( bwNodeId ) )
			Dynamic bwNode = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, -bwNodeId )
			if( IsDefined(bwNode) )
				
				List childNodes = DAPI.ListSubNodes(bwNode)
				if (IsDefined(childNodes) && Length(childNodes) > 0)
					for child in childNodes
						if(child.pName == .AttachmentFolderName)
							attachmentFolder = child
							break
						end
					end
				end
			end
		end
		
		if( !IsDefined(attachmentFolder) )
			errorMessage = str.Format([KPOMARKETING.CantGetNodeByNickName], .AttachmentFolderName)
			.GetLogger().ErrorLog( str.Format("%2 CreateAttachment failed: %1", errorMessage, .NameService))
			return $KPOMARKETING.ERR(errorMessage)
		end
		
		DAPINODE attachNode = Dapi.AllocNode( dapiCtx.fSession )
		
		if IsNotError( attachNode )
			attachNode.pSubType = $ApplTypeDocument
			attachNode.pName = $KPOMARKETING.FileUtils.GetFileNameWithoutExt(fileName)
			i = Dapi.CreateNode( attachNode, attachmentFolder, TRUE )
			if i != Dapi.ok
				return $KPOMARKETING.ERR(i)
			end
			
			res = .AddDocVersionFromBytes(prgCtx, attachNode, fileName, data)
			if(!res.ok)
				.GetLogger().ErrorLog( str.Format("%2 CreateAttachment failed: %1", res.errMsg, .NameService))
				return res
			end
			
			return $KPOMARKETING.OK(attachNode)
		end	
		
		return $KPOMARKETING.ERR( Str.Format([KPOMARKETING.AttachmentCreateFailed], attachNode))
	end
	
	function Assoc CreateAttachmentFromBase64( Object prgCtx, \
											   Dynamic bwNodeId, \
											   String fileName, \
											   String base64
											   )
		Bytes data = Bytes.FromBase64( base64 )
		if IsError(data)
			return $KPOMARKETING.ERR(data)
		end
		return .CreateAttachment(prgCtx, bwNodeId, fileName, data)
	end	
	
	function Assoc AddDocVersionFromBase64( Object prgCtx, \
											Dynamic node, \
											String fileName, \
											String base64 \ 
											)
		Bytes data = Bytes.FromBase64( base64 )
		if IsError(data)
			return $KPOMARKETING.ERR(data)
		end
		return .AddDocVersionFromBytes(prgCtx, node, fileName, data)
	end
	
	function Assoc AddDocVersionFromBytes( Object prgCtx, \
										   Dynamic node, \
										   String fileName, \
										   Bytes data \
										   ) 
		String mimeType = $KPOMARKETING.FileUtils.GetMimeTypeByFileName(fileName)
		Assoc res = $LLIAPI.NodeUtil.StreamBytesToNode( node, data, fileName, mimeType )
		
		if(!res.ok)
			.GetLogger().ErrorLog( str.Format("%2 AddDocVersionFromBytes failed: %1", res.errMsg, .NameService))
			return res
		end
		
		return $KPOMARKETING.OK()
	end
	
	function Assoc Update( Object prgCtx, \
						   Dynamic bwNode, \
						   Assoc attrValues \
						   )
		Assoc res, rtnVal
		string errorMessage
		rtnVal.errMsg = ""
		rtnVal.ok = true
		
		if(!IsDefined(bwNode))
			errorMessage = str.Format([KPOMARKETING.ArgIsUndefined], "bwNode" )
			.GetLogger().ErrorLog( str.Format("%2 Update failed: %1", errorMessage, .NameService))
			return $KPOMARKETING.ERR(errorMessage)
		end
		
		if (Type(bwNode) == IntegerType)
			bwNode = DAPI.GetNodeByID(prgCtx.DapiSess(), bwNode)
			if IsError(bwNode)
				errorMessage = str.Format([KPOMARKETING.CantGetNode], bwNode )
				.GetLogger().ErrorLog( str.Format("%2 Update failed: %1", errorMessage, .NameService))
				return $KPOMARKETING.ERR(errorMessage)
			end
		end
		
		res = $KPOMARKETING.NodeUtils.UpdateNode(prgCtx, bwNode, attrValues)
		if(!res.ok)
			.GetLogger().ErrorLog( str.Format("%2 Update failed: %1", res.errMsg, .NameService))
			return res
		end
		
		List notSetAttrValues = res.value.NotSetAttrValues
		if( IsDefined(notSetAttrValues) && Length(notSetAttrValues) > 0)
			rtnVal.NotSetAttrValues = notSetAttrValues
		end
		
		return $KPOMARKETING.OK(rtnVal)
	end
	
	function Assoc SendNotificationAboutError( Object prgCtx, \
											   List notUpateAttrs, \
											   List recipients, \
											   Assoc nodeData = undefined, \
											   Dynamic cdtsInfo = undefined
											   )
		
		Dynamic template, templateData, pv
		Integer i
		Assoc notUpateAttr, res = $KPOMARKETING.NotificationUtils.GetTemplateData(prgCtx, .NotificationTemplateId )
		
		if(!res.Ok)
			.GetLogger().ErrorLog( Str.Format("%2 SendNotificationAboutError failed: %1", res.errMsg, .NameService))
			return res
		end
		template = res.Value
		if(!isDefined(template))
			string errorMessage = Str.Format([KPOMARKETING.CantGetNotificationTemplate], .NotificationTemplateId)
			.GetLogger().ErrorLog( Str.Format("%2 SendNotificationAboutError failed: %1", errorMessage, .NameService))
			return $KPOMARKETING.ERR(errorMessage)
		end
		
		string notUpdateAttrText = ""
		for notUpateAttr in notUpateAttrs
			
			string possibleValuesText 
			if( !IsDefined(notUpateAttr.PossibleValues) || Length(notUpateAttr.PossibleValues) == 0)
				possibleValuesText = "no values"
			else
				for i = 1 to Length(notUpateAttr.PossibleValues)
					pv = notUpateAttr.PossibleValues[i]
					possibleValuesText += str.Format('"%1"%2', pv, (i != Length(notUpateAttr.PossibleValues) ? ', ':''))
				end
			end
			
			notUpdateAttrText+= str.Format('<li> Attribute "%1": attempt to set value = "%2", but possible values: %3</li>', \
				notUpateAttr.DisplayName, \
				notUpateAttr.Value, \
				possibleValuesText
				)
		end
		string tag = "%" + .NotUpdate_AttrTag + "%"
		string messageBody= Str.Replace(template.message, tag, notUpdateAttrText)
		
		if(IsDefined(cdtsInfo))
			messageBody= Str.Replace(messageBody, "%" + .CDTS_Info_AttrTag + "%", cdtsInfo)
		end
		
		if(IsDefined(nodeData))
			string baseUrl = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined )
			string nodeLink = "<a href=""" + baseUrl + Str.Format("/OTCS/livelink.exe/app/nodes/%1", nodeData.Id) + """>" + nodeData.Name + "</a>"
			messageBody= Str.Replace(messageBody, "%" + .NodeLink_AttrTag + "%", nodeLink)
		end
		
		templateData = Assoc{ "messageBody":messageBody, "subject":template.subject }
		res = $KPOMARKETING.NotificationUtils.SendNotification(prgCtx, templateData, recipients)
		
		if(!res.ok)
			.GetLogger().ErrorLog( Str.Format("%2 SendNotificationAboutError failed: %1", res.errMsg, .NameService))
			return res
		end
		return $KPOMARKETING.OK()
		
	end
	
	function String GetCategoryNickName(Assoc attrValues)
		return .CategoryNickName
	end
	
	function String GetTemplateNickName(Assoc attrValues)
		return .TemplateNickName
	end
	
end