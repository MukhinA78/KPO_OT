package KPOFIN::LLRequestHandlers::BulkUpload

public Object BulkUploadExternalForUser inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = "BulkUpload\BulkUploadExternalForUser.html"
	public 		assoc fSettings
	public 		assoc fSettingsForUser
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		.fSettings			=	$KPOFIN.Utils.getSettings( r.prgCtx )
		.fSettingsForUser	=	$KPOFIN.Utils.getUploadExternalInvoicesForUserSettings( r.prgCtx )
		if isFeature(.fSettingsForUser, "DocTypes")
			.fSettingsForUser.DocTypes = Web.FromJson(.fSettingsForUser.DocTypes)
		end
		
		if IsUndefined(.fSettingsForUser) || length(.fSettingsForUser.DocTypes) == 0
			.fError = "Document types not configured, please contact system administrator"
		end
		
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		string		titleStr = [KPOFIN.BulkUploadExternal]
		title.SetPictogram( .ModStylesPrefix() + 'img\bulkupload.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( titleStr )
		
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( titleStr )
		pageManager.SetContentComponents( { livelink } )
	end
end
