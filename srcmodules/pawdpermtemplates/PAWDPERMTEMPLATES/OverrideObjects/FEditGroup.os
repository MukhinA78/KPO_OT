package PAWDPERMTEMPLATES::OverrideObjects

public object FEditGroup inherits PAWDPERMTEMPLATES::OverrideObjects::Patch

	private object FEditGroup = WEBUSER::UserRequestHandler::EditGroup::FEditGroup

	function String UGActionCB( Record u )
	
		String		retVal = ''
		String template = '<span style="float:right; %1">Exclusion date: %2</span>'
		//.fGroup.ID
		String selectStmt = "select ToDate from KUAFChildren_KPOExt where ID = :A1 and ChildID = :A2"
		Dynamic res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, selectStmt, false,
								{.fGroup.ID, 
								u.ID})
															
		if res.ok and Length(res.data) > 0
			String style = ''
			if res.data[1].ToDate < Date.Now()
				style = 'color:red;'
			end
			retVal = Str.Format( template, style, Date.DateToString(res.data[1].ToDate, "%d.%m.%Y"))
			//retVal = Str.Format( template, res.data[1].ToDate)
		end	
		
		return retVal

	end
	
	public function New()
	
		Dynamic _new = OS.NewTemp( this )
		.WrapNewScript( .FEditGroup, 'UGActionCB', .UGActionCB )
		
		return _new
	end
end
