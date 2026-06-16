package KPOFIN::NotificationsActions

public object FinInvoiceGetBodyForToArchive inherits KPONOTIFICATIONS::ActionSubsystem::KPONotificationsActionsSubsystem
	override Boolean fEnabled = true
	override String methodName = "Fin Invoices prepare body for Send to Archive"
	override integer methodID = 5103
	
	override function Assoc Execute( Object prgCtx,
						dynamic nodeID, Integer RuleID, Dynamic messageBody = undefined, 
						list emails = {}, list cc = {}, 
						dynamic WorkID = undefined, dynamic SubWorkID = undefined, dynamic TaskID = undefined, dynamic ExtendedStrData = undefined, dynamic ExtendedIntData = undefined )
		
		assoc data
		
		recarray documents
		assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		string query
		/*
		query = "select dt5.DataID, dt5.Name from DTreeAncestors anc5 " + \
				"inner join DTree dt5 on anc5.DataID = dt5.DataID and anc5.AncestorID = %1 and dt5.SubType = 136 where dt5.ModifyDate >= DATEADD( day, -1, GETDATE() )"
				 */
		// Old logic: we find all new invoices in Archive folder
		// New logic: we find only new invoices in Archive folder with previous status “For AP Manager approval”
		query = "select dt5.DataID, dt5.Name from DTreeAncestors anc5 " + \
				" inner join DTree dt5 on anc5.DataID = dt5.DataID and anc5.AncestorID = %1 and dt5.SubType = 136 " + \
				" inner join DTree dtDoc on dtDoc.ParentID = dt5.DataID " + \
				" inner join DAuditNew dau on dau.DataID = dtDoc.DataID " + \
					"   and dau.EventID = (select max(dau1.EventID) from DAuditNew dau1 where dau1.DataID = dtDoc.DataID " + \
					"   and dau1.AuditID = 10 /* AttrChange */ " + \
					"   and dau.ValueKey = 'Finance Invoice[1].Status[1]') " + \
				" where dt5.ModifyDate >= DATEADD( day, -1, GETDATE() ) " + \
				" and dau.Value1 = '%2'"
		query = str.format( query, settings.invArchiveReceivedParentID, settings.StatusToAPM )
		assoc res	= $SSCOMMON.Utils.execSQL( prgCtx, this, query, true )
		if( !res.ok )
			data = assoc{
				"ok": false,
				"data": undefined,
				"messageBody": "SQL Query error: " + query,
				"emails": emails,
				"cc": cc
			}
			return data
		end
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
				RecArray.AddRecord( documents, { name, link, id } )
			end
		else
			data = assoc{
				"ok": false,
				"data": undefined,
				"messageBody": "Documents not found from query. Query: " + query,
				"emails": emails,
				"cc": cc
			}
			return data
		end
		assoc messageContent = $kpofin.Utils.getMessage( prgCtx, "toArchive.html", assoc{ "documents" : documents } )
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
