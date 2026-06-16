package KPOFIN::NotificationsServicesSubsystems

public object GetFinDepartmentInvoiceUsers inherits KPONOTIFICATIONS::ServiceSubsystem::KPONotificationsServicesSubsystem
	override 	Boolean	fEnabled = true	
	override 	String	MethodName = "Get users of department for send remaind message(Fin Invoices)"
	override 	integer methodID = 70
	
	override function Assoc Execute( Object prgCtx, Integer nodeID, Integer ruleID )
		
		if( isUndefined( nodeID ) )
			return Assoc{ "ok" : true, "errMsg" : "", "data":{} }
		end
		dapinode node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
		if( isError( node ) )
			return Assoc{"ok":true, "errMsg":"", "data":{ Assoc{ "email":"error@errorService.kpo.kz", "recipientName": "error" } } }
		end
		dapinode pnode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pParentID )
		if( isError( pnode ) )
			return Assoc{"ok":true, "errMsg":"", "data":{ Assoc{ "email":"error@errorService.kpo.kz", "recipientName": "error" } } }
		end
		list eList
		if( isDefined( node ) && isFeature( node, 'pExtendedData' ) && isFeature( node.pExtendedData, 'finInvoiceDepGroup' ) )
			
			dynamic departmentGroupID = pnode.pExtendedData.finInvoiceDepGroup
			assoc	res	= $KPOFIN.Utils.getUsersOfGroup( prgCtx, departmentGroupID )
			integer i, uID
			dynamic userResult
			
			string recipientName
			for( i = 1; i <= length( res.data); i += 1 )
				uID = res.data[ i ].id
				userResult = UAPI.GetUserByID( prgCtx.uSession().fSession , uID )
				if( !isError( userResult ) && length( userResult ) > 0 )
					recipientName = userResult[ 1 ].LastName + ' ' + userResult[ 1 ].FirstName + ' (' + userResult[ 1 ].Name + ')'
					eList = List.SetAdd( eList,  Assoc{ "email":userResult[ 1 ].MailAddress, "recipientName": recipientName } )
				end
			end
		end
		return Assoc{ "ok" : true, "errMsg" : "", "data":eList }
	end
end
