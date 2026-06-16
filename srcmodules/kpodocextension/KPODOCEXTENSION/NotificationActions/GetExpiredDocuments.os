package KPODOCEXTENSION::NotificationActions

public object GetExpiredDocuments inherits KPONOTIFICATIONS::ActionSubsystem::KPONotificationsActionsSubsystem
	
	override Boolean fEnabled = true
	override String methodName = "Get expired documents"
	override integer methodID = 1100
	override function Assoc Execute( Object prgCtx,
						dynamic nodeID, Integer RuleID, Dynamic messageBody = undefined, 
						list emails = {}, list cc = {}, 
						dynamic WorkID = undefined, dynamic SubWorkID = undefined, dynamic TaskID = undefined, 
						dynamic ExtendedStrData = undefined, dynamic ExtendedIntData = undefined, 
						dynamic subject = undefined )
		
		assoc data
		
		string pExpiredList = ''
		Assoc pExtendedData
				
		string query = "select Name, ExtendedData from DTreeCore where DataID = :A1"
		dynamic dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query, nodeID)
		
		string sqlStr = "select K.MailAddress, K.FirstName, K.LastName from Assignees A inner join KUAF K on K.ID = A.AssignedTo where A.DataID = :A1"
		dynamic res = Capi.exec(prgCtx.fDBConnect.fConnection, sqlStr, nodeID)
		
		Assoc config = $LLAgent.Utils.ConfigLoad( prgCtx.fDBConnect.fConnection, 100 )
		
		if IsNotError(dbr)
			pExpiredList += Str.CRLF + '<br/>' + "Link to task: <a href=""" + config.URL + "/open/" + Str.String( nodeID ) + """>" + dbr[1].Name + "</a>"
			pExtendedData = Str.StringToValue(dbr[1].ExtendedData)
			pExpiredList += Str.CRLF + '<br/><br/>' + Str.ReplaceAll(pExtendedData.Instructions, Str.CRLF, '<br/>')
		end	
		
		list users = {}
		if IsNotError(res)
			emails = {}
			record r
			for r in res
				emails = List.SetAdd(emails, r.MailAddress)
				users = List.SetAdd(users, r.FirstName + ' ' + r.LastName)
			end
		end
		
		messageBody = Str.Replace(messageBody, '%Users%', Str.Join(users, ', '))
		messageBody = Str.Replace(messageBody, '%ExpiredList%', pExpiredList)
		
		data = assoc{ 
			"ok": true, 
			"data": undefined, 
			"messageBody": messageBody, 
			"emails": emails,
			"cc": cc,
			"subject": subject
		}
		return data
	end
	
end
