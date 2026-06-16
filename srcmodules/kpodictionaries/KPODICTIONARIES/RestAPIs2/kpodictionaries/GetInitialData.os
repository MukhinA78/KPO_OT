package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object getInitialData inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	override	String	fAction = "getInitialData"
	
	override function List GetPrototypes()
		List	prototypes
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		List	locales
		Assoc	installed
		
		installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		Dynamic item
		for item in installed.installedLanguages
			
			if (item.isEnabled)
				
				locales = List.SetAdd(locales, item.langCode)
			end
		end
		
		.result(self, "", assoc{
			"ok" : true, 
			"data" : assoc{
				"isAdmin":$LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID),
				"locales" : locales,
				"locale":$KPODICTIONARIES.Utils.GetUserLocale(prgCtx)}})
	end
end