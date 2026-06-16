package KPOCORRESPONDENCE::LLRequestHandlers

public object addAttachment2 inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE LLRequestHandler'#
	
	override List fPrototype =\
		{\
			{ "type", StringType, "Type", FALSE}, \
			{ "origID", IntegerType, "Original ID", FALSE } \
		}
	
	//override	Dynamic	fHTMLFile = "addAttachment2.html"
	//public		Dynamic	fResponse
	/*
	* This is the method subclasses implement to provide their functionality.
	*
	* @param {Dynamic} ctxIn
	* @param {Dynamic} ctxOut
	* @param {Record} request
	*
	* @return {Dynamic} Undefined
	*/
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		Assoc res = Assoc.CreateAssoc()
		Assoc retVal = Assoc.CreateAssoc()
		//default values
		retVal.ok = false
		retVal.img = '<img class="objectIcon" src="/img/webdoc/delelec.gif">'
		retVal.name = "[ " + [KPOCORRESPONDENCE_ERRORS.DocumentIsNotCreated] + " ]"
		retVal.status = ""
		
		if !(IsFeature(request, "fileSelect") && IsDefined(request.fileSelect) && Length(request.fileSelect) > 0)
			retVal.status = [KPOCORRESPONDENCE_ERRORS.FileNotUploadToServer]
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) );
		end
		
		Assoc fileInfo = Assoc{	'fileSelect' : request.fileSelect,\
								'fileSelect_content_type' : request.fileSelect_content_type, \
								'fileSelect_filelength' : request.fileSelect_filelength, \
								'fileSelect_filename' : request.fileSelect_filename }
		
		DAPINODE origNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
												DAPI.BY_DATAID,\
												.fArgs.origID )
												
		if IsError(origNode) || IsUndefined(origNode)
			retVal.status = [KPOCORRESPONDENCE_ERRORS.OriginalNotFound] + Str.String(origNode)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) );
		end
		
		res = $KPOCORRESPONDENCE.Utils.CreateAttachment(prgCtx, origNode, .fArgs.type, fileInfo)
		
		if res.ok
			// get the WebNode so we can retrieve the image
			DAPINODE attachNode  = res.value
			Object		wNode = $WebNode.WebNodes.GetItem( attachNode.pSubType )
			Record		nodeRec = $WebNode.WebNodeUtils.NodeToWebNode( attachNode )
			String		subtypeImage = wNode.IMG( nodeRec )
			retVal.img = subtypeImage
			retVal.name = \
			"<a href='/OTCS/cs.exe?func=ll&objaction=overview&objid=" + Str.String(attachNode.pID) + "'>" + attachNode.pNAME + "</a>"
			retVal.status = "OK"
			retVal.ok = true
		else
			retVal.status = res.errMsg
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) );
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .Img( 'icon_add-create.gif' ) )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( [WebDoc_HTMLLabel.Add_])
		title.SetTitle2( .fArgs.type + ' for "' + .fArgs.originalName + '"')
		
		.fGUIComponents.Search.SetIsEnabled( false )
		.fGUIComponents.Menu.SetIsEnabled( false )
		
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( [WebDoc_HTMLLabel.Add_] + .fArgs.type)
		pageManager.SetContentComponents( { livelink } )
	end
end
