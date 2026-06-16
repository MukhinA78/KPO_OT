package KPOTRANSMITTALEXTENSION::NotificationsServiceSubsystem

public Object GetTaskPerformers inherits KPONOTIFICATIONS::ServiceSubsystem::KPONotificationsServicesSubsystem
	override	Boolean	fEnabled = true
	override	String	MethodName = "EDPM Get Task performers"
	override	integer methodID = 80
	
	override function Assoc Execute( Object prgCtx, Integer nodeID, Integer ruleID )
	
		list	eList
		Dynamic user
		string sqlstm = "select [ExtendedData] from [DTree] where [DataID]=%1"
		//string sqlstm = "select [To] as EngineersMails from KPO_EDPM_Transmittal_Audit ta where ta.TaskID = %1"
		sqlstm = str.format( sqlstm, nodeID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlstm )
		if( !res.ok || \
			length( res.data ) == 0 || \
			isUndefined( res.data[1].EngineersMails ) || \
			res.data[1].EngineersMails == "" )
			
			return Assoc{"ok" : true, "errMsg":"", "data" : eList }
		end
		string strRes = res.data[1].ExtendedData
		dynamic dRes = Str.StringToValue( strRes )
		
		if( type( dRes ) != Assoc.AssocType || !isFeature( dRes, 'Discipline' ) || !isFeature( dRes.Discipline, 'llusers' ) )
			return Assoc{"ok" : true, "errMsg":"", "data" : eList }
		end
		
		for user in dRes.Discipline.llusers
			
			String name = user.FirstName + ' ' + user.LastName
			eList = List.SetAdd( eList,  Assoc{ "email":user.MailAddress, "recipientName": name } )
		end
		
		return Assoc{"ok":true, "errMsg":"", "data":eList }
	end
end
