package KPODOCEXTENSION::AdminLLRequestHandler

public object UpdateCache inherits KPODOCEXTENSION::AdminLLRequestHandler::AdminLLRequestHandler
	
	override boolean fEnabled = true
	override dynamic fHTMLFile = 'UpdateCache.html'
	
	dynamic data
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
			
		object prgCtx = .PrgSession()
		string action=request.action
		dynamic status
		if action == 'update'
			status = .updateDocTypeCache(prgCtx)
			if(!status.ok)
				.fError = status.errMsg
				return undefined
			end
			.data = status.updateResult
		else
			.data = {}
		end
		
		return Undefined
	end
	
	function Assoc updateDocTypeCache(Object prgCtx)
		
		assoc res
		string query
		query = "select * from KPO_EDPM_DocumentClasses"
		dynamic dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if isError(dbr)
			res.ok = false
			res.errMsg = Str.format('Error execute sql %1',query)
			return res
		end
		
		record r
		assoc cacheRet, status
		string cacheKey
		list updateResult = {}
		for r in dbr
			
			assoc a = Assoc.CreateAssoc()
			a.subclass = r.Attr_Code
			
			cacheKey = Str.format("DOC_INFO_%1_%2_%3", r.Attr_Code, true, false)
			cacheRet = $LLIAPI.MemcachedUtil.DeleteKey(prgCtx, "KPOEDPM", cacheKey)
			if !cacheRet.ok
				a.tf = cacheRet.errMsg
			else
				a.tf = "OK"
			end
			
			cacheKey = Str.format("DOC_INFO_%1_%2_%3", r.Attr_Code, false, true)
			cacheRet = $LLIAPI.MemcachedUtil.DeleteKey(prgCtx, "KPOEDPM", cacheKey)
			if !cacheRet.ok
				a.ft = cacheRet.errMsg
			else
				a.ft = "OK"
			end
			
			cacheKey = Str.format("DOC_INFO_%1_%2_%3", r.Attr_Code, true, true)
			cacheRet = $LLIAPI.MemcachedUtil.DeleteKey(prgCtx, "KPOEDPM", cacheKey)
			if !cacheRet.ok
				a.tt = cacheRet.errMsg
			else
				a.tt = "OK"
			end
			
			cacheKey = Str.format("DOC_INFO_%1_%2_%3", r.Attr_Code, false, false) 
			cacheRet = $LLIAPI.MemcachedUtil.DeleteKey(prgCtx, "KPOEDPM", cacheKey)
			if !cacheRet.ok
				a.ff = cacheRet.errMsg
			else
				a.ff = "OK"
			end
			
			status = KPODOCEXTENSION::Utils::DocUtils.getDocInfoByDocCode(prgCtx, r.Attr_Code, false, false)
			if(!status.ok)
				a.updateFF = status.errMsg
			else
				a.updateFF = 'OK'
			end
			
			updateResult = {@updateResult,a}
		end
		
		res.ok = true
		res.updateResult = updateResult
		return res
	end
	
	override function SubclassExecuteComponents()
		
		object title = .fGUIComponents.title
        object pageManager = .GetPageManager()
        assoc guiComponents = .fGUIComponents
        object livelink = guiComponents.livelink
        string webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
        
        // Set the image in the top left and its alt text
        title.SetPictogramAlt("MainMenuSettings")
        
        // Set the title in the header
        title.SetTitle1("Update cache")
                             
        // Disable search - default is Enabled
        guiComponents.Search.SetIsEnabled(false)
        
        // Set link to the admin page
        guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
		
		// Set the content
        livelink.SetContentHTMLFile(.TemplatePrefix(), .fHTMLFile)
        
        // Load the components
        pageManager.SetContentComponents({livelink})
        pageManager.SetTitleString("Update cache")
    end
	
end
