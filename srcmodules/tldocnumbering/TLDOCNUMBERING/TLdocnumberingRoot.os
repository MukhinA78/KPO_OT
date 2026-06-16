package TLDOCNUMBERING

/**
 * This is a good place to put documentation about your OSpace.
 *  
 */
public object TLdocnumberingRoot
	
	public		Object	Globals = TLDOCNUMBERING::TLdocnumberingGlobals
	
	script Startup
		
		//
		// ============ Livelink V8.0 Startup Code is below =========
		//
		
		//
		// Initialize globals object
		//
		
		Object	globals = $Tldocnumbering = .Globals.Initialize()
		//$TLDOCNUMBERING.Logger = $sscommon.LoggerSubsystem.getLogger('tldocnumbering')
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'docnumbering', 'Document Numbering', 'Kirill Pogodin', 'Terralink', '2016/01/18' ) )
		
		
		//	Check usage from ini file or use default.
		
		RegisterCatAttrs( 0, 'Category', {	10888 } )
		//RegisterCatAttrs( 3, 'form', {	10888 } )
		//RegisterCatAttrs( 2, 'WF',  { 10888 } )
		RegisterCatAttrs( 0, 'Category', {	10887 } )
		
		function void RegisterCatAttrs( \
			Integer		customID, \
			String		key, \
			List		defaultAttrTypes )
			
			Integer 	attrType
			List		attrTypes, registerList
			
			attrTypes = Str.StringToValue( $Kernel.SystemPreferences.GetPref( 'AttrPackage', key ) )
			
			if IsDefined( attrTypes )
			
				for attrType in attrTypes
		
					if attrType in defaultAttrTypes
						registerList = List.SetAdd( registerList, attrType )
					end
				end
			else
				registerList = defaultAttrTypes
			end
			
			$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( customID, registerList )
		end
	endscript
end
