package KPOPOSTPREAWARD::Utils

public Object WFUtils inherits KPOPOSTPREAWARD::KPOPostPreAwardRoot
	
	function Assoc GetWorkAttrValues(\
		Object prgCtx, \
		Integer workID, \
		WAPIWORK work = UNDEFINED)
		
		Object wSession = prgCtx.WSession()
		
		Boolean freeWork = FALSE
		
		if IsUndefined(work)
			freeWork = TRUE
			
			work = wSession.AllocWork()
			WAPI.AccessWork( work, workID, workID )
		end
		
		RecArray workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		if !(IsNotError(workData) && isDefined(workData) && (Length(workData) > 0 ) )
			return .err( Str.Format( "Can't load work data by WorkID=%1.", workID ) )
		end
		
		if (freeWork)
			WAPI.FreeWork(work)
		end
		
		Boolean findPkg = FALSE
		
		Dynamic pkg
		for pkg in workData
			if ( { pkg.TYPE, pkg.SUBTYPE } == { 1, 3 } )
				findPkg = TRUE
				break
			end
		end
		
		if (!findPkg)
			return .err( Str.Format( "Can't find Attributes package in work data: WorkID=%1.", workID ) )
		end
		
		Assoc attrPkg = pkg.USERDATA.Content.RootSet
		Assoc attrData = attrPkg.ValueTemplate.Values[1]
		
		Assoc attrDefs = UNDEFINED
		
		Assoc res = .GetWorkAttrDefs(prgCtx, workID, attrPkg)
		if (!res.ok)
			return res
		end
		attrDefs = res.data.defsName
		
		List attrNames = Assoc.Keys(attrDefs)
		
		Assoc attrVals
		String attrName
		for attrName in attrNames
			if IsFeature(attrDefs, attrName)
				Integer attrID = attrDefs.(attrName)
				if IsFeature(attrData, attrID)
					attrVals.(attrName) = attrData.(attrID).Values
				end
			end
		end
		
		return .ok( attrVals )
	end
	
	function Assoc GetWorkAttrDefs(\
		Object prgCtx, \
		Integer workID, \
		Assoc attrPkg)
		
		Assoc defsName, defsID, defsAttr, attr
		for attr in attrPkg.Children
			if (IsFeature(attr, "DisplayName") && IsDefined(attr.DisplayName))
				defsName.(attr.DisplayName) = attr.ID
				defsID.(attr.ID) = attr.DisplayName
				defsAttr.(attr.DisplayName) = attr
			end
		end
		
		return .ok( Assoc{"defsName": defsName, "defsID": defsID, "defsAttr": defsAttr} )
	end
	
	public function Assoc GetWfAttrValueByName(Object prgCtx, \
		WAPIWORK	work, \
		Integer		workID, \
		String 	attrName )
		
		Dynamic attrValue
		
		Assoc res = .GetWorkAttrValues( prgCtx, workID, work )
		
		if( !res.ok )
			return .err( res.errMsg )
		end
		
		Assoc  attrVals = res.data
		
		if ( IsDefined( attrVals ) && IsFeature( attrVals, attrName ) && \
				IsDefined( attrVals.( attrName ) ) && Length( attrVals.( attrName ) ) > 0 )
			attrValue  = attrVals.( attrName )[1]
		end
		
		return .ok( attrValue )
	end
end
