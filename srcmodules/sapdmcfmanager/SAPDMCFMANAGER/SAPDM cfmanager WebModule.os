package SAPDMCFMANAGER

public object #'SAPDM cfmanager WebModule'# inherits WEBDSP::WebModule

	override	List	fDependencies = { { 'kernel', 16, 2 }, { 'webadmin', 16, 2 }, { 'webnode', 16, 2 }, { 'webnotify',16, 2 } }
	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'sapdmcfmanager'
	override	String	fName = 'SAPDM Classification Manager'
	override	List	fOSpaces = { 'sapdmcfmanager' }
	override	String	fSetUpQueryString = 'func=sapdmcfmanager.configure&module=sapdmcfmanager&nextUrl=%1'
	public		Boolean	fSettingsInheritFromLL = TRUE
	public		String	fSettingsPrefix = 'SAPDM'
	override	List	fVersion = { '21', '4', 'r', '0' }


	override script #'0 SetDependencies'#
	
			
				//	This function is used by programmers in the builder to set .fDependencies
				//	(see .Documentation() for a description of .fDependencies).
				
				function void SetDependencies()
					
					.fDependencies = \
						{ \
							{ 'kernel', 16, 2 }, \
							{'webadmin',16,2}, \
							{'webnode',16,2}, \
							{'webnotify',16,2} \
						}
				
				end
			
		
	
	endscript

	override script #'0 SetVersion'#
	
			
				// This script is used by programmers from the builder
				// to set the .fVersion feature.
				//
				Function void SetVersion()
				
					
					.fversion = {'16','2','r','0'}
				end
			
		
	
	endscript

	script fHistory
	
			
				#ifdef DOC
				
				History of changes:
				
				
				#endif
			
		
	
	endscript

end
