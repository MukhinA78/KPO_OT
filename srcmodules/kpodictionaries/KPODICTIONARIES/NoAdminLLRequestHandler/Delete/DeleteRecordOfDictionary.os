package KPODICTIONARIES::NoAdminLLRequestHandler::Delete

public object DeleteRecordOfDictionary inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {
		{'RecordID', IntegerType, 'RecordID', false},
		{'DictTableName', StringType, 'DictTableName', false},
		{'PrimaryKeyname', StringType, 'PrimaryKeyname', false}
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		
		return $SSCOMMON.Utils.sendJSON(
			ctxOut, this, Web.ToJSON(
				$KPODICTIONARIES.Utils.DeleteRecordOfDictionary(
					prgCtx, r.dictTableName, r.pk, r.recordID)))
	end
	
	override function void SetPrototype()
		
		.fPrototype =\
			{\
				{'RecordID', IntegerType, "DictID", FALSE}, \
				{'DictTableName', StringType, "DictTableName", FALSE}, \
				{'PrimaryKeyname', StringType, "PrimaryKeyname", FALSE}\
			}
	end
end
