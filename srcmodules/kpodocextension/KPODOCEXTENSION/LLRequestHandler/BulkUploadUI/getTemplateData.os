package KPODOCEXTENSION::LLRequestHandler::BulkUploadUI

public object getTemplateData inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "fullname", Stringtype, "nodeID", true },
				{ "rec", Stringtype, "rec", true }
			}
	override function Dynamic Execute( Dynamic	ctxIn, Dynamic		ctxOut,	Record	r )
			
		list 		columns, gridData
		Assoc 		header, res
		Dynamic 	col, rec
		Boolean		hasVDR = false
		String		action
		
		if ( isFeature(r, "rec") && isDefined(r.rec) )
			rec = Web.FromJSON(r.rec)
			if ( Type( rec ) == Assoc.AssocType )
				if ( isFeature(rec, "transid") && isDefined(rec.transid) )
					hasVDR = true
				end
				
			end
		end
		
		if !(hasVDR)
			if !( r.action )
				action = "forDisplay"
			else
				action = r.action
			end
			
			if ( r.fullname )
				 columns = KPODOCEXTENSION::Utils::BulkUtils.getColumsForBulkUpload(r.prgCtx ,action, r.fullname)
			end
			if (columns)
				for col in columns
					header.(col.id) = col.id
				end
			end
			Dynamic		url			=  .Url()
			gridData = KPODOCEXTENSION::Utils::BulkUtils.getGridDataForBulkUpload(r.prgCtx , r.fullname, header, url)
			
			
			if gridData == undefined
				res = assoc{ "ok":false, "errMsg" : "Compound was not found, it may have been deleted after unpacking, please unpack again" }
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
			end
			
			
			res = assoc{ "ok":true, "data" : assoc{ "columns" : columns, "gridData" : gridData } }
			
		else
			res = KPODOCEXTENSION::Utils::BulkUtils.getDataForBulkNextStep( r.prgCtx, r.fullname, rec.id )
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )

	end
end
