package PMEDOCATTACHMENTS::AdminRequestHandler::Request

public object updateRightsLog inherits PMEDOCATTACHMENTS::AdminRequestHandler::AdminRequestHandler
	override	String	fHTMLFile = 'updateRightsLog.html'
	public		Dynamic		fLogDatArray
	public		Integer		fCurrentPage
	public		Integer		fCountRecords
	public		Integer		fpageCount
	public		Integer		fcountRecordOnPage = 50
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		if( IsFeature( r, 'currentPage' ) && IsDefined( r.currentPage ) )
			.fcurrentPage = r.currentPage
		else
			.fcurrentPage = 1
		end
		Integer		startRow = 1, endRow = .fcountRecordOnPage
		endRow = .fcurrentPage * .fcountRecordOnPage
		startRow = endRow - .fcountRecordOnPage
		Dynamic		res = $PMEDOCATTACHMENTS.Utils.getMEUpdateAttachLogData( prgCtx, startRow, endRow, "", "", "", "" )
		
		if( res.recordsData.ok )
			.fLogDatArray = res.recordsData.data
		end
		if( res.totalCountData.ok )
			.fCountRecords = res.totalCountData.data[1].totalCount
		end
		Integer Round = Math.Round( ( .fCountRecords - 1 ) / .fcountRecordOnPage )
		if ( Round * .fcountRecordOnPage < ( .fCountRecords - 1 ) )
			Round = Round + 1
		end
		.fpageCount = Round
		
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PME_ATTACHMENTS_HTML_LABEL.UpdateRightsLog] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PMEDOCATTACHMENTS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PME_ATTACHMENTS_HTML_LABEL.UpdateRightsLog] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
