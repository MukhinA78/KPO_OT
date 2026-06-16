package KPOFIN::NotificationsServicesSubsystems

public object GetRecipientsForMemoNotify inherits KPONOTIFICATIONS::ServiceSubsystem::KPONotificationsServicesSubsystem
	
	override 	Boolean	fEnabled = true	
	override 	String	MethodName = "Get users of MAP for send remaind message(Fin MEMO Invoices)"
	override 	integer methodID = 72
	
	override function Assoc Execute( Object prgCtx, Integer nodeID, Integer ruleID )
		
		dapinode node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
		if( isError( node ) )
			return Assoc{"ok":true, "errMsg":"", "data":{} }
		end
		
		assoc settings = $KPOFIN.Utils.getFCApprovalSettings( prgCtx )
		
		assoc catOfMemoData = $PAWDATTRIBUTES.Utils.getAttrValue( prgCtx, nodeID, settings.FinanceMemoCategoryID, settings.CatTypeAttributeID )
		
		if!( catOfMemoData.ok && length( catOfMemoData.value ) > 0 )
			
			return Assoc{"ok":true, "errMsg":"", "data":{} }
		end
		
		dynamic r, catOfMemo = catOfMemoData.value[1]
		
		string sqlStr = "select [Attr_Notify] from [KPO_FIN_CategoriesOfMemo] where [Attr_RecordID] = %1"
		sqlStr = str.format( sqlStr, catOfMemo )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		if!( res.ok && length( res.data ) > 0 )
			
			return Assoc{"ok":true, "errMsg":"", "data":{} }
		end
		
		string recipiensStr = res.data[1].Attr_Notify
		list recipiens = Str.Elements( recipiensStr, ";")
		
		if( length( recipiens ) <= 0 )
			
			return Assoc{"ok":true, "errMsg":"", "data":{} }
		end
		
		assoc userData
		list eList
		for r in recipiens
			
			string el = Str.Trim( r )
			integer uID
			if( el == 'Initiator' )
				uID = node.pCreatedBy
				userData = ._GetUserByID( prgCtx, uID )
				if( userData.ok )
					eList = List.SetAdd( eList,  Assoc{ "email":userData.MailAddress, "recipientName": userData.userName } )
				end
			elseif( el == 'FC' )
				integer fcGroupID = settings.fcGroupID
				eList = List.SetUnion( eList, .getEmailsOfGroup( prgCtx, fcGroupID ) )
			else
				userData = ._GetUserByEmail( prgCtx, el )
				if( userData.ok )
					eList = List.SetAdd( eList,  Assoc{ "email":r, "recipientName": userData.userName } )
				else
					eList = List.SetAdd( eList,  Assoc{ "email":r, "recipientName": "External user." } )
				end
			end
		end
		
		return Assoc{ "ok" : true, "errMsg" : "", "data":eList }
	end
	
	function List getEmailsOfGroup( Object prgCtx, integer id )
		list eList
		dynamic u, usersData
		usersData = UAPI.ChildrenListByID( prgCtx.USession().fSession, id )
		if( usersData && Length( usersData ) > 0 )
			for u in usersData
				if( u.MailAddress )
					eList = List.SetAdd( eList, Assoc{ "email":u.MailAddress, "recipientName": ( ( u.LastName ) ? u.LastName : "" ) + " " + (( u.FirstName ) ? u.FirstName : "" ) + "( " + u.Name + " )" } )
				end
			end
		end
		return eList
	end
	
	function Assoc _GetUserByEmail(
		Object	prgCtx,
		String	mailAddress )
		
		String		sqlStr = "SELECT isNull( FirstName, '') + ' ' + isNull( LastName, '') + ' ' + isNull( MiddleName, '') + '(' +  isNull(Name, '') + ')' fullName, ID FROM KUAF WHERE ( UPPER( MailAddress ) = N'%1' OR UPPER( PersonalEmail ) = N'%1' ) AND Deleted=0"
		sqlStr	=	str.format( sqlStr, Str.Upper( mailAddress ) )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		if ( !res.ok || length( res.data ) <= 0 )
			
			return assoc{ "ok" : false, "errMsg" : str.format( "User with email: %1 isn't exist.", mailAddress ) }
		else
			
			return assoc{ "ok" : true, "userID" : res.data[ 1 ].ID, "userName" : res.data[ 1 ].fullName }
		end
	end
	
	function Assoc _GetUserByID(
		Object	prgCtx,
		integer	ID )
		
		String	sqlStr = "SELECT MailAddress, isNull( FirstName, '') + ' ' + isNull( LastName, '') + ' ' + isNull( MiddleName, '') + '(' +  isNull(Name, '') + ')' fullName, ID FROM KUAF WHERE [ID] = %1 AND Deleted=0"
		sqlStr	=	str.format( sqlStr, ID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		if ( !res.ok || length( res.data ) <= 0 )
			
			return assoc{ "ok" : false, "errMsg" : str.format( "User with ID: %1 isn't exist.", ID ) }
		else
			
			return assoc{ "ok" : true, "userID" : res.data[ 1 ].ID, "userName" : res.data[ 1 ].fullName, "MailAddress" : res.data[ 1 ].MailAddress }
		end
	end
end
