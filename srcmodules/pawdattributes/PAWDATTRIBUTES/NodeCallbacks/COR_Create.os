package PAWDATTRIBUTES::NodeCallbacks
public object COR_Create inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 
	
	override	Boolean fEnabled = true
	override	List fApplTypes = {0, 144, 136}
	
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		Assoc		rtnVal
		String		errMsg, CONContractAttr, CORContractAttr, CONValidityStart, CONValidityEnd
		Dynamic		apiError, cRet, classif, cl, rec, rNode, classCON, classCOR, newValue
		Boolean		ok = TRUE, hasNEXT = TRUE, isReindex = false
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
		
		//check for COR
		if ( hasNEXT )
			hasNEXT = false
			classif = $Doctemplates.Util.GetClassifications( dapiCtx.fPrgCtx, node, true )
			if ( classif.ok )
				for cl in classif.data
					if ( cl.pID == classCOR )
						hasNEXT = TRUE
					end
				end
			end
		end
		
		if( hasNEXT )
			
			dataIDs = Str.Elements( CORContractAttr, "_" )
			DefID = Str.StringToValue( dataIDs[ 2 ] )
			AttrID = Str.StringToValue( dataIDs[ 3 ] )
			
			//check for reindex column
			if isDefined(updateInfo) and IsFeature( updateInfo, "valueChanges" )
				for rec in updateInfo.valueChanges
					if rec.AttrID == AttrID and isDefined( rec.New )
						
						isReindex = true
						newValue = rec.New
					end
				end
				
				if (isReindex)
					// get related
					cRet = PAWDATTRIBUTES::Utils::Utils.getRelatedByAttr(dapiCtx.fPrgCtx, newValue, classCON, CORContractAttr, CONContractAttr )
					
					if( cRet.ok && Length(cRet.value) > 0 )
						rNode = cRet.value[1]
						
						if isDefined(rNode)
							dataIDs = Str.Elements( CONValidityStart, "_" )
							DefID = Str.StringToValue( dataIDs[ 2 ] )
							AttrID = Str.StringToValue( dataIDs[ 3 ] )
							cRet = PAWDATTRIBUTES::Utils::Utils.getAttrValue(dapiCtx.fPrgCtx, rNode, DefID, AttrID)
							if( cRet.ok )
								CONValidityStartVal = cRet.value
							end
							
							dataIDs = Str.Elements( CONValidityEnd, "_" )
							DefID = Str.StringToValue( dataIDs[ 2 ] )
							AttrID = Str.StringToValue( dataIDs[ 3 ] )
							cRet = PAWDATTRIBUTES::Utils::Utils.getAttrValue(dapiCtx.fPrgCtx, rNode, DefID, AttrID)
							if ( cRet.ok )
								CONValidityEndVal = cRet.value
							end
							
							$LLIAPI.ColumnUtil.SetColumnValue( dapiCtx.fPrgCtx, "sys_COrValidityStart", node.pID, CONValidityStartVal[1] )
							$LLIAPI.ColumnUtil.SetColumnValue( dapiCtx.fPrgCtx, "sys_COrValidityEnd", node.pID, CONValidityEndVal[1] )
						end
					end
					
					if ( cRet.ok )
						relatedNodes = cRet.value
						for rNode in relatedNodes
							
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
end