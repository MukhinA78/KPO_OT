package PMEDOCATTACHMENTS

public object pmedocattachmentsWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'pmedocattachments'
	override	String	fName = 'pmedocattachments'
	override	List	fOSpaces = { 'pmedocattachments' }
	override	String	fSetUpQueryString = 'func=pmedocattachments.configure&module=pmedocattachments&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end