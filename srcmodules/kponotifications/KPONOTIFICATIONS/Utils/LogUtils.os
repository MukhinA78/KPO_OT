package KPONOTIFICATIONS::Utils

public object LogUtils inherits KPONOTIFICATIONS::KPONOTIFICATIONSRoot
	string fLogLevel = 'all'// message warning error critical 
	function void putToLog( Object	prgCtx, Assoc data )
		Boolean go = $KPONOTIFICATIONS.loging
		if( go )
			string	sqlStr =	"insert into [KPONotificationsLog] " +
								"( [RuleID], [NodeID], [NodeName], [DTime], [Message], [Status], [MapID], [StepID] ) " +
								"values " +
								"( %1, %2, " + 
								( ( data.NodeName )?"N'%3'":"NULL" ) +
								", '%4', N'%5', N'%6', %7, %8)"
			sqlStr = str.format( sqlStr,
				data.RuleID,
				data.NodeID,
				data.NodeName,
				Date.DateToString( Date.Now(), '%Y-%m-%d %H:%M:%S' ),
				str.ReplaceAll( data.Message, "'", "''" ),
				data.Status,
				( data.MapID ) ? data.MapID : 'NULL',
				( data.StepID ) ? data.StepID : 'NULL' )
			boolean	ok = false
			if( .fLogLevel == 'all' )
				ok = true
			elseif( .fLogLevel == data.Status )
				ok = true
			end
			if( ok )
				$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			end
		end
	end
end
