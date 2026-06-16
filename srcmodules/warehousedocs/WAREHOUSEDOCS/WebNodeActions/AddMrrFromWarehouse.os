package WAREHOUSEDOCS::WebNodeActions

public object AddMrrFromWarehouse inherits WEBNODE::WebNodeAction
	
	override	Boolean	fEnabled = true
	string		fHTML = "AddMrrFromWarehouse/index.html"
	
	override function List _Prototype()
		
		return	{ \
			{ 'cacheID', IntegerType, 'cache id', TRUE, 0 } \
		}
	end
	
	override function List _Nodetypes()
		return	{298}
	end
	
	override function Assoc _SubclassExecute(\
			Object	webNode,\
			Record	request )
		
		Assoc		data, response = ._NewResponse()
		Dynamic		result
		List		searchResults
		object		prgCtx = request.prgCtx, \
					admPrgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		
		integer		userID = prgCtx.fUserID
		assoc		settings = $KPOFIN.Utils.getSettings( prgCtx )
		Object		uapiCtx = admPrgCtx.USession().fSession
		recarray	accountantUsers = UAPI.ChildrenListByID( uapiCtx, settings.accountantGroupID )
		dynamic rec
		boolean go = false
		
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		
		if( isAdmin )
			go = true
		end
		
		if( !go )
			for rec in accountantUsers
				if( rec.ID == userID )
					go = true
					break
				end
			end
		end
		
		if( !go )
			response.error.message = [WAREHOUSEDOCS_ERRMSG.AccessDenied]
			return response
		end
		
		result = $LLIApi.CacheUtil.Load( prgCtx, request.cacheID )
		
		if ( ! result.ok )
			response.error.message = [WebNode_ErrMsg.CannotRetrieveTheStatus]
			echo( Str.Format(	'%1._SubclassExecute: Failed to load LLCache entry %2', \
								OS.Name( this ), \
								request.cacheID ) )
			return response
		else
			data = result.ObjectValue
		end
		
		searchResults = data.searchResults
		dynamic se
		list searchedObjects
		for se in searchResults
			searchedObjects = {@searchedObjects, assoc{"id" : se.DataId, "name": se.OTName, "uploaded": false } }
		end
		response.searchedObjects = searchedObjects
		
		Integer parentID = 0
		String parentName = [WAREHOUSEDOCS_HTML_LABEL.SelectTarget]
		response.parent = Assoc{"ID":parentID, "Name":parentName}
		
		if IsFeature(data, "parentID")
			parentID = Str.StringToInteger(data.parentID)
			dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentID )
			response.parent.ID = parentID
			response.parent.Name = parentNode.pName
		end
		
		
		return response
	end
	
	override function Assoc _SubclassExecuteComponents(\
			Dynamic	request,\
			Dynamic	response )
		
		Object		pageManager
		//Object		prgCtx = request.prgCtx
		
		Assoc		guiComponents
		
		String		supportPrefix = .Module().SupportPrefix()
		String		htmlPrefix = .Module().HTMLPrefix()
		
		guiComponents = request.GUIComponents
		pageManager = request.pageManager
		
		// Force use of Dialog Page Manager
		._DestroyPageManager( pageManager )
		
		pageManager = $WebNode.DialogPageManager._New()
		
		// Set title strings and images
		guiComponents.title.SetTitle1( [WAREHOUSEDOCS_HTML_LABEL.AddMrrFromWarehouse] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetBGImage( supportPrefix + 'img/compare_and_merge.png' )
		guiComponents.title.SetPictogram( supportPrefix + '/img/compare_and_merge.png' )
		guiComponents.title.SetPictogramAlt( [WAREHOUSEDOCS_HTML_LABEL.AddMrrFromWarehouse] )
		
		// Turn off unwanted components
		guiComponents.search.SetIsEnabled( false )
		guiComponents.channel.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( false )
		guiComponents.header.SetIsEnabled( false )
		guiComponents.branding.SetIsEnabled( false )
		guiComponents.title.SetIsEnabled( false )
		guiComponents.customFooter.SetIsEnabled( false )
		guiComponents.customtop.SetIsEnabled( false )
		guiComponents.customBottom.SetIsEnabled( false )
		
		// This is the page that the livelink component will call in between the header and footer. Path and filename are the args.
		guiComponents.livelink.SetContentHTMLFile( htmlPrefix, .fHTML )
		
		// Tells the page manager that for this request, include this component along with all of your children components.
		pageManager.SetContentComponents( { guiComponents.livelink } )
		
		// Set any JScript to be included in the OnLoad attribute of the body tag.
		pageManager.SetOnLoadScript( "" )
		
		// Set browser window title
		pageManager.SetTitleString( [WAREHOUSEDOCS_HTML_LABEL.AddMrrFromWarehouse] )
		
		response.data.pageManager = pageManager
		response.data.guiComponents = guiComponents
		
		return guiComponents
	end
	
	function void _DestroyPageManager( Object pageManager )
		
		if ( IsDefined( pageManager ) )
			
			if ( OS.IsObject( pageManager ) && OS.IsTemp( pageManager ) )
				
				OS.Delete( pageManager )
			end
		end
	end
end
