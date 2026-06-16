package PMEDOCATTACHMENTS::LLRequestHandler::Request

public object addAttachments inherits PMEDOCATTACHMENTS::LLRequestHandler::LLRequestHandler
	override	String	fHTMLFile = 'addAttachments.html'
	public		Dynamic	fSettings;
	public		Dynamic	fContainerID;
	override	List	fPrototype = { { 'objID', IntegerType, 0, FALSE, 0 } }
	public		String	fLangCode
	public		String	fNextUrl
	public		String	fDocumentName
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		Object		prgCtx		=	$sscommon.Utils.GetAdminPrgCtx()
		.fDocumentName = $PMEDOCATTACHMENTS.Utils.getNodeName( prgCtx, r.objID )
		.fNextUrl = r.nexturl
		Assoc		installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		Dynamic		item
		.fLangCode = installed.installedLanguages[1].langCode
		for item in installed.installedLanguages
			if ( item.isDefault )
				.fLangCode = item.langCode
			end
		end		
		.fContainerID = r.objID
		return undefined
	end
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PMEDOCATTACHMENTS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PME_ATTACHMENTS_HTML_LABEL.AddAttachmentsDialog] )
		//guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
