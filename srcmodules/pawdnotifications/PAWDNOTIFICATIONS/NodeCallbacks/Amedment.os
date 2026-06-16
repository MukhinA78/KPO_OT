package PAWDNOTIFICATIONS::NodeCallbacks

public object Amedment inherits PAWDNOTIFICATIONS::NodeCallbacks

	override	Boolean	fEnabled = true
	override	List	fSubTypes = { 136 }
	
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		Assoc		rtnVal, clssif
		String		errMsg
		Dynamic		apiError, cGl, cAg, cl, amdAttrValue, status, item
		List		categoryList, needCat
		Boolean		ok = true, go = false, go1 = false
		Integer		amdCatID, amdAttrID
		
		//-----------Is this post-award object---------------------------------------------------------
		cGl = CAPI.IniGet( dapiCtx.fprgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
		cAg = CAPI.IniGet( dapiCtx.fprgCtx.fDbConnect.fLogin, 'PAWDNOTIFICATIONS', 'constantsSettings' )
		if( Type( cAg ) == StringType )
			cAg = Str.StringToValue( cAg )
		end
		if IsNotError( cGl ) && IsDefined( cGl ) && IsNotError( cAg ) && IsDefined( cAg )
			if	IsFeature( cGl, 'classMain' ) && IsDefined( cGl.classMain ) && 
				IsFeature( cAg, 'AmdClassification' ) && IsDefined( cAg.AmdClassification ) &&
				IsFeature( cAg.AmdClassification, 'value' ) && IsDefined( cAg.AmdClassification.value )
				
				clssif = $Doctemplates.Util.GetClassifications( dapiCtx.fprgCtx, node, true )
				if ( clssif.ok )
					for cl in clssif.data
						if ( cl.pID == cGl.classMain )
							go = true
						end
						if ( cl.pID == cAg.AmdClassification.value )
							go1 = true
						end
					end
				end
			end
		end
		
		if( go != go1 )
			go = false
		end
		
		if ( go )
			if	IsFeature( cAg, 'attrFinancialImpact' ) && IsDefined( cAg.attrFinancialImpact ) &&
				IsFeature( cAg.attrFinancialImpact, 'value' ) && IsDefined( cAg.attrFinancialImpact.value ) &&
				IsFeature( cAg.attrFinancialImpact.value, 'CategoryID' ) && IsDefined( cAg.attrFinancialImpact.value.CategoryID ) &&
				IsFeature( cAg.attrFinancialImpact.value, 'AttributeID' ) && IsDefined( cAg.attrFinancialImpact.value.AttributeID )
				
				amdAttrID = cAg.attrFinancialImpact.value.AttributeID
				amdCatID = cAg.attrFinancialImpact.value.CategoryID
			else
				go = false
			end
		end
		
		if( go )
			go = false
			
			status = $LLIApi.CacheUtil.Load( dapiCtx.fprgCtx, createInfo.attrCacheID )
			if( status.ok )
				categoryList = Assoc.Keys( status.objectValue.fDefinitions )
			end

			for item in categoryList
				if( item[1] == amdCatID )
					go = true
					needCat = item
					break
				end
			end
		end
		if( go )
			go = false
			amdAttrValue = status.objectValue.fData.( needCat ).Values[1].( amdAttrID ).Values[1]
			if ( amdAttrValue )
				go = true
			end
		end
		
		if( go )
			Integer vol = node.pVolumeID
			String	sqlStr = "delete from [PAWDNotificationsCurrentLog] where "
			sqlStr	+= " [NotifID] in ( 9010, 9011 ) and abs( ID ) = abs(" + Str.String( vol ) + ")"
			$SSCOMMON.Utils.execSQL(  dapiCtx.fprgCtx, this, sqlStr, true )
		end
		//---------------------------------------------------------------------------------------------
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		
		return rtnVal
	end
end
