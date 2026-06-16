package SSEMAILSUPPORT::Utils

public Object Utils inherits SSEMAILSUPPORT::SSEMailSupportRoot
	
	function assoc getTemplateByID( object prgCtx, string templateID  )
		String templateStmt = "SELECT Subject, Message FROM SSEmailTemplates WHERE TemplateID = N'%1'"
		templateStmt = str.format( templateStmt, templateID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, templateStmt, true )
		if !res.ok
			return res
		end
		if Length(res.data) == 0
			return assoc{ "ok":false, "errMsg" : "Undefined template" }
		end
		String emailSubject = res.data[1].Subject
		String emailBodyTemplate = res.data[1].Message
		
		return assoc{ "ok":true, "errMsg" : "", "data" : assoc{ "emailSubject" : emailSubject, "emailBodyTemplate" : emailBodyTemplate} }
	end
	
	function recarray getAllTemplates ( Object prgCtx )
		
		Record		rec
		recarray 	ret = recarray.create({"ID", "TemplateID", "Name"})
		
		String sqlStr = "SELECT ID, TemplateID, Name FROM dbo.SSEmailTemplates order by TemplateID"
		assoc	res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( res.ok )
			for rec in res.data
				RecArray.AddRecord( ret, { rec.ID, rec.TemplateID, rec.Name } )
			end
		end
		return ret
	end
end
