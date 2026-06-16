package KPOFIN::LLRequestHandlers::BulkUpload

public Object BulkUploadOneFile inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	boolean	fEnabled = true
	override	dynamic	fHTMLFile = "BulkUpload\BulkUploadOneFile.html"
	public		string	fNextUrl
	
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
		string		titleStr = [KPOFIN.BulkUploadOneFile]
		title.SetPictogram( .ModStylesPrefix() + 'img\bulkupload.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( titleStr )
		
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( titleStr )
		pageManager.SetContentComponents( { livelink } )
	end
end
