package PAWDATTRIBUTES::AdminLLRequestHandler::Related

public object relatedattrsettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
				Dynamic	settings
				Dynamic classList
				Dynamic attrList
	override	Dynamic	fHTMLFile = 'relatedattrsettings\relatedattrsettings.html'
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		Boolean		ok = TRUE
		Dynamic		dbResults
		Object		dbConnect = prgCtx.fDbConnect
		CAPICONNECT LLConnect = dbConnect.fConnection
		
		.settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDCLASSCORSETTINGS' )
		
		if IsError( .settings )
			
			ok = FALSE
			.fError = 'Can not get settings'
		end	
		
		if ( ok == TRUE )
			
			.classList = $Classification.ClassificationUtils.GetClassificationNodes( prgCtx )
			
			if !( .classList.ok )
				ok = FALSE
				.fError = 'Can not get classification list'
			end
		end
		
		if ( ok == TRUE )
			String  	sqlStr = "select * from CatRegionMap order by CatID"
			dbResults = CAPI.Exec( LLConnect, sqlStr)
			
			if ( IsNotError( dbResults)  )
				.attrList = dbResults
			else
				ok = FALSE
				.fError = 'Can not get region map'
			end
		end
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( 'Attribute relation settings' )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( 'Attribute relation settings' )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
