package KPOHR::LLRequestHandlers

public object AssociatePersons inherits KPOHR::#'KPOHR LLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fHTMLFile = "AssociatePersons.html"
				Dynamic fRequest
	override 	List fPrototype =\
				{\
					{ "person_source", IntegerType, "person_source", TRUE, Undefined },\
					{ "person_target", IntegerType, "person_target", TRUE, Undefined }\
				}
	/*
		* This is the method subclasses implement to provide their functionality.
		*
		* @param {Dynamic} ctxIn
		* @param {Dynamic} ctxOut
		* @param {Record} request
		*
		* @return {Dynamic} Undefined
		*/
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			.fRequest = request
			return Undefined
	end
	
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
	
	
		title.SetPictogram( .ModStylesPrefix() + 'compare_and_merge.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( [KPOHR.AssociatePersons])
		//title.SetTitle2( Str.Format([KPOCORRESPONDENCE.TypeForName], .fArgs.Type, .fOriginalName))
		
		//.fGUIComponents.Search.SetIsEnabled( false )
		//.fGUIComponents.Menu.SetIsEnabled( false )
				
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString([KPOHR.AssociatePersons])
		pageManager.SetContentComponents( { livelink } )
	end
end
