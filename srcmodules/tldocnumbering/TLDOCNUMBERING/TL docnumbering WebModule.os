package TLDOCNUMBERING

public object #'TL docnumbering WebModule'# inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'tldocnumbering'
	override	String	fName = 'Document Numbering'
	override	List	fOSpaces = { 'tldocnumbering' }
	override	String	fSetUpQueryString = 'func=tldocnumbering.configure&module=tldocnumbering&nextUrl=%1'
	public		Boolean	fSettingsInheritFromLL = TRUE
	public		String	fSettingsPrefix = 'TL'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end
