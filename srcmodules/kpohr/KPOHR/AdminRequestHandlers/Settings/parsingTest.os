package KPOHR::AdminRequestHandlers::Settings

public object parsingTest inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		String 		path = $Kernel.ModuleSubsystem.GetItem('KPOHR').PathPrefix() + 'ParsingTest' + File.Separator() + 'attributes.xml'
		SAXParser	parser = SAXParser.New()
		
		Object sax = $Xml.Import.New()
		parser.SetCharactersHandler( sax, sax.Characters )
		parser.SetEndDocumentHandler( sax, sax.EndDocument )
		parser.SetEndElementHandler( sax, sax.EndElement )
		parser.SetIgnorableWhitespaceHandler( sax, sax.IgnorableWhitespace )
		parser.SetProcessingInstructionHandler( sax, sax.ProcessingInstruction )
		parser.SetResetDocumentHandler( sax, sax.ResetDocument )
		parser.SetStartDocumentHandler( sax, sax.StartDocument )
		parser.SetStartElementHandler( sax, sax.StartElement )

		// setup customizations
		parser.SetDoValidation( false )
		parser.SetDoNamespaces( false )
		parser.SetExitOnFirstFatalError( false )
		
		parser.parse( path )
		
		Dynamic root = sax.fNodeStack.Top()
	
		Assoc  tempData
		
		tempData = $KPOHR.XMLUtils.XMLToAssoc( root, tempData, 1 )
		
		//assoc xmlData = tempData
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{"ok":true } ) )
	end
end
