package KPODICTIONARIES::NoAdminLLRequestHandler::Delete

public object clearCascadeAttrvalue inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {\
		{'cascadeAttrsParemeters', StringType, 'cascadeAttrsParemeters', false}, \
		{'pk', StringType, 'pk', false}, \
		{'value', IntegerType, 'value', false} \
	}
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r)
		
		Object	prgCtx	 = .PrgSession()
		string	pk = r.pk
		integer	value = r.value
		dynamic	cascadeAttrsParemeters = Web.FromJSON(r.cascadeAttrsParemeters)
		dynamic cascadeSqlData = $KPODICTIONARIES.CascadeUtils.GetCascadeClearAttrSQL(prgCtx, cascadeAttrsParemeters)
		string sqlStm
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, cascadeSqlData.data, true)
		
		if (cascadeSqlData.ok && res.ok)
			if (length(res.data) > 0)
				sqlStm = str.format("with query(%1) as (%2) delete from [KPO_MDicts_Values] " +
									"where Value = %3 and RecordID not in (select Attr_RecordID from query)", pk,cascadeSqlData.data, value)
			else
				sqlStm = str.format("delete from [KPO_MDicts_Values] where Value = %1 and RecordID is not null", value)
			end
			
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm, true)
		end
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(res))
	end
end