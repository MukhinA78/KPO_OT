package KPODOCEXTENSION::LLRequestHandler::BulkUploadUI

public object BulkUploadUI inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = 'BulkUploadUI/index.html'
	override function Dynamic Execute( Dynamic	ctxIn, Dynamic		ctxOut,	Record	r )
			
		return undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object		pageManager 
		Object 		guiComponents
		Object		title
		
		Object		sbrokerModule = .Module()
		String		sbrokerHTMLPrefix = sbrokerModule.HTMLPrefix()
		
		guiComponents = .fGUIComponents
		pageManager = .GetPageManager()
		
		title = guiComponents.title
		title.SetTitle1( "Packages bulk upload" )
		title.SetBGImage( .ModImg( "webdoc","customview-pictogram.gif" ) )
		title.SetPictogram( .ModImg( "webdoc","customview-pictogram.gif" ) )
		title.SetPictogramAlt( ' ' )
		
		guiComponents.livelink.SetContentHTMLFile( sbrokerHTMLPrefix, .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Packages bulk upload" )
		pageManager.SetOnLoadScript( "" )
		guicomponents.footer.setisenabled(false)
	end
end
