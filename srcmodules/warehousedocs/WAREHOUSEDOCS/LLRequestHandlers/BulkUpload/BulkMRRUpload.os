package WAREHOUSEDOCS::LLRequestHandlers::BulkUpload

public object BulkMRRUpload inherits WAREHOUSEDOCS::LLRequestHandlers::LLRequestHandler
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = "BulkUpload\BulkMRRUpload.html"
	public		Dynamic	fAccountants
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		string		titleStr = [WAREHOUSEDOCS_HTML_LABEL.BulkMRRUpload]
		title.SetPictogram( .ModStylesPrefix() + 'img\bulkupload.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( titleStr )
		
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( titleStr )
		pageManager.SetContentComponents( { livelink } )
	end
end