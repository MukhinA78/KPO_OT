package KPOCORRESPONDENCE::AdminRequestHandlers

public object CorrFix inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE AdminRequestHandler'#
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		/*  
		 * Fix wrong created attachments. Has been used after adding multiline language attribute.
		 */
		List retVal = {}
		Assoc res
		if IsFeature(request, "Attrs") && IsDefined(request.Attrs)
			List attrs = Str.StringToValue(request.Attrs)
			if IsDefined(attrs) && Length(attrs) > 0
				echo(attrs)
				if IsFeature(request, "IDS") && IsDefined(request.IDS)
					List ids = Str.StringToValue(request.IDS)
					if IsDefined(ids) && Length(ids) > 0
						echo(ids)
						Integer id
						for id in ids
							res = $kpocorrespondence.Utils.UpdateAttachment(.PrgSession(), attrs, id)
							Assoc tmp = Assoc{}
							if res.ok
								tmp.(id) = "ok"
							else
								tmp.(id) = res.errMsg
							end
							retVal = {@retVal, tmp}
						end
					end
				end
			end
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) );
	end
end