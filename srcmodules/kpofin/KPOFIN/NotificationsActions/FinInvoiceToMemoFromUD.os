package KPOFIN::NotificationsActions

public object FinInvoiceToMemoFromUD inherits KPONOTIFICATIONS::ActionSubsystem::KPONotificationsActionsSubsystem
	override Boolean fEnabled = true
	override String methodName = "Fin Invoices prepare body for Send to Memo from UD"
	override integer methodID = 5104
	override function Assoc Execute( Object prgCtx,
						dynamic nodeID, Integer RuleID, Dynamic messageBody = undefined, 
						list emails = {}, list cc = {}, 
						dynamic WorkID = undefined, dynamic SubWorkID = undefined, dynamic TaskID = undefined, dynamic ExtendedStrData = undefined, dynamic ExtendedIntData = undefined )
		
		assoc data
		string query
		
		assoc queryData = $KPONOTIFICATIONS.Utils.getSearchingRawSql( prgCtx, RuleID )
		
		if( !queryData.ok )
		
			return assoc{
				"ok": false,
				"data": undefined,
				"messageBody": queryData.errMsg,
				"emails": emails,
				"cc": cc
			}
		end
		
		query = queryData.data
		
		assoc res	= $SSCOMMON.Utils.execSQL( prgCtx, this, query, true )
		
		if( !res.ok )
			
			return assoc{
				"ok": false,
				"data": undefined,
				"messageBody": res.errMsg,
				"emails": emails,
				"cc": cc
			}
		elseif( length( res.data ) <= 0 )
			return assoc{
				"ok": false,
				"data": undefined,
				"messageBody": "Can't found data ftom query. Query: " + query,
				"emails": emails,
				"cc": cc
			}
		end
		
		assoc settings = $Kpofin.Utils.getSettings( prgCtx )
		integer memoFolderID = settings.UrgentUploadFolderID
		string url = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined )
		string link =  "<a href=""" + url + "/OTCS/livelink.exe?func=ll&objId=" + Str.String( Math.Abs( memoFolderID ) ) + "&objAction=browse" + """>“Memo from UD</a>"
		messageBody = Str.ReplaceAll( messageBody, '%MemoFromUDLink%' , link )
		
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
