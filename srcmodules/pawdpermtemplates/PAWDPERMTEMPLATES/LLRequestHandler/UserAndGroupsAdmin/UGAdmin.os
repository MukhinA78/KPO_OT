package PAWDPERMTEMPLATES::LLRequestHandler::UserAndGroupsAdmin

public object UGAdmin inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	Dynamic	fHTMLFile = 'UGAdmin/index.html'
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		return	undefined
	end
	
	override function SubclassExecuteComponents()
		Object	pageManager
		
		Object	title = .fGUIComponents.title
		Object	guiComponents = .fGUIComponents
		Object	livelink = .fGUIComponents.livelink
		
		title.SetPictogram( .img() + '/PAWDPERMTEMPLATES/img/groups.png' )
		title.SetPictogramAlt( [PAWDPERMTEMPLATES_HTML_LABEL.UsersAndGroupsAdmins] )
		title.SetChickletClickable( false )
		
		title.SetTitle1( [PAWDPERMTEMPLATES_HTML_LABEL.UsersAndGroupsAdmins] )
		
		guiComponents.title.SetUserNameDisplay( true )
		guiComponents.Search.SetIsEnabled( true )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.Footer.SetIsEnabled( true )
		
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		
		pageManager = .GetPageManager()
		pageManager.SetContentComponents( { livelink } )
		pageManager.SetTitleString( [PAWDPERMTEMPLATES_HTML_LABEL.UsersAndGroupsAdmins] )
	end
end
