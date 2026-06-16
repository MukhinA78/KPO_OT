package CATEGORYEDITOR::LLRequestHandler

public Object CategoryEdit inherits CATEGORYEDITOR::LLRequestHandler::LLRequestHandler
	
	override	String		fHTMLFile = 'CategoryEditor\index.html'
	override	List fPrototype =\
			{\
				{ "objID", IntegerType, "objID", false }
			}
	public		assoc	fCategories
	public		integer	fNodeID
	public		boolean	fEnoughPermissions
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r)
		
		Object	prgCtx	= .PrgSession()
		assoc rule, group, cs = $CATEGORYEDITOR.Utils.getCommonSettings( prgCtx )
		boolean ep = false
		for rule in cs.rules
			
			for group in rule.groups
				
				if ($SSCommon.Utils.IsUserInGroup(prgCtx, prgCtx.fUserID, group.GroupID).found)
					
					ep = true
					break
				end
				if (ep)
					
					break
				end
			end
		end
		.fEnoughPermissions = ep
		.fNodeID = r.objID
		assoc	categoriesData = $CATEGORYEDITOR.Utils.getCategories(prgCtx, r.objID)
		.fCategories =  assoc{}
		if (categoriesData.ok && categoriesData.data.found)
			.fCategories = categoriesData.data.categories
		end
		//https://tstdoc20.kio.kz/otcs/cs.exe?func=ll&objID=10814299&objAction=attrvaluesedit&version=0&nexturl=https%3A%2F%2Ftstdoc20%2Ekio%2Ekz%2Fotcs%2Fcs%2Eexe%3Ffunc%3Dll%26objId%3D10814298%26objAction%3Doutline%26nexturl%3D%252Fotcs%252Fcs%252Eexe%253Ffunc%253Dll%2526objID%253D10813603%2526objAction%253DReleases%2526nexturl%253D%25252Fotcs%25252Fcs%25252Eexe%25253Ffunc%25253Dll%252526objid%25253D10814303%252526objAction%25253Dbrowse%252526sort%25253D%2525252Dmodifydate
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		//guiComponents.title.SetPictogram( icon )
		//guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		//guiComponents.title.SetTitle1( "Category Edit" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPODOCEXTENSION' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		//pageManager.SetTitleString( "Category Edit" )//[KPOHR.PersonnelRegisterTitle]
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
