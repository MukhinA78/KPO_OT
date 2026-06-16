package PAWDPATCHES::AdminLLRequestHandler::AdminPages

public Object SystemFaultReview inherits PAWDPATCHES::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'AdminPages/SystemFaultReview.html'
				Dynamic fData
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	=	.PrgSession();
		
		
		if !IsFeature(request, "RowIDNum") || length(request.RowIDNum) == 0
			.fError = "Param 'RowIDNum' not set in request"
			return undefined
		end
		
		string query = Str.Format("SELECT * FROM KErrorFault k where k.RowIDNum = %1", request.RowIDNum)
		
		Dynamic dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !dbRes.ok )
			.fError = dbRes.errMsg
			return undefined
		end
		
		if length( dbRes.data ) == 0 
			.fError = Str.Format("No data with RowIDNum = %1", request.RowIDNum)
			return undefined
		end
		
		
		.fData = dbRes.data[1]
		
		return undefined
	end
	
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		//Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		//guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "System Fault Review" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDPATCHES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "System Fault Review" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
