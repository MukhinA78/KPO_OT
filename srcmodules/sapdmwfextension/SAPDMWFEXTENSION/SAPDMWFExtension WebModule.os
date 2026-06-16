package SAPDMWFEXTENSION

public object #'SAPDMWFExtension WebModule'# inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'sapdmwfextension'
	override	String	fName = 'SAPDM WF Extension'
	override	List	fOSpaces = { 'sapdmwfextension' }
	override	String	fSetUpQueryString = 'func=sapdmwfextension.configure&module=sapdmwfextension&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }

end
