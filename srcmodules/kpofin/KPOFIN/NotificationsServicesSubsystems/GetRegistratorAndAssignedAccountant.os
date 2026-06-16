package KPOFIN::NotificationsServicesSubsystems

public object GetRegistratorAndAssignedAccountant inherits KPONOTIFICATIONS::ServiceSubsystem::KPONotificationsServicesSubsystem
	override 	Boolean	fEnabled = true	
	override 	String	MethodName = "Get registrators and assigned accountant for send remaind message(Fin Invoices)"
	override 	integer methodID = 71
	
	override function Assoc Execute( Object prgCtx, Integer nodeID, Integer ruleID )
		
		dapinode node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
		if( isError( node ) )
			return Assoc{"ok":true, "errMsg":"", "data":{ Assoc{ "email":"error@errorService.kpo.kz", "recipientName": "error" } } }
		end
		dapinode pnode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pParentID )
		if( isError( pnode ) )
			return Assoc{"ok":true, "errMsg":"", "data":{ Assoc{ "email":"error@errorService.kpo.kz", "recipientName": "error" } } }
		end
		assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		dynamic registratorGroupID = settings.registratorsGroupID
		assoc	res	= $KPOFIN.Utils.getUsersOfGroup( prgCtx, registratorGroupID )
		integer i, uID
		dynamic userResult
		list eList
		string recipientName
		for( i = 1; i <= length( res.data); i += 1 )
			uID = res.data[ i ].id
			userResult = UAPI.GetUserByID( prgCtx.uSession().fSession , uID )
			if( !isError( userResult ) && length( userResult ) > 0 )
				recipientName = userResult[ 1 ].LastName + ' ' + userResult[ 1 ].FirstName + ' (' + userResult[ 1 ].Name + ')'
				eList = List.SetAdd( eList,  Assoc{ "email":userResult[ 1 ].MailAddress, "recipientName": recipientName } )
			end
		end
		//
		// Get Assigned accountant
		//
		integer assignedAccountantID
		assoc accountantData = $PAWDATTRIBUTES.Utils.getAttrValue( prgCtx, nodeID, settings.FinanceInvoicesCategoryID, settings.AccountantAttributeID )
		if( accountantData.ok && length( accountantData.value ) > 0 )
			
			assignedAccountantID = accountantData.value[ 1 ]
			dynamic assignedAccountant = UAPI.GetUserByID( prgCtx.uSession().fSession , assignedAccountantID )
			if( !isError( assignedAccountant ) && length( assignedAccountant ) > 0 )
				recipientName = assignedAccountant[ 1 ].LastName + ' ' + assignedAccountant[ 1 ].FirstName + ' (' + assignedAccountant[ 1 ].Name + ')'
				eList = List.SetAdd( eList,  Assoc{ "email" : assignedAccountant[ 1 ].MailAddres, "recipientName": recipientName } )
			end
		end
		return Assoc{ "ok" : true, "errMsg" : "", "data":eList }
	end
end
