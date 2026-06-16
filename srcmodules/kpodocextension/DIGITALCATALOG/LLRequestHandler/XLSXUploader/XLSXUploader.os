package DIGITALCATALOG::LLRequestHandler::XLSXUploader

public Object XLSXUploader inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = true
	assoc		fData
	override	String		fHTMLFile = 'DigitalCatalog\XLSXUploader\index.html'
	override	List fPrototype =\
			{\
				{ "WorkID", IntegerType, "WorkID", true }, \
				{ "SubWorkID", IntegerType, "SubWorkID", true }, \
				{ "TaskID", IntegerType, "TaskID", true } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		.fData = assoc{ \
			"isAdmin": false, \
			"WorkID": ( r.WorkID ) ? r.SubWorkID : undefined, \
			"SubWorkID": ( r.SubWorkID ) ? r.SubWorkID : undefined, \
			"TaskID": ( r.TaskID ) ? r.TaskID : undefined \
		}
//		Object		prgCtx = .PrgSession()
		
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "kpodocextension/digitalcatalog/img/upload-3.png"
		//String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		String title = "DDM uploader"
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "DDM uploader" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPODOCEXTENSION' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( title )
		//guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
