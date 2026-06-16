package KPOPOSTPREAWARD

public Object KPOPostPreAwardWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpopostpreaward'
	override	String	fName = 'KPOPostPreAward'
	override	List	fOSpaces = { 'kpopostpreaward' }
	override	String	fSetUpQueryString = 'func=kpopostpreaward.configure&module=kpopostpreaward&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end
