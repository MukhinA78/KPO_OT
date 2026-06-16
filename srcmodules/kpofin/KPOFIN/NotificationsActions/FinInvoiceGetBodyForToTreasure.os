package KPOFIN::NotificationsActions

public object FinInvoiceGetBodyForToTreasure inherits KPONOTIFICATIONS::ActionSubsystem::KPONotificationsActionsSubsystem
	override Boolean fEnabled = true
	override String methodName = "Fin Invoices prepare body for Send to Treasure"
	override integer methodID = 5102
	override function Assoc Execute( Object prgCtx,
						dynamic nodeID, Integer RuleID, Dynamic messageBody = undefined, 
						list emails = {}, list cc = {}, 
						dynamic WorkID = undefined, dynamic SubWorkID = undefined, dynamic TaskID = undefined, dynamic ExtendedStrData = undefined, dynamic ExtendedIntData = undefined )
		
		assoc data
		
		recarray documents
		assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		string query
		
		query = "select dt5.DataID, dt5.Name from DTreeAncestors anc5 " + \
				"inner join DTree dt5 on anc5.DataID = dt5.DataID and anc5.AncestorID = %1 and dt5.SubType = 136 where dt5.ModifyDate >= DATEADD( day, -1, GETDATE() )"
		query = str.format( query, settings.invTreasureParentID )
		assoc res	= $SSCOMMON.Utils.execSQL( prgCtx, this, query, true )
		
		if ( res.ok && length( res.data ) > 0 )
			documents = RecArray.Create( {
					'name',
					'link',
					'id' } )
			integer i
			for( i = 1; i<=length( res.data ); i+=1 )
				string name = res.data[ i ].Name
				integer id = res.data[ i ].DataID
				string url = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined )
				string link =  "<a href=""" + url + "/OTCS/livelink.exe?func=ll&objId=" + Str.String( Math.Abs( id ) ) + "&objAction=browse" + """>" + name + "</a>"
				RecArray.AddRecord( documents, { name, link, id  } )
			end
		else
			return assoc{
				"ok": false
			}
		end
		assoc messageContent = $kpofin.Utils.getMessage( prgCtx, "toTreasure.html", assoc{ "documents" : documents } )
		messageBody =  messageContent.data//Str.Replace( messageBody, '%html%', messageContent.data)
		data = assoc{
			"ok": true,
			"data": undefined,
			"messageBody": messageBody,
			"emails": emails,
			"cc": cc
		}
		return data
	end
end
