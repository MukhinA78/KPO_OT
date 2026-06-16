package KPODDM::EventScripts

public Object GeneralEventScriptBase inherits WFMAIN::CallbackEventScripts::GeneralCallbackScripts
	override Boolean fEnabled = false
	public String fAdditionalParams
	
	private function Assoc GetAdditionalParams(Assoc defaults = assoc{})
		dynamic additionalParams = Str.StringToValue(.fAdditionalParams)
		return $KPODDM.isAssoc(additionalParams) ? additionalParams : defaults
	end
	
	private function list GetRecipientAttrNames(list recipientsAttrs)
		if $KPODDM.isEmpty(recipientsAttrs)
			return {}
		end
		
		List attrsNames
		dynamic RecipAttr
		for RecipAttr in recipientsAttrs
			continueif !$KPODDM.isAssoc(RecipAttr) || $KPODDM.isEmpty(RecipAttr, "name") || !$KPODDM.isString(RecipAttr.name)
			attrsNames = {@attrsNames, RecipAttr.name}
		end
		
		return $KPODDM.cleanList(attrsNames, StringType, /*uniqueOnly*/true, /*removeEmpty*/true)
	end
	
	private function Assoc BuildRecipientsEmailsFromAttrs(Object prgCtx, Assoc attrsValues, List recipientsAttrs)
		if $KPODDM.isEmpty(attrsValues) || $KPODDM.isEmpty(recipientsAttrs)
			return $KPODDM.ok({})
		end
		
		List recipientsEmails
		dynamic RecipAttr
		for RecipAttr in recipientsAttrs
			continueif !$KPODDM.isAssoc(RecipAttr) || $KPODDM.isEmpty(RecipAttr, "name") || !$KPODDM.isString(RecipAttr.name)
			String attrName = RecipAttr.name
			
			continueif $KPODDM.isEmpty(attrsValues, attrName)
			Dynamic attrValue = attrsValues.(attrName)
	
			String attrType = "email"
			if !$KPODDM.isEmpty(RecipAttr, "type") && $KPODDM.isString(RecipAttr.type)
				attrType = RecipAttr.type
			end
			attrType = Str.Lower(Str.Trim(attrType))
			
			if attrType == "email"
				List emails = $KPODDM.cleanList(attrValue, StringType, /*uniqueOnly*/true, /*removeEmpty*/true)
				recipientsEmails = {@recipientsEmails, @emails}
			elseif attrType == "kuaf"
				List kuafIDs = $KPODDM.cleanList(attrValue, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
				if $KPODDM.isEmpty(kuafIDs)
					continue
				end
	
				Assoc res = $KPODDM.Utils.getKuafEmails(prgCtx, kuafIDs)
				if !res.ok
					return res
				end
				recipientsEmails = {@recipientsEmails, @res.value}
			else
				$KPODDM.Logger.logError("[%SOURCE%] Unsupported recipient attr type '%TYPE%' for attr '%ATTRNAME%'",
					assoc{
						"SOURCE": "BuildRecipientsEmailsFromAttrs",
						"TYPE": attrType,
						"ATTRNAME": attrName
					})
				
				return $KPODDM.err([KPODDM_ERROR.UnsupportedRecipientAttrType], {attrType, attrName})
			end
		end
	
		recipientsEmails = $KPODDM.cleanList(recipientsEmails, StringType, /*uniqueOnly*/true, /*removeEmpty*/true)
		return $KPODDM.ok(recipientsEmails)
	end
	
	private function Assoc FailEventScriptOperation(String eventScriptName, String operationName, Assoc res, Assoc logContext = undefined)
		String errMsg = $KPODDM.isNotEmpty(res, "errMsg") ? res.errMsg : Str.ValueToString(res)
		
		if $KPODDM.isAssoc(logContext)
			$KPODDM.Logger.logError("[%SOURCE%] %OPERATION%, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"OPERATION": operationName, "MSG": errMsg}))
		else
			$KPODDM.Logger.logError("[%ES%] %OPERATION%, error: %MSG%", assoc{"ES": eventScriptName, "OPERATION": operationName, "MSG": errMsg})
		end
		
		return $KPODDM.err([KPODDM_ERROR.WorkflowEventScriptOperationFailed], {eventScriptName, operationName, errMsg})
	end
end