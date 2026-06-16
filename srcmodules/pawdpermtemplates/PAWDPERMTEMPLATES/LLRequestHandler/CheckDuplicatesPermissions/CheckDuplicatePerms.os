package PAWDPERMTEMPLATES::LLRequestHandler::CheckDuplicatesPermissions

public object CheckDuplicatePerms inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	Dynamic	fHTMLFile = 'CheckDuplicatePermissions/index.html'
	public		Integer		fCurrentPage
	public		Integer		fCountRecords;
	public		Integer		fpageCount
	public		Integer		fcountRecordOnPage = 50
	public		Dynamic		fDataArray;
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		object		prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		.fCurrentPage = 1
		Assoc res = $PAWDPERMTEMPLATES.Utils.getDuplicatePermissionsPageData(prgCtx, 1, .fcountRecordOnPage )
		
		if( res.ok )
			.fDataArray = res.recordsData;		
			.fCountRecords = res.totalCountData;
		end
		integer Round = Math.Round( ( .fCountRecords - 1 ) / .fcountRecordOnPage );
		if ( Round * .fcountRecordOnPage < ( .fCountRecords - 1 ) )
			Round = Round + 1;
		end
		.fpageCount = Round;
		
		return	undefined
	end
	
	override function SubclassExecuteComponents()
		Object	pageManager
		
		Object	title = .fGUIComponents.title
		Object	guiComponents = .fGUIComponents
		Object	livelink = .fGUIComponents.livelink
		
		title.SetPictogram( .img() + '/PAWDPERMTEMPLATES/img/groups.png' )
		title.SetPictogramAlt( [PAWDPERMTEMPLATES_HTML_LABEL.CheckDuplicatePerms] )
		title.SetChickletClickable( false )
		
		title.SetTitle1( [PAWDPERMTEMPLATES_HTML_LABEL.CheckDuplicatePerms] )		
		
		guiComponents.title.SetUserNameDisplay( true )
		guiComponents.Search.SetIsEnabled( true )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.Footer.SetIsEnabled( true )
		
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
	
		pageManager = .GetPageManager()
		pageManager.SetContentComponents( { livelink } )
		pageManager.SetTitleString( [PAWDPERMTEMPLATES_HTML_LABEL.CheckDuplicatePerms] )
	end
end
