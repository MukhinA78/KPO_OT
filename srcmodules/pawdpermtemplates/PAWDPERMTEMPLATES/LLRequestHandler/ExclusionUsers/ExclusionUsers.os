package PAWDPERMTEMPLATES::LLRequestHandler::ExclusionUsers

public object ExclusionUsers inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	Dynamic		fHTMLFile = 'ExclusionUsers/index.html'
	public		Dynamic		fData

	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )

		Object		prgCtx		 = .PrgSession()
		
		Dynamic res = $PAWDPERMTEMPLATES.Utils.SearchTempUsersInGroups(prgCtx)
		if res.ok
			.fData = res.data
		end
		
		if IsDefined(.fData)
			RecArray.AddField(.fData, "UDisplayName")
			RecArray.AddField(.fData, "showDatePicker")
			
			Dynamic rec
			for rec in .fData
				rec.UDisplayName = $LLIAPI.UsersPkg.UserDisplayNameGet( prgCtx, rec.ChildID )
				rec.showDatePicker = false
			end
		
		end

		return Undefined

	end


	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
	
	
		title.SetPictogram( .ModStylesPrefix() + 'img/exclusion_users.png' )
		title.SetPictogramAlt( [PAWDPERMTEMPLATES.ExclusionUsers] )
		title.SetTitle1( [PAWDPERMTEMPLATES.ExclusionUsers])
		title.fHelpParams = '&AdminHelp' //for admin help page
		//title.SetTitle2( Str.Format([KPOCORRESPONDENCE.TypeForName], .fArgs.Type, .fOriginalName))
		
		//.fGUIComponents.Search.SetIsEnabled( false )
		//.fGUIComponents.Menu.SetIsEnabled( false )
				
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString([PAWDPERMTEMPLATES.ExclusionUsers])
		pageManager.SetContentComponents( { livelink } )
	end


end

