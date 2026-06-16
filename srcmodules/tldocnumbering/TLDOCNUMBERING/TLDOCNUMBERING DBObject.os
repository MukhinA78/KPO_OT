package TLDOCNUMBERING

public object #'TLDOCNUMBERING DBObject'# inherits DBWIZAPI::ModuleDBObject

	override	List	fDBVersion = { 5, 1, 0 }
	override	Boolean	fEnabled = TRUE
	override	Object	fExecPkg = TLDOCNUMBERING::#'TLDOCNUMBERING ExecPkg'#
	override	List	fInstallScripts = { 'TLDOCNUMBERING_sql' }
	override	String	fModuleName = 'TLDOCNUMBERING'
	override	String	fName = 'TLDOCNUMBERING'
	override	Object	fScripts = TLDOCNUMBERING::Scripts
	override	List	fUninstallScripts = { 'TLDOCNUMBERING_drop' }

end