package KPOINTEGRATIONS::NodeCallbacks::pawdlinks

public object CreateActivityLink inherits KPOINTEGRATIONS::NodeCallbacks
	
	override	Boolean	fEnabled = TRUE
	override	List	fSubTypes = {144, 136}
	
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		Assoc		rtnVal
		String		errMsg, cStr, oStr
		Dynamic		apiError
		List		delim
		Integer		pActiv
		
		Boolean		ok = TRUE, tk
		
		if isFeature( createInfo.request, 'nextUrl' ) && isDefined( createInfo.request.nextUrl )
			
			if isDefined( Str.LocateI( createInfo.request.nextUrl, 'actLink=true' ) )
				
				delim = Str.Elements( createInfo.request.nextUrl, '&' )
				
				tk = FALSE
				
				for cStr in delim
					
					if isDefined( Str.LocateI( cStr, 'relActId=' ) )
					
						tk = TRUE
						
						oStr = Str.Replace( Str.Lower( cStr ), Str.Lower( 'relActId=' ), '' )
						
						pActiv = Str.StringToInteger( oStr )
						
						if IsNotError( pActiv ) && IsDefined( pActiv )
							
							Assoc ret, xRefInfo;
							
							xRefInfo.Node = node.pID
							xRefInfo.xNode = pActiv
							xRefInfo.DocXRefTyp = 'RELATED_ACTIVITY'
							
							ret = $RecMan.RIMSUtils.CreateXReference( dapiCtx.fprgCtx, xRefInfo );
							
							ok = ret.ok
							errMsg = ret.errMsg
							break
						end
					end
				end
				
				if ( tk == FALSE )
					
					ok = FALSE
					errMsg = [PAWDLINKS.CannotGetRelatedActivityId]
				end
			end
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		
		return rtnVal
	end
end
