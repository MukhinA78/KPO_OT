package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetDictionaries inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	override	String	fAction = "GetDictionaries"
	
	override function List GetPrototypes()
		
		List	prototypes
		prototypes = {@prototypes,
			{'nameFilterData'	, StringType	,'NameFilterData'	, true	, undefined}}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		String	nameFilterData
		if(isFeature(self.fEnvelope, 'nameFilterData'))
			
			nameFilterData = self.fEnvelope.nameFilterData
		end
		Assoc	dictionarys
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		dictionarys = $KPODICTIONARIES.Utils.GetDictionarys(prgCtx, undefined, nameFilterData, !isAdmin)
		
		.result(self, "", (dictionarys.ok) ? assoc{"ok" : true, "data" : dictionarys.value} : assoc{"ok" : false, "errMsg" : "Can't generate value."})
	end
end