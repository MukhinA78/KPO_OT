package KPOHR::LLRequestHandlers

public object AddPositionFolder inherits KPOHR::#'KPOHR LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = "AddPositionFolder.html"
	
	public 		Dynamic fRequest
	public		Dynamic fResponse
	
	Integer	fNodeLocation = 0
		
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )

		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined}
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()		
		Dynamic res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'CreatePositionFoldersAgent' )
				
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings kpohr:CreateJobDescriptionFolder"
			return retVal
		end		
			
		if IsUndefined(res.RootFolder) || res.RootFolder == 0
			return Undefined
		end				
		
		string	sqlStr = str.format("select top 1 DataID from DTree where ParentID=%1 and Deleted = 0 and SubType = 0", res.RootFolder )	
		Assoc	resfind = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !resfind.ok || length( resfind.data ) != 1 )
			return Undefined
		end
		
		.fNodeLocation = resfind.data[1].DataID		
							
		DAPINODE node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, resfind.data[1].DataID)
		if IsUndefined(node) || IsError(node)
			return Undefined
		end
			
		Object webNode = $WebNode.WebNodes.GetItem( $TypeFolder )
			
		Assoc tmpRequest = Assoc.FromRecord(r)
		tmpRequest.node = node
		r = Assoc.ToRecord(tmpRequest)
			
		Assoc response = Assoc{"data":Assoc{}}
		Assoc location = webNode._Location(	prgCtx, r, response)
		if !location.ok
			return Undefined
		end

		Assoc lastItem = response.data.locationDisplay.locationInfo[-1]
		lastItem.actionItem = Undefined
		lastItem.imgLarge = '<img class="objectIconLarge" src="' + .Img() + 'icon_add-create.gif" alt="Add Job description" title="Add Job description">'
		lastItem.name = [KPOHR.AddJobDescription]
		lastItem.fullname = [KPOHR.AddJobDescription]
		
		.fRequest = r
		.fResponse = response
				
		return Undefined
	end	
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
	
	
		title.SetPictogram( .Img() + 'icon_add-create.gif' )
		//title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( [KPOHR.AddJobDescription] )
		//title.SetTitle2( Str.Format([KPOCORRESPONDENCE.TypeForName], .fArgs.Type, .fOriginalName))
		
		//.fGUIComponents.Search.SetIsEnabled( false )
		//.fGUIComponents.Menu.SetIsEnabled( false )
				
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString([KPOHR.AddJobDescription])
		pageManager.SetContentComponents( { livelink } )
		
		//.fGuiComponents.LocationDisplay.SetIsEnabled( true )

	end	
end
