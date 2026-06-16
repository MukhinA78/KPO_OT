package KPOINTEGRATIONS::AdminLLRequestHandler::AKS_DOCS

public object docservices inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	String	fHTMLFile = 'aks_docs/docservices.html'
 	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		
		Assoc	retVal
		Assoc	sections
		Boolean	ok = TRUE
		Dynamic	apiError
		String	errMsg
		
		Assoc	section_1 = ._NewSection()
		Assoc	section_1_1 = ._NewSection()
	
		String	scriptName = r.SCRIPT_NAME
		
		section_1.anchorName = "services"
		section_1.heading = [KPOINTEGRATIONS_HTML_LABEL.DocServicesSettings]
		
		sections.( "100" ) = section_1
		
		section_1_1.anchorHREF = scriptName + "?func=kpointegration.kpoaksgetownersandmanagerssetting"
		section_1_1.heading = [KPOINTEGRATIONS_HTML_LABEL.GetOwnerAndManagersSettings]
		section_1_1.text = [KPOINTEGRATIONS_HTML_LABEL.GetOwnerAndManagersSettings]
		section_1.sections.( section_1_1.heading ) = section_1_1
		
		if ( IsUndefined( retVal.ok ) )			
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end
	
	function Assoc _NewSection()		
		Assoc	section
		section.anchorHREF = Undefined			//	String anchor HREF.
		section.imageURL = Undefined			//	String image URL.
		section.imageALT = Undefined			//	String image ALT.
		section.heading = Undefined				//	Required, `%L'ed (i.e. treated as HTML) String section heading.
		section.text = Undefined				//	`%L'ed String section text.
		section.sections = Assoc.CreateAssoc()	//	Required Assoc of sub-sections (may be empty).
		section.target = Undefined				//	target Frame name
		
		return section
	end
	
	override function SubclassExecuteComponents()		
		Object		pageManager = .GetPageManager();
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png";
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix();
		guiComponents.title.SetPictogram( icon );
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] );
		guiComponents.title.SetTitle1( [KPOINTEGRATIONS_HTML_LABEL.DocServicesSettings] );
		guiComponents.title.SetUserNameDisplay( false );
		guiComponents.title.SetChickletClickable( false );		
		guiComponents.Search.SetIsEnabled( false );
		guiComponents.Menu.SetIsEnabled( true );				
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile );
		pageManager.SetContentComponents( { guiComponents.livelink } );
		pageManager.SetTitleString( [KPOINTEGRATIONS_HTML_LABEL.DocServicesSettings] );
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html";
	end
	
end
