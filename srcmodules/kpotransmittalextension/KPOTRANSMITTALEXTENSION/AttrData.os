package KPOTRANSMITTALEXTENSION

public object AttrData inherits LLIAPI::AttrObjects::AttrData
	
	public function ValueGetByAttrName ( \
					Integer CategoryID, \
					String	AttributeName, \
					Boolean	isDictionary = false
					)
		
		List keyAttrCat
		for keyAttrCat in Assoc.Keys( .fDefinitions )
			if ( CategoryID == keyAttrCat[ 1 ] )
				Assoc attrDefinition 
				for attrDefinition in  .fDefinitions.( keyAttrCat ).Children
					if (attrDefinition.DisplayName == AttributeName)
						if isDictionary
							Object rh = OS.NewTemp( KPODICTIONARIES::NoAdminLLRequestHandler::Get::GetAttrDisplayValue )
							Record newRequest = Assoc.ToRecord(Assoc{	"currentDictionaryID":attrDefinition.DictionaryID,
																"DictionaryTableName":attrDefinition.DictionaryTableName,
																"CurrentPrimaryKey":attrDefinition.CurrentPrimaryKey,
																"RecordID":.fData.( keyAttrCat ).Values[ 1 ].( attrDefinition.ID ).Values[ 1 ],
																"prgCtx":.fPrgCtx } )
							Dynamic res = rh.Execute(Undefined, Undefined, newRequest)
							res = Web.FromJSON(res.JSONStr)
							OS.Delete(rh)
							if !res.ok
								return .fData.( keyAttrCat ).Values[ 1 ].( attrDefinition.ID ).Values

							end
							
							return Str.Elements(res.value,',')
						else
							return .fData.( keyAttrCat ).Values[ 1 ].( attrDefinition.ID ).Values
						end
						
					end
				end
			end
		end
		
		return {undefined}
	end
	
	public function ValueSetByAttrName ( \
					Integer CategoryID, \
					String	AttributeName, \
					List Values )
		
		List keyAttrCat
		for keyAttrCat in Assoc.Keys( .fDefinitions )
			if ( CategoryID == keyAttrCat[ 1 ] )
				Assoc attrDefinition 
				for attrDefinition in  .fDefinitions.( keyAttrCat ).Children
					if (attrDefinition.DisplayName == AttributeName)
						.fData.( keyAttrCat ).Values[ 1 ].( attrDefinition.ID ).Values = Values
						return true
					end
				end
			end
		end
		
		return false
	end
end