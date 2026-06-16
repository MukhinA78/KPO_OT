package KPOINTEGRATIONS::Utils

public object RiskPoyntUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	function assoc getTitleValue( object prgCtx, dynamic attrData, assoc settings )
		
		dynamic cat
		
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.categoryID )
				break
			end
		end
		
		string title = attrData.fData.( cat ).Values[ 1 ].( settings.titleAttrID ).Values[ 1 ]
		
		if( !isDefined( title ) && title != "" )
			return assoc{"ok":false, "errMsg":"Cannot get title attribute value"}
		end
		
		return assoc{"ok":true, "data":title, "errMsg":""}
	end	
	
	function assoc getRequestValue( object prgCtx, dynamic attrData, assoc settings )
		
		dynamic cat
		
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.categoryID )
				break
			end
		end
		
		string request = attrData.fData.( cat ).Values[ 1 ].( settings.requestAttrID ).Values[ 1 ]
		
		if( !isDefined( request ) && request != "" )
			return assoc{"ok":false, "errMsg":"Cannot get Request attribute value"}
		end
		
		return assoc{"ok":true, "data":request, "errMsg":""}
	end	
	
	function assoc getFacilityCodeValue( object prgCtx, dynamic attrData, assoc settings )
		
		Assoc facility = Assoc.CreateAssoc()
		
		dynamic cat
		for cat in assoc.keys( attrData.fData )
			if( cat[1] == settings.categoryID )
				break
			end
		end
		
		facility.ID = attrData.fData.( cat ).Values[ 1 ].( settings.facilityAttrID ).Values[ 1 ]
		
		string sqlStr = str.format( "select Attr_Code as Code from KPO_RiskPoynt_Facilities where Attr_RecordID = %1", facility.ID )
		Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok || length( res.data ) <= 0 )
			return assoc{"ok":false, "errMsg":"Cannott get Facility Code attribute value"}
		end
		
		facility.Code = res.data[1].Code
		
		return assoc{"ok":true, "data":facility, "errMsg":""}
	end
	
end
