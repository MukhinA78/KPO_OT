package KPODOCEXTENSION::WebNodeCmd

public Object addCoverSheet inherits KPODOCEXTENSION::WebNodeCmd::WebNodeCmd
	
	override boolean fEnabled = True 
	override string fName = 'EDPM Add Cover Sheet'
	override string fQueryString = 'func=ll&objID=%1&objAction=addCoverSheet&nextURL=%2' 
	override integer fMenuSectionID = 8
	
	override function list _Nodetypes()
		
		return { $TypeDocument }
		
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object		prgCtx,\				//	Program session.
		Dynamic		node,\					//	WebNodes view row.
		Dynamic		parent		= Undefined )	//	WebNodes view row.

		Boolean		retVal = true
		Dynamic		status
		Integer		parentID
		
		if isUndefined(parent)
			if isFeature(node,"ParentID") && isDefined(node.ParentID)
				parentID = node.ParentID
			else
				retVal = false
			end
		else
			parentID = parent.DataID
		end
		
		//parent node has category
		if retVal
			Assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledByType(prgCtx, parentID, {"CON1", "VEN", "CON3"})
			if !( res.ok and res.value )
				retVal = false
			end
		end
		
		// node is master document
		if !( node.Ordering == 0 ) and retVal
			retVal = false
		end
		
		//user is in DCC group
		status = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
		if ( isNotError( status ) && isDefined( status ) ) and retVal

			if isFeature(status,"DCCGroup_ID")
				
				RecArray	arrayData
				Record		rec
				Boolean		found = false
				
				arrayData = UAPI.MembershipListByID( prgCtx.USession().fSession, prgCtx.USession().fUserID, UAPI.Any )
				if IsError( arrayData )
					retVal = false
				else
					for rec in arrayData
						if ( rec.ID == Str.StringToInteger(status.DCCGroup_ID) )
							found = true
							break
						end
					end
					
					if !found
						retVal = false
					end
				end
				
			end
			
		end
		
		return retVal

	end
	
	override function string _QueryString(record args, dynamic node)
		
		return Str.Format(.fQueryString, node.dataId, Web.Escape(args.nextUrl))
		
	end

end
