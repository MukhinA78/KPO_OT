package PAWDATTRIBUTES

public object PAWDAttributesWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'pawdattributes'
	override	String	fName = 'PAWDAttributes'
	override	List	fOSpaces = { 'pawdattributes' }
	override	String	fSetUpQueryString = 'func=pawdattributes.configure&module=pawdattributes&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}
end
