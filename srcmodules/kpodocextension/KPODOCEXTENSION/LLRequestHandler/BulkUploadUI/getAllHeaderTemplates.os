package KPODOCEXTENSION::LLRequestHandler::BulkUploadUI

public object getAllHeaderTemplates inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute( Dynamic	ctxIn, Dynamic		ctxOut,	Record	r )
			
		Object prgCtx = .PrgSession()
		//dynamic 	row
		//integer 	count
		//if ( !IsDefined( prgCtx ) || \
		//	 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
		//	return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		//end
		Assoc	res	= .getAllHeaders( prgCtx )
		
		/*if res.ok
			count = 1
			for row in res.data
				row.ID = count
				count= count +1
			end
		end*/
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true, "data" : assoc{ "data":res.data } } ) )
	end
	
	function Assoc getAllHeaders( Object prgCtx )
		//string	sqlStr = "select Distinct(transName) as Name, id  from WPTransmittals  where isUpload is null"
		String		sqlStr = "select Distinct (WP.transName) as Name " + \
							", WP.id "  + \
							", tr.trans_id as transid " + \
							"from WPTransmittals WP " + \
							"left join trans_data tr on tr.trans_id = WP.VDRID " + \
							"where (WP.isUpload is null) or (WP.isUpload=1 and WP.VDRID is not null and tr.status in (1,4,6))"
		
		Assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		return res
	end
end
