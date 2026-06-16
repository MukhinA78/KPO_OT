package PMEDOCATTACHMENTS::AdminRequestHandler::Request

public object updateSubAttachmentsRights inherits PMEDOCATTACHMENTS::AdminRequestHandler::AdminRequestHandler
	
	override	String	fHTMLFile = 'updateSubAttachmentsRights.html'
	public		String	errMsg
	public		Assoc	initData
	private		Integer	countContentIter	=	25
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 	=	.PrgSession()
		.initData = $PMEDOCATTACHMENTS.Utils.getDataForUpdateSubAttachmentsRights( prgCtx, .countContentIter )
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PME_ATTACHMENTS_HTML_LABEL.updateSubAttachmentsRights] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PMEDOCATTACHMENTS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PME_ATTACHMENTS_HTML_LABEL.updateSubAttachmentsRights] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
