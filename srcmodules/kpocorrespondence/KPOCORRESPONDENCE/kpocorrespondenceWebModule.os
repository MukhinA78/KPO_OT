package KPOCORRESPONDENCE

public object KpocorrespondenceWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpocorrespondence'
	override	String	fName = 'KPO Correspondence'
	override	List	fOSpaces = { 'kpocorrespondence' }
	override	String	fSetUpQueryString = 'func=kpocorrespondence.configure&module=kpocorrespondence&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end
