package PAWDATTRIBUTES::NodeCallbacks

public object CON_CategoryUpdate inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 

	override 	Boolean fEnabled = true;
	override	List fApplTypes = {848};

	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		//if dapiCtx.fSession.Login.UserID == 1000
		//	return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		//end
		Assoc		rtnVal
		String		errMsg, CONContractAttr, CORContractAttr, CONValidityStart, CONValidityEnd
		Dynamic		apiError, cRet, classif, cl, rec, rNode, classCON, classCOR, newValue
		Boolean		ok = true, hasNEXT = true, isReindex = false
		Integer		DefID, AttrID
		List		relatedNodes, dataIDs, CONValidityStartVal, CONValidityEndVal
		
		// get settings
		cRet = CAPI.IniGet( dapiCtx.fPrgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
		if IsNotError( cRet ) && IsDefined( cRet )
			if IsFeature( cRet, 'classCON' ) && IsDefined( cRet.classCON )
				classCON = cRet.classCON
			else
				hasNEXT = false
			end
		end
		
		cRet = CAPI.IniGet( dapiCtx.fPrgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDCLASSCORSETTINGS' )
		if IsNotError( cRet ) && IsDefined( cRet )
			if IsFeature( cRet, 'classCOR' ) && IsDefined( cRet.classCOR )
				classCOR = cRet.classCOR
			else
				hasNEXT = false
			end
			if IsFeature( cRet, 'CONContractAttr' ) && IsDefined( cRet.CONContractAttr )
				CONContractAttr = cRet.CONContractAttr
			else
				hasNEXT = false
			end
			if IsFeature( cRet, 'CORContractAttr' ) && IsDefined( cRet.CORContractAttr )
				CORContractAttr = cRet.CORContractAttr
			else
				hasNEXT = false
			end
			if IsFeature( cRet, 'CONValidityStart' ) && IsDefined( cRet.CONValidityStart )
				CONValidityStart = cRet.CONValidityStart
			else
				hasNEXT = false
			end
			if IsFeature( cRet, 'CONValidityEnd' ) && IsDefined( cRet.CONValidityEnd )
				CONValidityEnd = cRet.CONValidityEnd
			else
				hasNEXT = false
			end
		end
		
		//check for CON
		if (hasNEXT)
			hasNEXT = false
			classif = $Doctemplates.Util.GetClassifications( dapiCtx.fPrgCtx, node, true )
			if ( classif.ok )
				for cl in classif.data
					if ( cl.pID == classCON )
						hasNEXT = true
					end
				end
			end
		end
		if (hasNEXT)
			
			dataIDs = Str.Elements( CONContractAttr, "_" )
			DefID = Str.StringToValue( dataIDs[ 2 ] )
			AttrID = Str.StringToValue( dataIDs[ 3 ] )
			
			//check for reindex column
			if isDefined(updateInfo) and IsFeature( updateInfo, "valueChanges" )
				for rec in updateInfo.valueChanges
					if rec.CatID == DefID and rec.AttrID == AttrID  and isDefined(rec.New)
						isReindex = true
						newValue = rec.New
					end
				end
			 	
			 	if (isReindex)
					dataIDs = Str.Elements( CONValidityStart, "_" )
					DefID = Str.StringToValue( dataIDs[ 2 ] )
					AttrID = Str.StringToValue( dataIDs[ 3 ] )
					cRet = PAWDATTRIBUTES::Utils::Utils.getAttrValue(dapiCtx.fPrgCtx, node.pID, DefID, AttrID)
					if ( cRet.ok )
						CONValidityStartVal = cRet.value
					end
					
					dataIDs = Str.Elements( CONValidityEnd, "_" )
					DefID = Str.StringToValue( dataIDs[ 2 ] )
					AttrID = Str.StringToValue( dataIDs[ 3 ] )
					cRet = PAWDATTRIBUTES::Utils::Utils.getAttrValue(dapiCtx.fPrgCtx, node.pID, DefID, AttrID)
					if ( cRet.ok )
						CONValidityEndVal = cRet.value
					end
					
					// get related
					cRet = PAWDATTRIBUTES::Utils::Utils.getRelatedByAttr(dapiCtx.fPrgCtx, newValue, classCOR, CONContractAttr, CORContractAttr)
							
					if ( cRet.ok )
						relatedNodes = cRet.value
						for rNode in relatedNodes
							$LLIAPI.ColumnUtil.SetColumnValue( dapiCtx.fPrgCtx, "sys_COrValidityStart", rNode, CONValidityStartVal[1] )
							$LLIAPI.ColumnUtil.SetColumnValue( dapiCtx.fPrgCtx, "sys_COrValidityEnd", rNode, CONValidityEndVal[1] )
						end
					end
				end
			end
		end
		
		if IsUndefined( rtnVal.OK )	
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		
		return rtnVal
	end
	
	private function void _Test()
		Dynamic prgCtx = $Doctemplates.Util.getPrgCtx()
		
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, 60056 )
		
		Assoc result = $LLIApi.NodeUtil.FindDapiCtx( node )
		
		if result.OK
			Object	dapiCtx = result.DapiCtx
			
			.CBCategoriesUpdatePost(dapiCtx,node,Assoc.CreateAssoc(),prgCtx )
		end
	end
end