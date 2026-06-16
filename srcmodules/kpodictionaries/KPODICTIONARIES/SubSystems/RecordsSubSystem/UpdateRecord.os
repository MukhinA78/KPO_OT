package KPODICTIONARIES::SubSystems::RecordsSubSystem

public object UpdateRecord inherits KPODICTIONARIES::SubSystems::RecordsSubSystem::RecordsSubSystem
	
	override		Boolean	fEnabled = true
	override		String	MethodName = "Main_RecordUpdatePost"
	override		integer methodID = 3000
	
	override function Assoc RecordUpdatePost(Object prgCtx, Integer dictID, Integer RecordID)
		
		string sqlGetValues = "select distinct Value from [KPO_MDicts_Values] where [RecordID]=%1 and and DictID = %2"
		sqlGetValues = str.format( sqlGetValues, RecordID, dictID )
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetValues )
		if (res.ok && Length(res.data) > 0)
			
			integer i
			for (i = 1; i <= Length( res.data ); i+=1)
				
				integer v = res.data[ i ].Value
				$KPODICTIONARIES.MultyUtils.updateDisplayValue(prgCtx, dictID, v)
			end
		end
		
		return Assoc{"ok":true, "data":undefined}
	end
end