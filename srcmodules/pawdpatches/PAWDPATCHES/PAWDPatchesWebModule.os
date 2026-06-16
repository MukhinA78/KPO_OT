package PAWDPATCHES

public object PAWDPatchesWebModule inherits WEBDSP::WebModule
	
	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'pawdpatches'
	override	String	fName = 'PAWDPatches'
	override	List	fOSpaces = { 'pawdpatches' }
	override	String	fSetUpQueryString = 'func=pawdpatches.configure&module=pawdpatches&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}
	
end
