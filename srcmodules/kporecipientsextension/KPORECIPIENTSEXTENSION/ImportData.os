package KPORECIPIENTSEXTENSION

public object ImportData inherits KPORECIPIENTSEXTENSION::WebAdminRequestHandler

	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'kporecip'
	override	Dynamic	fHTMLFile = "inputdata.html"
		
	override function SubclassExecuteComponents()
		
				Assoc guiComponents = .fGUIComponents
				Object pageManager = .GetPageManager()
					
				String img = .Img()
				
				String webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
				String BestBetsPrefix = $Kernel.ModuleSubsystem.GetItem( "kporecipientsextension" ).HTMLPrefix()
												
				// Set banner components
				
				// Disable search bar
				guiComponents.Search.SetIsEnabled( false )
				
				guiComponents.Title.SetPictogram( img + 'icon_admin.gif' )
				guiComponents.Title.SetPictogramAlt( [WebAdmin_HTMLLabel.AdminAltText] )
				guiComponents.Title.SetTitle1([KPOREPIENTS.InputData])
				guiComponents.Title.SetBGIMage( img + "defaultheader.gif" )
				
				guiComponents.Title.SetUserNameDisplay( TRUE )
				
				// Insert help key and parameters here
				// Insert chicklet settings here
				guiComponents.Title.fChicklet = 1
				guiComponents.channel.SetIsEnabled( FALSE )
				guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
				
				//Set pageManager elements
				pageManager.SetTitleString([KPOREPIENTS.InputData])
				pageManager.SetContentHTMLFile( BestBetsPrefix, .fHTMLFile )								
				
				pageManager.SetOnLoadScript( "onLoadFunction();" )
					
	end

end
