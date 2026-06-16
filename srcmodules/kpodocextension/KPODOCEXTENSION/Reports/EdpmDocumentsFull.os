package KPODOCEXTENSION::Reports

public object EdpmDocumentsFull inherits KPODOCEXTENSION::Reports::ReportRequestHandler
	
	override boolean fEnabled = true
	override dynamic fHTMLFile = 'EdpmDocumentsFull.html'
	
	override function void SubclassExecuteComponents()

		assoc guiComponents = .fGUIComponents
		object pageManager = .GetPageManager()
		string img = .Img()
		
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Title.SetPictogram(img + 'kpodocextension/reports/reports32.png')
		guiComponents.Title.SetPictogramAlt('EDPM Documents Report')
		guiComponents.Title.SetTitle1('EDPM Documents Report')
		guiComponents.Title.SetBGIMage(img + "defaultheader.gif")
		guiComponents.Title.SetUserNameDisplay(true)
		guiComponents.Title.fChicklet = 1
		
		object livelink  = guiComponents.livelink
		pageManager.SetTitleString('EDPM Documents Report')
		livelink.SetContentHTMLFile(.TemplatePrefix(), .fHTMLFile)
		pageManager.SetContentComponents({livelink})
	end
	
end
